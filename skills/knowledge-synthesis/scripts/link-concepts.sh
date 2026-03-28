#!/usr/bin/env bash
# link-concepts.sh
#
# Scans a markdown file for unlinked mentions of known philosophical concepts
# and inserts links to their concept entries.
#
# Usage:
#   ./link-concepts.sh <file> [concepts-dir] [--format=markdown|obsidian]
#
# Arguments:
#   file            Path to the markdown file to process. Required.
#   concepts-dir    Path to the directory containing concept .md files.
#                   Defaults to ./concepts/ relative to the current directory.
#   --format=...    Output format for inserted links.
#                     markdown  (default) — [concept name](../concepts/concept.md)
#                     obsidian             — [[concept name]]
#
# Output:
#   Modified file contents written to stdout.
#   The original file is NOT modified. Pipe to a file or review before saving:
#
#     ./link-concepts.sh inquiries/2025-11-14-hard-problem.md > /tmp/linked.md
#     diff inquiries/2025-11-14-hard-problem.md /tmp/linked.md
#     mv /tmp/linked.md inquiries/2025-11-14-hard-problem.md
#
# Skips:
#   - YAML frontmatter (between opening and closing ---)
#   - Fenced code blocks (``` or ~~~)
#   - Headings (lines starting with #)
#   - Already-linked mentions: text inside [...](...)  or  [[...]]
#
# Matching:
#   - Case-insensitive
#   - Whole-word only (concept name must be surrounded by non-word characters)
#   - Multi-word concept names (derived from filename: hyphens become spaces)
#   - For markdown format, links use relative paths from the artifact's directory
#     to the concepts directory. The script computes this from the file argument.
#
# Example:
#   ./link-concepts.sh papers/2025-11-20-zombie-argument.md concepts/ --format=obsidian

set -euo pipefail

# ---------------------------------------------------------------------------
# Argument parsing
# ---------------------------------------------------------------------------

if [ $# -lt 1 ]; then
    echo "Usage: $0 <file> [concepts-dir] [--format=markdown|obsidian]" >&2
    exit 1
fi

INPUT_FILE="$1"
CONCEPTS_DIR="./concepts"
FORMAT="markdown"

shift
for arg in "$@"; do
    case "$arg" in
        --format=*)
            FORMAT="${arg#--format=}"
            ;;
        *)
            CONCEPTS_DIR="$arg"
            ;;
    esac
done

# Normalize
INPUT_FILE="$(realpath "$INPUT_FILE")"
CONCEPTS_DIR="$(realpath -m "$CONCEPTS_DIR")"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: file not found: $INPUT_FILE" >&2
    exit 1
fi

if [ ! -d "$CONCEPTS_DIR" ]; then
    echo "Error: concepts directory not found: $CONCEPTS_DIR" >&2
    exit 1
fi

if [ "$FORMAT" != "markdown" ] && [ "$FORMAT" != "obsidian" ]; then
    echo "Error: --format must be 'markdown' or 'obsidian'" >&2
    exit 1
fi

# ---------------------------------------------------------------------------
# Compute relative path from artifact file to concepts directory
# (only used for markdown format)
# ---------------------------------------------------------------------------

# e.g. if file is /kb/inquiries/2025-11-14-foo.md
#      and concepts is /kb/concepts/
# then rel_to_concepts is ../concepts

ARTIFACT_DIR="$(dirname "$INPUT_FILE")"
REL_TO_CONCEPTS="$(realpath --relative-to="$ARTIFACT_DIR" "$CONCEPTS_DIR")"

# ---------------------------------------------------------------------------
# Collect concept names from the concepts directory
# ---------------------------------------------------------------------------

# Each .md file in concepts/ gives us a concept name.
# Filename "hard-problem-of-consciousness.md" -> concept name "hard problem of consciousness"
# We also preserve the filename stem for link targets.

declare -a CONCEPT_NAMES=()
declare -a CONCEPT_FILES=()

while IFS= read -r -d '' concept_file; do
    stem="$(basename "$concept_file" .md)"
    # Convert hyphens/underscores to spaces for display name
    name="${stem//-/ }"
    name="${name//_/ }"
    CONCEPT_FILES+=("$stem")
    CONCEPT_NAMES+=("$name")
done < <(find "$CONCEPTS_DIR" -maxdepth 1 -name "*.md" -print0 | sort -z)

if [ ${#CONCEPT_NAMES[@]} -eq 0 ]; then
    # No concepts known yet — pass through unchanged
    cat "$INPUT_FILE"
    exit 0
fi

# ---------------------------------------------------------------------------
# Process the file line by line using Python for reliable regex handling
# ---------------------------------------------------------------------------
# We delegate the actual regex substitution to Python (available on any system
# with a standard toolchain) because bash alone cannot do:
#   - case-insensitive whole-word matching with capture groups
#   - skipping already-linked text
#   - stateful block tracking (frontmatter, code fences)
# Python's subprocess is called once with all concept data; no per-line forks.

python3 - "$INPUT_FILE" "$FORMAT" "$REL_TO_CONCEPTS" "${CONCEPT_NAMES[@]+"${CONCEPT_NAMES[@]}"}" \
    "---FILESTEM-SEP---" "${CONCEPT_FILES[@]+"${CONCEPT_FILES[@]}"}" \
    <<'PYEOF'
import sys
import re

args = sys.argv[1:]

input_file = args[0]
fmt = args[1]
rel_to_concepts = args[2]
rest = args[3:]

sep_index = rest.index("---FILESTEM-SEP---")
concept_names = rest[:sep_index]
concept_stems = rest[sep_index + 1:]

# Pair them up
concepts = list(zip(concept_names, concept_stems))  # (display_name, file_stem)

# Sort longest-name-first so multi-word concepts are matched before subsets
concepts.sort(key=lambda c: len(c[0]), reverse=True)

with open(input_file, "r", encoding="utf-8") as f:
    lines = f.readlines()

in_frontmatter = False
frontmatter_done = False
in_code_block = False

output = []

for i, line in enumerate(lines):
    # ------------------------------------------------------------------
    # Track frontmatter (YAML between opening and closing ---)
    # ------------------------------------------------------------------
    if i == 0 and line.strip() == "---":
        in_frontmatter = True
        output.append(line)
        continue

    if in_frontmatter:
        output.append(line)
        if line.strip() == "---":
            in_frontmatter = False
            frontmatter_done = True
        continue

    # ------------------------------------------------------------------
    # Track fenced code blocks (``` or ~~~)
    # ------------------------------------------------------------------
    fence_match = re.match(r"^(`{3,}|~{3,})", line)
    if fence_match:
        in_code_block = not in_code_block
        output.append(line)
        continue

    if in_code_block:
        output.append(line)
        continue

    # ------------------------------------------------------------------
    # Skip headings
    # ------------------------------------------------------------------
    if re.match(r"^#{1,6}\s", line):
        output.append(line)
        continue

    # ------------------------------------------------------------------
    # Insert concept links in body text
    # ------------------------------------------------------------------
    processed = line

    for display_name, file_stem in concepts:
        # Build a pattern that matches the concept name (case-insensitive,
        # whole-word) only when it is NOT already inside a link.
        #
        # We split the line into "safe zones" (outside existing links) and
        # process only those. Existing links are:
        #   markdown:  [text](url)  or  [text][ref]
        #   obsidian:  [[text]]  or  [[text|alias]]
        #
        # Strategy: tokenize the line into linked and unlinked segments,
        # replace only in unlinked segments.

        escaped = re.escape(display_name)
        # Use [\[\w] instead of [[\w] to avoid Python FutureWarning about
        # nested character sets (PEP 8646 / Python 3.12+).
        concept_pattern = re.compile(
            r"(?<![\[\w])" + escaped + r"(?![\w\]])",
            re.IGNORECASE,
        )

        # Tokenize: find all existing link spans so we skip them
        link_pattern = re.compile(
            r"(\[\[.*?\]\]"          # [[wikilink]] or [[wikilink|alias]]
            r"|\[.*?\]\(.*?\)"       # [text](url)
            r"|\[.*?\]\[.*?\]"       # [text][ref]
            r"|`[^`]*`)",            # inline code
            re.DOTALL,
        )

        parts = []
        last_end = 0
        for m in link_pattern.finditer(processed):
            # Unlinked segment before this match
            unlinked = processed[last_end:m.start()]
            # Replace concept mentions in the unlinked segment
            if fmt == "obsidian":
                def replacer(mo, dn=display_name):
                    return f"[[{dn}]]"
            else:
                def replacer(mo, dn=display_name, stem=file_stem, rel=rel_to_concepts):
                    return f"[{mo.group(0)}]({rel}/{stem}.md)"

            replaced = concept_pattern.sub(replacer, unlinked)
            parts.append(replaced)
            parts.append(m.group(0))  # existing link, unchanged
            last_end = m.end()

        # Tail after last link
        tail = processed[last_end:]
        if fmt == "obsidian":
            def replacer_tail(mo, dn=display_name):
                return f"[[{dn}]]"
            tail = concept_pattern.sub(replacer_tail, tail)
        else:
            def replacer_tail(mo, dn=display_name, stem=file_stem, rel=rel_to_concepts):
                return f"[{mo.group(0)}]({rel}/{stem}.md)"
            tail = concept_pattern.sub(replacer_tail, tail)

        parts.append(tail)
        processed = "".join(parts)

    output.append(processed)

sys.stdout.write("".join(output))
PYEOF

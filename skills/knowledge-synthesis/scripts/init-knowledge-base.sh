#!/usr/bin/env bash
# init-knowledge-base.sh
#
# Initializes a Philosophia knowledge base at the given path.
#
# Usage:
#   ./init-knowledge-base.sh [path]
#
# Arguments:
#   path    Directory to initialize as the knowledge base.
#           Defaults to ./philosophia-kb relative to the current directory.
#
# Behavior:
#   - Creates the full KB directory structure
#   - Writes .philosophia/config.json with defaults (if not present)
#   - Creates a .gitignore (if not present)
#   - Creates an empty reading-list.md (if not present)
#   - Idempotent: will not overwrite any existing files
#
# Example:
#   ./init-knowledge-base.sh ~/notes/philosophy
#   ./init-knowledge-base.sh   # uses ./philosophia-kb

set -euo pipefail

# ---------------------------------------------------------------------------
# Resolve target path
# ---------------------------------------------------------------------------

KB_PATH="${1:-./philosophia-kb}"

# Resolve to absolute path so all messages are unambiguous
KB_PATH="$(realpath -m "$KB_PATH")"

TODAY="$(date +%Y-%m-%d)"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

created_files=()
skipped_files=()

make_dir() {
    local dir="$1"
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        echo "  created  $dir/"
    else
        echo "  exists   $dir/"
    fi
}

write_file() {
    local path="$1"
    local content="$2"
    if [ ! -f "$path" ]; then
        printf '%s' "$content" > "$path"
        created_files+=("$path")
        echo "  created  $path"
    else
        skipped_files+=("$path")
        echo "  skipped  $path  (already exists)"
    fi
}

# ---------------------------------------------------------------------------
# Directory structure
# ---------------------------------------------------------------------------

echo ""
echo "Initializing Philosophia knowledge base at:"
echo "  $KB_PATH"
echo ""
echo "Directories:"

make_dir "$KB_PATH"
make_dir "$KB_PATH/.philosophia"
make_dir "$KB_PATH/inquiries"
make_dir "$KB_PATH/dialogues"
make_dir "$KB_PATH/papers"
make_dir "$KB_PATH/concepts"
make_dir "$KB_PATH/argument-maps"

# ---------------------------------------------------------------------------
# .philosophia/config.json
# ---------------------------------------------------------------------------

echo ""
echo "Configuration:"

write_file "$KB_PATH/.philosophia/config.json" \
'{
  "kb_path": ".",
  "format": "markdown",
  "linking": "relative",
  "auto_concept_linking": true
}
'

# ---------------------------------------------------------------------------
# .gitignore
# ---------------------------------------------------------------------------

write_file "$KB_PATH/.gitignore" \
'# Philosophia Knowledge Base — .gitignore
#
# By default nothing is ignored: the entire KB is meant to be version-controlled.
# Uncomment lines below to exclude specific content.

# Exclude exported PDFs if you generate them from markdown
# *.pdf

# Exclude Obsidian workspace state if using Obsidian format
# .obsidian/workspace.json
# .obsidian/workspace-mobile.json

# Exclude OS noise
.DS_Store
Thumbs.db

# Exclude editor swap files
*.swp
*.swo
*~
'

# ---------------------------------------------------------------------------
# reading-list.md
# ---------------------------------------------------------------------------

write_file "$KB_PATH/reading-list.md" \
"# Reading List

Tracks sources encountered across all philosophical inquiries.
Maintained by the \`knowledge-synthesis\` skill.

| Source | Author | Year | Status | Relevance | Notes |
|--------|--------|------|--------|-----------|-------|

<!--
Status values:
  unread     — on the list, not started
  reading    — currently in progress
  read       — finished
  skimmed    — read selectively, not cover to cover
  abandoned  — started, not continuing

Add new rows at the bottom. Do not re-order manually — use date of discovery
as the implicit ordering.
-->
"

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------

echo ""
echo "Done."
echo ""

if [ ${#created_files[@]} -gt 0 ]; then
    echo "Created ${#created_files[@]} file(s)."
else
    echo "No new files created (knowledge base already initialized)."
fi

if [ ${#skipped_files[@]} -gt 0 ]; then
    echo "Skipped ${#skipped_files[@]} existing file(s) — not overwritten."
fi

echo ""
echo "Next step: review $KB_PATH/.philosophia/config.json"
echo "  - Set \"format\" to \"markdown\" or \"obsidian\""
echo "  - Set \"kb_path\" if the KB will be referenced from a different working directory"
echo ""

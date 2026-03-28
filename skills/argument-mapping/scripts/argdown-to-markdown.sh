#!/usr/bin/env bash
# argdown-to-markdown.sh
#
# Usage:
#   argdown-to-markdown.sh [file]     # convert a file
#   cat file.argdown | argdown-to-markdown.sh   # read from stdin
#
# Converts Argdown notation to readable Markdown.
# This is a best-effort line-by-line converter, not a full Argdown parser.
# It handles the common subset used by the argument-mapping skill:
#
#   [Conclusion]          -> ## Conclusion
#   <Argument Name>       -> ### Argument: Argument Name
#   (1) Premise text      -> 1. Premise text
#   ----                  -> horizontal rule (inference line)
#   - <Obj>: text         -> nested bullet with objection label
#   +> [implicit] text    -> italic annotation for implicit premises
#   -> text               -> attack relation annotation

set -euo pipefail

# Read from file argument or stdin
if [[ $# -gt 0 && -f "$1" ]]; then
  input="$1"
else
  input="/dev/stdin"
fi

in_argument_block=false
premise_count=0
last_indent=0

while IFS= read -r line; do
  # Preserve blank lines
  if [[ -z "$line" ]]; then
    echo ""
    in_argument_block=false
    premise_count=0
    continue
  fi

  # Measure leading whitespace (indentation level in 2-space units)
  stripped="${line#"${line%%[! ]*}"}"
  indent=$(( (${#line} - ${#stripped}) / 2 ))

  # [Conclusion or thesis] — top-level statement
  if [[ "$stripped" =~ ^\[([^\]]+)\]$ ]]; then
    label="${BASH_REMATCH[1]}"
    if [[ $indent -eq 0 ]]; then
      echo "## $label"
    else
      echo "$(printf '  %.0s' $(seq 1 $indent))- **$label**"
    fi
    in_argument_block=false
    premise_count=0
    continue
  fi

  # <Argument Name> — named argument
  if [[ "$stripped" =~ ^\<([^\>]+)\>$ ]]; then
    label="${BASH_REMATCH[1]}"
    indent_prefix=""
    if [[ $indent -gt 0 ]]; then
      indent_prefix="$(printf '  %.0s' $(seq 1 $indent))"
    fi
    echo "${indent_prefix}### Argument: $label"
    in_argument_block=true
    premise_count=0
    continue
  fi

  # <Argument Name>: inline with text (objection or support with label)
  if [[ "$stripped" =~ ^-[[:space:]]*\<([^\>]+)\>:[[:space:]]*(.*) ]]; then
    label="${BASH_REMATCH[1]}"
    text="${BASH_REMATCH[2]}"
    indent_prefix="$(printf '  %.0s' $(seq 1 $(( indent + 1 )) ))"
    echo "${indent_prefix}- **${label}:** ${text}"
    continue
  fi

  # ---- inference line
  if [[ "$stripped" =~ ^----+$ ]]; then
    indent_prefix=""
    if [[ $indent -gt 0 ]]; then
      indent_prefix="$(printf '  %.0s' $(seq 1 $indent))"
    fi
    echo "${indent_prefix}*Therefore:*"
    premise_count=0
    continue
  fi

  # (N) premise — numbered premise
  if [[ "$stripped" =~ ^\(([0-9]+)\)[[:space:]]*(.*) ]]; then
    num="${BASH_REMATCH[1]}"
    text="${BASH_REMATCH[2]}"
    indent_prefix=""
    if [[ $indent -gt 0 ]]; then
      indent_prefix="$(printf '  %.0s' $(seq 1 $indent))"
    fi
    echo "${indent_prefix}${num}. ${text}"
    premise_count=$num
    continue
  fi

  # +> [implicit] text — support relation with implicit premise annotation
  if [[ "$stripped" =~ ^\+\>[[:space:]]*\[implicit\][[:space:]]*(.*) ]]; then
    text="${BASH_REMATCH[1]}"
    indent_prefix="$(printf '  %.0s' $(seq 1 $(( indent + 1 )) ))"
    echo "${indent_prefix}*[implicit assumption: ${text}]*"
    continue
  fi

  # +> text — generic support relation
  if [[ "$stripped" =~ ^\+\>[[:space:]]*(.*) ]]; then
    text="${BASH_REMATCH[1]}"
    indent_prefix="$(printf '  %.0s' $(seq 1 $(( indent + 1 )) ))"
    echo "${indent_prefix}*[supports: ${text}]*"
    continue
  fi

  # -> text — attack/undermining relation
  if [[ "$stripped" =~ ^-\>[[:space:]]*(.*) ]]; then
    text="${BASH_REMATCH[1]}"
    indent_prefix="$(printf '  %.0s' $(seq 1 $(( indent + 1 )) ))"
    echo "${indent_prefix}*[attacks: ${text}]*"
    continue
  fi

  # - text — plain objection or bullet (not matching <Label>: pattern above)
  if [[ "$stripped" =~ ^-[[:space:]]+(.*) ]]; then
    text="${BASH_REMATCH[1]}"
    indent_prefix="$(printf '  %.0s' $(seq 1 $(( indent + 1 )) ))"
    echo "${indent_prefix}- ${text}"
    continue
  fi

  # Fallthrough — emit the line as-is (preserving comments, plain text, etc.)
  echo "$line"

done < "$input"

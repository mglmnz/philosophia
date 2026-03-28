#!/usr/bin/env bash
# source-fetcher.sh — Search philosophical reference sources for a given query
#
# Usage:
#   ./source-fetcher.sh "free will"
#   ./source-fetcher.sh "personal identity over time"
#
# Output:
#   Structured text listing titles and URLs from SEP, IEP, and PhilPapers.
#   Feed the URLs to WebFetch for full content. This script surfaces where to look,
#   not the content itself.
#
# Sources:
#   SEP  — Stanford Encyclopedia of Philosophy (plato.stanford.edu)
#   IEP  — Internet Encyclopedia of Philosophy (iep.utm.edu)
#   PhilPapers — philpapers.org
#
# Requirements: curl, grep, sed (standard on macOS and most Linux distros)

set -euo pipefail

# --------------------------------------------------------------------------- #
# Config
# --------------------------------------------------------------------------- #

CURL_OPTS=(
  --silent
  --max-time 15
  --retry 2
  --retry-delay 1
  --user-agent "Mozilla/5.0 (compatible; PhilosophiaBot/1.0; research tool)"
  --location
  --compressed
)

# --------------------------------------------------------------------------- #
# Argument check
# --------------------------------------------------------------------------- #

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 \"search query\"" >&2
  exit 1
fi

QUERY="$*"
# URL-encode the query: replace spaces with +, encode common special characters
ENCODED_QUERY="$(printf '%s' "$QUERY" | sed 's/ /+/g; s/&/%26/g; s/"/%22/g; s/'\''/%27/g')"

echo "========================================================================"
echo "PHILOSOPHICAL SOURCE SEARCH"
echo "Query: $QUERY"
echo "========================================================================"
echo ""

# --------------------------------------------------------------------------- #
# Helper: fetch a URL and extract results, with error handling
# --------------------------------------------------------------------------- #

fetch_or_skip() {
  local label="$1"
  local url="$2"
  local result

  if result="$(curl "${CURL_OPTS[@]}" "$url" 2>/dev/null)"; then
    echo "$result"
  else
    echo "FETCH_FAILED"
  fi
}

# --------------------------------------------------------------------------- #
# Stanford Encyclopedia of Philosophy
# --------------------------------------------------------------------------- #

echo "------------------------------------------------------------------------"
echo "SOURCE: Stanford Encyclopedia of Philosophy (SEP)"
echo "Base URL: https://plato.stanford.edu"
echo "------------------------------------------------------------------------"
echo ""

SEP_SEARCH_URL="https://plato.stanford.edu/search/searcher.py?query=${ENCODED_QUERY}"
SEP_HTML="$(fetch_or_skip "SEP" "$SEP_SEARCH_URL")"

if [[ "$SEP_HTML" == "FETCH_FAILED" ]]; then
  echo "STATUS: UNREACHABLE — skipping SEP. Try manually: $SEP_SEARCH_URL"
  echo ""
else
  # Extract links matching SEP entry URLs (/entries/something/)
  # Pattern: href="/entries/SLUG/" with a link title nearby
  SEP_RESULTS="$(
    echo "$SEP_HTML" \
    | grep -oP 'href="(/entries/[^"]+/)"[^>]*>[^<]*<[^>]*>([^<]+)' \
    | sed 's|href="\(/entries/[^/]*/\)"[^>]*>[^<]*<[^>]*>||' \
    | grep -v '^$' \
    | head -10 || true
  )"

  # Fallback: simpler extraction of entry URLs and their text
  if [[ -z "$SEP_RESULTS" ]]; then
    SEP_RESULTS="$(
      echo "$SEP_HTML" \
      | grep -oP 'href="(https://plato\.stanford\.edu/entries/[^"]+)"' \
      | grep -oP 'https://[^"]+' \
      | sort -u \
      | head -10 || true
    )"
  fi

  if [[ -z "$SEP_RESULTS" ]]; then
    echo "STATUS: No results parsed. Visit manually: $SEP_SEARCH_URL"
  else
    # Extract entry slugs and construct clean URLs with inferred titles
    echo "$SEP_HTML" \
      | grep -oP 'href="(/entries/[a-z0-9-]+/)"' \
      | grep -oP '/entries/[a-z0-9-]+/' \
      | sort -u \
      | head -10 \
      | while read -r slug; do
          title="$(echo "${slug}" | sed 's|/entries/||; s|/$||; s|-| |g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) tolower(substr($i,2)); print}')"
          echo "TITLE: ${title}"
          echo "URL:   https://plato.stanford.edu${slug}"
          echo "HINT:  SEP encyclopedia entry — fetch for full content"
          echo ""
        done
  fi
fi

# --------------------------------------------------------------------------- #
# Internet Encyclopedia of Philosophy
# --------------------------------------------------------------------------- #

echo "------------------------------------------------------------------------"
echo "SOURCE: Internet Encyclopedia of Philosophy (IEP)"
echo "Base URL: https://iep.utm.edu"
echo "------------------------------------------------------------------------"
echo ""

IEP_SEARCH_URL="https://iep.utm.edu/?s=${ENCODED_QUERY}"
IEP_HTML="$(fetch_or_skip "IEP" "$IEP_SEARCH_URL")"

if [[ "$IEP_HTML" == "FETCH_FAILED" ]]; then
  echo "STATUS: UNREACHABLE — skipping IEP. Try manually: $IEP_SEARCH_URL"
  echo ""
else
  # IEP search results come back as WordPress search — extract article links
  IEP_ENTRIES="$(
    echo "$IEP_HTML" \
      | grep -oP 'href="(https://iep\.utm\.edu/[a-z0-9-]+/?)"' \
      | grep -oP 'https://[^"]+' \
      | grep -v '?s=' \
      | grep -v '#' \
      | sort -u \
      | head -10 || true
  )"

  if [[ -z "$IEP_ENTRIES" ]]; then
    echo "STATUS: No results parsed. Visit manually: $IEP_SEARCH_URL"
    echo ""
  else
    echo "$IEP_ENTRIES" | while read -r url; do
      slug="$(echo "$url" | sed 's|https://iep.utm.edu/||; s|/$||')"
      title="$(echo "$slug" | sed 's|-| |g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) tolower(substr($i,2)); print}')"
      echo "TITLE: ${title}"
      echo "URL:   ${url}"
      echo "HINT:  IEP encyclopedia entry — fetch for full content"
      echo ""
    done
  fi
fi

# --------------------------------------------------------------------------- #
# PhilPapers
# --------------------------------------------------------------------------- #

echo "------------------------------------------------------------------------"
echo "SOURCE: PhilPapers"
echo "Base URL: https://philpapers.org"
echo "------------------------------------------------------------------------"
echo ""

PP_SEARCH_URL="https://philpapers.org/s/${ENCODED_QUERY}"
PP_HTML="$(fetch_or_skip "PhilPapers" "$PP_SEARCH_URL")"

if [[ "$PP_HTML" == "FETCH_FAILED" ]]; then
  echo "STATUS: UNREACHABLE — skipping PhilPapers. Try manually: $PP_SEARCH_URL"
  echo ""
else
  # PhilPapers returns paper records — extract paper URLs and titles
  # Paper links look like /rec/SLUG or /archive/SLUG
  PP_RESULTS="$(
    echo "$PP_HTML" \
      | grep -oP 'href="(/rec/[A-Z0-9-]+)"' \
      | grep -oP '/rec/[A-Z0-9-]+' \
      | sort -u \
      | head -10 || true
  )"

  if [[ -z "$PP_RESULTS" ]]; then
    # Try extracting via paper title spans
    PP_RESULTS="$(
      echo "$PP_HTML" \
        | grep -oP 'class="articleTitle"[^>]*>[^<]+' \
        | sed 's/class="articleTitle"[^>]*>//' \
        | head -10 || true
    )"
    if [[ -z "$PP_RESULTS" ]]; then
      echo "STATUS: No results parsed. Visit manually: $PP_SEARCH_URL"
      echo ""
    else
      echo "$PP_RESULTS" | while read -r title; do
        echo "TITLE: ${title}"
        echo "URL:   https://philpapers.org/s/${ENCODED_QUERY}  (search results page)"
        echo "HINT:  Individual paper — fetch search page then follow paper links"
        echo ""
      done
    fi
  else
    echo "$PP_RESULTS" | while read -r slug; do
      # Infer a readable label from the PhilPapers record ID
      echo "RECORD: https://philpapers.org${slug}"
      echo "URL:    https://philpapers.org${slug}"
      echo "HINT:   PhilPapers record — fetch for abstract, author, and citation"
      echo ""
    done
  fi
fi

# --------------------------------------------------------------------------- #
# Footer
# --------------------------------------------------------------------------- #

echo "========================================================================"
echo "NEXT STEP"
echo "Use WebFetch on the URLs above to retrieve full entry content."
echo "SEP and IEP entries are self-contained reference articles."
echo "PhilPapers records contain abstracts, author info, and links to full texts."
echo ""
echo "Direct search pages (if you want to review manually):"
echo "  SEP:        $SEP_SEARCH_URL"
echo "  IEP:        $IEP_SEARCH_URL"
echo "  PhilPapers: $PP_SEARCH_URL"
echo "========================================================================"

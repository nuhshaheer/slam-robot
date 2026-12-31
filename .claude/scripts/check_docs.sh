#!/usr/bin/env bash
# check_docs.sh - Consistency checks for the Slam Robot handoff documentation.
# /catchup runs it to flag problems; /wrap runs it to validate before handing off.
#
# Checks:
#   - required documentation files exist and are not empty
#   - PROJECT_STATUS.md has a "Last updated:" date that is not older than the newest session log
#   - every session log is listed exactly once in docs/sessions/SESSION_LOG.md, and every
#     index link points to an existing log
#   - every session log has the required header fields and sections
#   - every DECISIONS.md entry has a unique ID and a valid status
#   - relative Markdown links in the docs point to files that exist
#
# Usage: bash .claude/scripts/check_docs.sh [REPO_ROOT]
# Output: PASS / WARN / FAIL lines and a summary. Exit 0 when there is no FAIL, 1 otherwise.

set -u

root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$root" || { echo "FAIL: cannot enter $root"; exit 1; }

fails=0
warns=0
pass() { echo "PASS: $*"; }
warn() { echo "WARN: $*"; warns=$((warns + 1)); }
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }

# Keep in sync with .claude/skills/wrap/session-log-template.md
session_fields=("**Date:**" "**Session ID:**")
session_sections=(
  "## Starting state and objective"
  "## Work completed"
  "## Files created or modified"
  "## Technical details"
  "## Commands and configuration changes"
  "## Tests and results"
  "## Hardware experiments and measurements"
  "## Bugs and troubleshooting"
  "## Failed approaches"
  "## Decisions"
  "## Open questions and blockers"
  "## Remaining work"
  "## Recommended next task"
  "## Commit"
)
decision_statuses="proposed tentative accepted rejected superseded"

# --- Required files -------------------------------------------------------------------
for f in CLAUDE.md README.md docs/README.md docs/PROJECT_STATUS.md docs/PROJECT_BACKGROUND.md docs/DECISIONS.md docs/TODO.md \
         docs/sessions/SESSION_LOG.md .gitignore; do
  if [ -s "$f" ]; then pass "exists: $f"; else fail "missing or empty: $f"; fi
done

# --- Session logs <-> index ---------------------------------------------------------------
index=docs/sessions/SESSION_LOG.md
logs=()
for f in docs/sessions/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*.md; do
  [ -e "$f" ] && logs+=("$f")
done
echo "INFO: ${#logs[@]} session log(s) found"

newest_log_date=""
declare -A seen_date_session=()
for f in "${logs[@]}"; do
  name=$(basename "$f")
  log_date=${name:0:10}
  [[ "$log_date" > "$newest_log_date" ]] && newest_log_date=$log_date

  if [ -s "$index" ]; then
    count=$(grep -oF "]($name)" "$index" | wc -l | tr -d ' ')
    case "$count" in
      1) pass "indexed once: $name" ;;
      0) fail "session log not listed in $index: $name" ;;
      *) fail "session log listed $count times in $index: $name" ;;
    esac
  fi

  missing=()
  for h in "${session_fields[@]}"; do grep -qF "$h" "$f" || missing+=("$h"); done
  for h in "${session_sections[@]}"; do grep -qxF "$h" "$f" || missing+=("$h"); done
  if [ ${#missing[@]} -eq 0 ]; then
    pass "all required sections present: $name"
  else
    for h in "${missing[@]}"; do fail "$name is missing '$h'"; done
  fi

  sid=$(grep -m1 -F "**Session ID:**" "$f" | sed 's/.*\*\*Session ID:\*\*[[:space:]]*//')
  key="$log_date|$sid"
  if [ -n "$sid" ] && [ -n "${seen_date_session[$key]+x}" ]; then
    warn "$name and ${seen_date_session[$key]} share date and session ID ($sid); possible duplicate log for one session"
  fi
  seen_date_session["$key"]=$name
done

if [ -s "$index" ]; then
  while IFS= read -r target; do
    [ -e "docs/sessions/$target" ] || fail "$index links to a missing log: $target"
  done < <(grep -oE '\]\([0-9]{4}-[0-9]{2}-[0-9]{2}-[^)]+\.md\)' "$index" | sed 's/^](//; s/)$//' | sort -u)
fi

# --- PROJECT_STATUS freshness ----------------------------------------------------------------
if [ -s docs/PROJECT_STATUS.md ]; then
  status_date=$(grep -m1 -E 'Last updated:' docs/PROJECT_STATUS.md | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -n1)
  if [ -z "$status_date" ]; then
    fail "PROJECT_STATUS.md has no 'Last updated: YYYY-MM-DD' line"
  elif [ -n "$newest_log_date" ] && [[ "$status_date" < "$newest_log_date" ]]; then
    fail "PROJECT_STATUS.md (last updated $status_date) is older than the newest session log ($newest_log_date)"
  else
    pass "PROJECT_STATUS.md last updated $status_date"
  fi
fi

# --- DECISIONS.md -------------------------------------------------------------------------
if [ -s docs/DECISIONS.md ]; then
  ids=$(grep -oE '^### D-[0-9]+' docs/DECISIONS.md | sed 's/^### //')
  dupes=$(printf '%s\n' "$ids" | sort | uniq -d)
  if [ -n "$dupes" ]; then
    for d in $dupes; do fail "DECISIONS.md: duplicate decision ID $d"; done
  else
    pass "DECISIONS.md: $(printf '%s\n' "$ids" | grep -c . | tr -d ' ') decision(s) with unique IDs"
  fi
  while IFS='|' read -r id status; do
    if [ -z "$status" ]; then
      fail "DECISIONS.md: $id has no '**Status:**' line"
    elif [[ " $decision_statuses " != *" $status "* ]]; then
      fail "DECISIONS.md: $id has invalid status '$status' (allowed: $decision_statuses)"
    fi
  done < <(awk '
    /^### D-[0-9]+/ { if (id != "") print id "|" st; id = $2; sub(/:$/, "", id); st = ""; next }
    /^(#|##|###) / && !/^### D-/ { if (id != "") print id "|" st; id = ""; next }
    id != "" && st == "" && /\*\*Status:\*\*/ {
      line = $0; sub(/.*\*\*Status:\*\*[[:space:]]*/, "", line)
      n = split(line, w, /[^A-Za-z]+/)
      for (i = 1; i <= n; i++) if (w[i] != "") { st = tolower(w[i]); break }
    }
    END { if (id != "") print id "|" st }
  ' docs/DECISIONS.md)
fi

# --- Relative links in the docs ------------------------------------------------------------
doc_files=()
while IFS= read -r -d '' f; do doc_files+=("$f"); done < <(
  find . -path ./.git -prune -o -type f -name '*.md' -print0 2>/dev/null
)
broken=0
for f in "${doc_files[@]}"; do
  dir=$(dirname "$f")
  while IFS= read -r link; do
    target=${link#](}
    target=${target%)}
    target=${target%%#*}
    case "$target" in
      ''|http://*|https://*|mailto:*|*://*) continue ;;
    esac
    if [ ! -e "$dir/$target" ]; then
      fail "broken link in ${f#./}: $target"
      broken=$((broken + 1))
    fi
  done < <(grep -oE '\]\([^) ]+\)' "$f" 2>/dev/null)
done
[ $broken -eq 0 ] && pass "relative links resolve in ${#doc_files[@]} Markdown file(s)"

echo "SUMMARY: $fails failure(s), $warns warning(s)"
[ $fails -eq 0 ]

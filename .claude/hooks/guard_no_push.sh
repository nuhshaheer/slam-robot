#!/usr/bin/env bash
# PreToolUse hook wrapper for guard_no_push.py (see that file for what it blocks).
# Runs the guard with whichever Python works on this machine (python3 on Linux,
# python3 or python on Windows). If no Python runs, a simpler text check is used.
# Exit 2 blocks the tool call; exit 0 allows it.

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
input="$(cat)"

for py in python3 python; do
  command -v "$py" >/dev/null 2>&1 || continue
  printf '%s' "$input" | "$py" "$dir/guard_no_push.py"
  rc=$?
  if [ $rc -eq 0 ] || [ $rc -eq 2 ]; then
    exit $rc
  fi
done

# Fallback without Python: look for "git ... push" in the raw hook JSON.
if printf '%s' "$input" | grep -Eq '(^|[^[:alnum:]_.-])git(\.exe)?([[:space:]]+(-C|-c|--git-dir|--work-tree)[[:space:]]+[^[:space:]]+|[[:space:]]+-[^[:space:]]+)*[[:space:]]+push([^[:alnum:]_-]|$)'; then
  echo "Blocked by Slam Robot project rule: Claude must never push to GitHub (fallback check, Python unavailable). Give the user the commands to run themselves." >&2
  exit 2
fi
exit 0

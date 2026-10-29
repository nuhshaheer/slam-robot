#!/usr/bin/env bash
# repo_audit.sh - Read-only Git audit used by /wrap before preparing a commit. It NEVER
# pushes, commits, stages or changes files. (It runs `git fetch` unless --no-fetch is given;
# fetch only updates the remote-tracking refs.)
#
# Reports: branch, remote, sync state with GitHub, recent commits, staged / unstaged /
# untracked / ignored files, the candidate files for the next commit, large files,
# scripts with Windows (CRLF) line endings, and anything that looks like a secret.
#
# Usage: bash .claude/scripts/repo_audit.sh [--no-fetch] [--remote NAME]
# Exit:  0 audit finished | 2 possible secrets found (do not commit until reviewed)
#        4 not a Git repository

set -u

do_fetch=1
remote=origin
while [ $# -gt 0 ]; do
  case "$1" in
    --no-fetch) do_fetch=0 ;;
    --remote) shift; remote="${1:-origin}" ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 4 ;;
  esac
  shift
done

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "RESULT: not-a-repo"; exit 4; }
cd "$(git rev-parse --show-toplevel)" || exit 4

section() { printf '\n== %s ==\n' "$1"; }
list_or_none() { if [ -s "$1" ]; then sed 's/^/  /' "$1"; else echo "  (none)"; fi; }

tmp=$(mktemp -d "${TMPDIR:-/tmp}/repo-audit.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

section "Repository"
echo "REPO_ROOT: $(pwd)"
branch=$(git symbolic-ref --quiet --short HEAD || echo "(detached HEAD)")
echo "BRANCH: $branch"
echo "REMOTE: $(git remote get-url "$remote" 2>/dev/null || echo "(no remote named $remote)")"
has_local=1
git rev-parse --verify --quiet HEAD >/dev/null || has_local=0

section "Sync with $remote"
if [ $do_fetch -eq 1 ] && git remote get-url "$remote" >/dev/null 2>&1; then
  if git fetch "$remote" >"$tmp/fetch" 2>&1; then echo "FETCH: ok"; else echo "FETCH: failed (offline or auth problem)"; sed 's/^/  /' "$tmp/fetch"; fi
else
  echo "FETCH: skipped"
fi
upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null) || upstream="$remote/$branch"
echo "UPSTREAM: $upstream"
if ! git rev-parse --verify --quiet "refs/remotes/$upstream" >/dev/null; then
  if [ $has_local -eq 1 ]; then
    echo "SYNC: remote-branch-missing (GitHub has no '$branch' yet; first push needs: git push -u $remote $branch)"
  else
    echo "SYNC: no-commits-anywhere (no local commits and no '$upstream' yet)"
  fi
elif [ $has_local -eq 0 ]; then
  echo "SYNC: local-unborn-remote-has-history (integrate GitHub history before committing)"
else
  ahead=$(git rev-list --count "$upstream..HEAD")
  behind=$(git rev-list --count "HEAD..$upstream")
  echo "AHEAD: $ahead"
  echo "BEHIND: $behind"
  if [ "$ahead" -eq 0 ] && [ "$behind" -eq 0 ]; then echo "SYNC: up-to-date"
  elif [ "$behind" -eq 0 ]; then echo "SYNC: ahead (local commits not on GitHub yet)"
  elif [ "$ahead" -eq 0 ]; then echo "SYNC: behind (pull with: git pull --ff-only, before committing)"
  else echo "SYNC: diverged (integrate before pushing; never force-push)"
  fi
fi

section "Recent commits"
if [ $has_local -eq 1 ]; then git log --oneline --no-decorate -n 10 | sed 's/^/  /'; else echo "  (no commits yet)"; fi

section "Staged changes (already in the index)"
git diff --cached --name-status >"$tmp/staged" 2>/dev/null
list_or_none "$tmp/staged"

section "Unstaged changes to tracked files"
git diff --name-status >"$tmp/unstaged"
list_or_none "$tmp/unstaged"

section "Untracked files (not ignored)"
git ls-files --others --exclude-standard >"$tmp/untracked"
list_or_none "$tmp/untracked"

section "Ignored files present (will not be committed)"
git ls-files --others --ignored --exclude-standard --directory >"$tmp/ignored"
list_or_none "$tmp/ignored"

section "Candidate files for the next commit"
{
  git diff --cached --name-only
  git diff --name-only
  cat "$tmp/untracked"
} | sort -u >"$tmp/candidates"
list_or_none "$tmp/candidates"
echo "CANDIDATE_COUNT: $(grep -c . "$tmp/candidates" | tr -d ' ')"

# Files that would be in the repository after committing: tracked + untracked-not-ignored.
git ls-files --cached --others --exclude-standard | sort -u >"$tmp/all"

section "Large files (over 5 MB)"
: >"$tmp/large"
while IFS= read -r f; do
  [ -f "$f" ] || continue
  size=$(wc -c <"$f" | tr -d ' ')
  [ "$size" -gt 5242880 ] && echo "$f ($((size / 1048576)) MB)" >>"$tmp/large"
done <"$tmp/all"
list_or_none "$tmp/large"

section "Scripts with Windows (CRLF) line endings"
: >"$tmp/crlf"
while IFS= read -r f; do
  case "$f" in *.sh|*.py) ;; *) continue ;; esac
  [ -f "$f" ] && grep -q $'\r' "$f" && echo "$f" >>"$tmp/crlf"
done <"$tmp/all"
list_or_none "$tmp/crlf"

section "Possible secrets"
# Patterns for common credential formats. Each one requires the full credential shape,
# so this script's own pattern text does not match itself.
patterns=(
  'gh[pousr]_[A-Za-z0-9]{36,}'
  'github_pat_[A-Za-z0-9_]{50,}'
  'sk-ant-[A-Za-z0-9_-]{20,}'
  'sk-[A-Za-z0-9]{40,}'
  'AKIA[0-9A-Z]{16}'
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  '(password|passwd|secret|api[_-]?key|token)[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{8,}["'"'"']'
)
: >"$tmp/secrets"
while IFS= read -r f; do
  [ -f "$f" ] || continue
  for p in "${patterns[@]}"; do
    grep -IniE -- "$p" "$f" 2>/dev/null | cut -c1-160 | sed "s|^|$f:|" >>"$tmp/secrets"
  done
done <"$tmp/all"
sort -u -o "$tmp/secrets" "$tmp/secrets"
list_or_none "$tmp/secrets"

echo
if [ -s "$tmp/secrets" ]; then
  echo "RESULT: possible-secrets-found (review the lines above before committing anything)"
  exit 2
fi
echo "RESULT: audit-complete"
exit 0

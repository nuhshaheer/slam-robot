#!/usr/bin/env bash
# git_sync.sh - Safe GitHub sync used by /catchup. It NEVER pushes.
#
# What it does:
#   1. Checks this is a Git repo on a normal branch with no merge/rebase in progress.
#   2. Fetches from the remote (default: origin).
#   3. Compares the local branch with its remote branch: up to date, ahead, behind or diverged.
#   4. Only when the branch is strictly BEHIND and no local change touches an incoming file,
#      it fast-forwards (the same result as `git pull --ff-only`). Every other case is
#      reported and nothing is changed.
#
# Usage:  bash .claude/scripts/git_sync.sh [--check-only] [--remote NAME]
# Output: "KEY: value" lines, ending with "RESULT: <state>" and optional "DETAIL:" lines.
# Exit:   0 nothing needs attention | 3 needs the user's attention (nothing was changed)
#         4 not a usable Git repository | 5 fetch failed (offline or authentication problem)

set -u

check_only=0
remote=origin
while [ $# -gt 0 ]; do
  case "$1" in
    --check-only) check_only=1 ;;
    --remote) shift; remote="${1:-origin}" ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 4 ;;
  esac
  shift
done

finish() {
  local result=$1 code=$2
  shift 2
  echo "RESULT: $result"
  local line
  for line in "$@"; do echo "DETAIL: $line"; done
  exit "$code"
}

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  finish not-a-repo 4 "The current directory is not inside a Git repository."
fi
cd "$(git rev-parse --show-toplevel)" || finish not-a-repo 4 "Cannot enter the repository root."
echo "REPO_ROOT: $(pwd)"

branch=$(git symbolic-ref --quiet --short HEAD) ||
  finish detached-head 3 "HEAD is not on a branch. Check out the intended branch before syncing."
echo "BRANCH: $branch"

git_dir=$(git rev-parse --git-dir)
for marker in MERGE_HEAD rebase-merge rebase-apply CHERRY_PICK_HEAD REVERT_HEAD; do
  if [ -e "$git_dir/$marker" ]; then
    finish operation-in-progress 3 "A Git operation is in progress ($marker). Finish or abort it before syncing."
  fi
done

remote_url=$(git remote get-url "$remote" 2>/dev/null) ||
  finish no-remote 3 "No remote named '$remote' is configured."
echo "REMOTE: $remote $remote_url"

# Local working-tree state. NUL-separated output keeps paths with spaces intact.
declare -A dirty=()
staged=0 unstaged=0 untracked=0 conflicted=0
while IFS= read -r -d '' entry; do
  xy=${entry:0:2}
  path=${entry:3}
  dirty["$path"]=1
  case "$xy" in
    R*|C*) IFS= read -r -d '' orig && dirty["$orig"]=1 ;;
  esac
  case "$xy" in
    '??') untracked=$((untracked + 1)) ;;
    DD|AU|UD|UA|DU|AA|UU) conflicted=$((conflicted + 1)) ;;
    *)
      [ "${xy:0:1}" != " " ] && staged=$((staged + 1))
      [ "${xy:1:1}" != " " ] && unstaged=$((unstaged + 1))
      ;;
  esac
done < <(git status --porcelain=v1 -z --untracked-files=all)

if [ ${#dirty[@]} -eq 0 ]; then
  echo "WORKTREE: clean"
else
  echo "WORKTREE: dirty (staged=$staged unstaged=$unstaged untracked=$untracked conflicted=$conflicted)"
fi

has_local=1
git rev-parse --verify --quiet HEAD >/dev/null || has_local=0
[ $has_local -eq 1 ] && echo "LOCAL_HEAD: $(git log -1 --format='%h %s')" || echo "LOCAL_HEAD: (no commits yet)"

if fetch_out=$(git fetch "$remote" 2>&1); then
  echo "FETCH: ok"
else
  echo "FETCH: failed"
  printf '%s\n' "$fetch_out" | sed 's/^/  /'
  finish fetch-failed 5 "Could not reach '$remote' (offline or authentication problem). Nothing was changed; work from local files and sync later."
fi

upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null) || upstream="$remote/$branch"
echo "UPSTREAM: $upstream"

if ! git rev-parse --verify --quiet "refs/remotes/$upstream" >/dev/null; then
  if [ $has_local -eq 0 ]; then
    finish no-commits-anywhere 0 "Neither the local branch nor '$upstream' has commits yet. The user makes and pushes the first commit."
  fi
  finish remote-branch-missing 0 "Local '$branch' has commits that are not on GitHub ('$upstream' does not exist yet). Nothing to pull; the user pushes when ready."
fi

if [ $has_local -eq 0 ]; then
  finish local-unborn-remote-has-history 3 \
    "GitHub has history on '$upstream' but this local branch has no commits. Nothing was changed." \
    "Do not overwrite local files. Ask the user how to combine them (for example, clone fresh and copy local files in)."
fi

ahead=$(git rev-list --count "$upstream..HEAD")
behind=$(git rev-list --count "HEAD..$upstream")
echo "AHEAD: $ahead"
echo "BEHIND: $behind"
if [ "$behind" -gt 0 ]; then
  echo "INCOMING_COMMITS:"
  git log --oneline --no-decorate "HEAD..$upstream" | sed 's/^/  /'
  echo "INCOMING_FILES:"
  git diff --name-status --no-renames "HEAD...$upstream" | sed 's/^/  /'
fi

if [ "$ahead" -eq 0 ] && [ "$behind" -eq 0 ]; then
  finish up-to-date 0
fi
if [ "$behind" -eq 0 ]; then
  finish ahead 0 "$ahead local commit(s) are not on GitHub yet. Nothing to pull; the user pushes when ready."
fi
if [ "$ahead" -gt 0 ]; then
  finish diverged 3 \
    "Local and GitHub both have new commits ($ahead local, $behind on GitHub). Nothing was changed." \
    "Ask the user how to integrate (for example: git pull --rebase, or a merge) before anyone pushes."
fi

# From here the branch is strictly behind.
if [ $check_only -eq 1 ]; then
  finish behind 0 "Behind by $behind commit(s). --check-only was given, so nothing was pulled."
fi
if [ $conflicted -gt 0 ]; then
  finish behind-unsafe-conflicts 3 "The working tree has unresolved conflicts. Nothing was pulled."
fi

overlap=()
while IFS= read -r -d '' f; do
  [ -n "${dirty[$f]+x}" ] && overlap+=("$f")
done < <(git diff --name-only --no-renames -z HEAD "$upstream")
if [ ${#overlap[@]} -gt 0 ]; then
  echo "OVERLAP:"
  printf '  %s\n' "${overlap[@]}"
  finish behind-blocked-by-local-changes 3 \
    "Incoming commits change files that have local uncommitted changes. Nothing was pulled." \
    "Ask the user to commit or stash those changes first; never discard them."
fi

if merge_out=$(git merge --ff-only "$upstream" 2>&1); then
  echo "PULLED: fast-forwarded $behind commit(s); HEAD is now $(git log -1 --format='%h %s')"
  finish pulled 0
fi
printf '%s\n' "$merge_out" | sed 's/^/  /'
finish pull-failed 3 "Git refused the fast-forward; nothing was changed."

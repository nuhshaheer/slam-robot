#!/usr/bin/env bash
# test_agent_scripts.sh - Tests for the /catchup and /wrap helper scripts and the no-push hook.
#
# Builds throwaway Git repositories in a temporary directory. A plain local repository stands
# in for GitHub, so the tests never use the network and never push anywhere. The real project
# repository is not touched, and Git's global/system configuration is isolated for the run.
#
# Usage: bash .claude/scripts/tests/test_agent_scripts.sh
# Exit:  0 if every test passes, 1 otherwise.

set -u

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
scripts=$(cd "$here/.." && pwd)
claude_dir=$(cd "$scripts/.." && pwd)
hook="$claude_dir/hooks/guard_no_push.sh"
template="$claude_dir/skills/wrap/session-log-template.md"

work=$(mktemp -d "${TMPDIR:-/tmp}/sat.XXXXXX")
trap 'rm -rf "$work"' EXIT

# Isolate Git configuration so the user's settings (autocrlf, credentials, hooks) don't leak in.
export GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL="$work/gitconfig"
git config --global user.name "Test User"
git config --global user.email "test@example.invalid"
git config --global init.defaultBranch main
git config --global core.autocrlf false
git config --global advice.detachedHead false
git config --global core.longpaths true   # Windows: avoid the 260-character path limit
export PYTHONDONTWRITEBYTECODE=1

passes=0
fails=0
skips=0
ok()   { echo "PASS: $1"; passes=$((passes + 1)); }
skip() { echo "SKIP: $1"; skips=$((skips + 1)); }
bad()  {
  echo "FAIL: $1"
  fails=$((fails + 1))
  [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/      /'
  return 0
}
check() { # name, then a command that must succeed
  local name=$1
  shift
  if "$@"; then ok "$name"; else bad "$name"; fi
}
file_is() { [ -f "$1" ] && [ "$(cat "$1")" = "$2" ]; }

python_bin=""
for py in python3 python; do
  if command -v "$py" >/dev/null 2>&1 && "$py" -c "import sys" >/dev/null 2>&1; then python_bin=$py; break; fi
done

# ======================================================================================
echo "== git_sync.sh =="

new_scenario() { # name -> prints the scenario dir. origin = stand-in for GitHub, local = clone.
  local d="$work/$1"
  mkdir -p "$d/origin"
  (cd "$d/origin" && git init -q && printf 'base\n' >a.txt && printf 'keep\n' >b.txt &&
    git add -A && git commit -qm base) || return 1
  git clone -q "$d/origin" "$d/local" || return 1
  printf '%s' "$d"
}
commit_file() { # repo-dir path content
  (cd "$1" && mkdir -p "$(dirname "$2")" && printf '%s\n' "$3" >"$2" && git add -A && git commit -qm "change $2")
}
head_of() { git -C "$1" rev-parse HEAD; }
run_sync() { # scenario-dir [args...]; sets out and rc
  local d=$1
  shift
  out=$(cd "$d/local" && bash "$scripts/git_sync.sh" "$@" 2>&1)
  rc=$?
}
expect_result() { # test-name result exit-code
  if grep -qx "RESULT: $2" <<<"$out" && [ "$rc" -eq "$3" ]; then
    ok "$1"
  else
    bad "$1 (expected RESULT: $2 and exit $3, got exit $rc)" "$out"
  fi
}

d=$(new_scenario s01)
run_sync "$d"
expect_result "sync: already up to date" up-to-date 0

d=$(new_scenario s02)
commit_file "$d/origin" c.txt "new on github"
run_sync "$d"
expect_result "sync: behind with clean tree fast-forwards" pulled 0
check "sync: local HEAD equals GitHub HEAD after the pull" [ "$(head_of "$d/local")" = "$(head_of "$d/origin")" ]
check "sync: pulled file arrived" file_is "$d/local/c.txt" "new on github"

d=$(new_scenario s03)
before=$(head_of "$d/local")
commit_file "$d/origin" c.txt "new on github"
run_sync "$d" --check-only
expect_result "sync: --check-only reports behind" behind 0
check "sync: --check-only changes nothing" [ "$(head_of "$d/local")" = "$before" ]

d=$(new_scenario "s 04")
printf 'my local edit\n' >"$d/local/b.txt"
commit_file "$d/origin" a.txt "edited on github"
run_sync "$d"
expect_result "sync: unrelated uncommitted edit still allows fast-forward (path with spaces)" pulled 0
check "sync: unrelated local edit preserved" file_is "$d/local/b.txt" "my local edit"
check "sync: incoming change applied" file_is "$d/local/a.txt" "edited on github"

d=$(new_scenario s05)
printf 'my local edit\n' >"$d/local/a.txt"
before=$(head_of "$d/local")
commit_file "$d/origin" a.txt "edited on github"
run_sync "$d"
expect_result "sync: incoming change to a locally edited file is blocked" behind-blocked-by-local-changes 3
check "sync: blocked pull keeps the local edit" file_is "$d/local/a.txt" "my local edit"
check "sync: blocked pull leaves HEAD unchanged" [ "$(head_of "$d/local")" = "$before" ]

d=$(new_scenario s06)
printf 'mine\n' >"$d/local/new.txt"
commit_file "$d/origin" new.txt "theirs"
run_sync "$d"
expect_result "sync: incoming file that collides with an untracked local file is blocked" behind-blocked-by-local-changes 3
check "sync: untracked local file preserved" file_is "$d/local/new.txt" "mine"

d=$(new_scenario "s 07")
mkdir -p "$d/local/dir with space"
printf 'mine\n' >"$d/local/dir with space/file one.txt"
commit_file "$d/origin" "dir with space/file one.txt" "theirs"
run_sync "$d"
expect_result "sync: overlap detection works for paths with spaces" behind-blocked-by-local-changes 3
check "sync: spaced-path local file preserved" file_is "$d/local/dir with space/file one.txt" "mine"

d=$(new_scenario s08)
commit_file "$d/local" local.txt "local only"
run_sync "$d"
expect_result "sync: ahead is reported, nothing pulled or pushed" ahead 0

d=$(new_scenario s09)
commit_file "$d/local" local.txt "local only"
commit_file "$d/origin" remote.txt "github only"
before=$(head_of "$d/local")
run_sync "$d"
expect_result "sync: diverged history stops without changes" diverged 3
check "sync: diverged leaves HEAD unchanged" [ "$(head_of "$d/local")" = "$before" ]

d=$(new_scenario s10)
git -C "$d/local" checkout -q --detach
run_sync "$d"
expect_result "sync: detached HEAD stops" detached-head 3

d=$(new_scenario s11)
git -C "$d/local" rev-parse HEAD >"$d/local/.git/MERGE_HEAD"
run_sync "$d"
expect_result "sync: merge in progress stops" operation-in-progress 3

d="$work/s12"
mkdir -p "$d/local"
(cd "$d/local" && git init -q && printf 'x\n' >x.txt && git add -A && git commit -qm x)
run_sync "$d"
expect_result "sync: missing remote is reported" no-remote 3

d="$work/s13"
mkdir -p "$d/origin" "$d/local"
git -C "$d/origin" init -q
git -C "$d/local" init -q
git -C "$d/local" remote add origin "$d/origin"
run_sync "$d"
expect_result "sync: empty GitHub repo and no local commits" no-commits-anywhere 0

commit_file "$d/local" first.txt "first"
run_sync "$d"
expect_result "sync: local commits but GitHub branch missing" remote-branch-missing 0

d=$(new_scenario s14)
rm -rf "$d/local"
mkdir -p "$d/local"
git -C "$d/local" init -q
git -C "$d/local" remote add origin "$d/origin"
printf 'local work\n' >"$d/local/notes.txt"
run_sync "$d"
expect_result "sync: GitHub has history but local has no commits" local-unborn-remote-has-history 3
check "sync: local files untouched when local has no commits" file_is "$d/local/notes.txt" "local work"

d=$(new_scenario s15)
git -C "$d/local" remote set-url origin "$work/does-not-exist"
run_sync "$d"
expect_result "sync: unreachable remote is reported" fetch-failed 5

mkdir -p "$work/plain-dir"
out=$(cd "$work/plain-dir" && bash "$scripts/git_sync.sh" 2>&1)
rc=$?
expect_result "sync: outside a Git repo" not-a-repo 4

# ======================================================================================
echo "== check_docs.sh =="

make_docs() { # dir: a minimal, valid documentation set with one session log
  local d=$1
  mkdir -p "$d/docs/sessions"
  for f in CLAUDE.md README.md docs/README.md docs/PROJECT_BACKGROUND.md docs/TODO.md .gitignore; do printf '# %s\n' "$f" >"$d/$f"; done
  printf '# Status\n\n**Last updated:** 2026-01-02\n' >"$d/docs/PROJECT_STATUS.md"
  printf '# Decisions\n\n### D-001: Example\n- **Status:** accepted\n\n### D-002: Other\n- **Status:** tentative (waiting)\n' >"$d/docs/DECISIONS.md"
  cp "$template" "$d/docs/sessions/2026-01-02-test.md"
  printf '# Sessions\n\n| Date | Log |\n|---|---|\n| 2026-01-02 | [2026-01-02-test.md](2026-01-02-test.md) |\n' >"$d/docs/sessions/SESSION_LOG.md"
}
run_docs() { out=$(bash "$scripts/check_docs.sh" "$1" 2>&1); rc=$?; }
expect_docs() { # name expected-exit [text that must appear]
  if [ "$rc" -eq "$2" ] && { [ -z "${3:-}" ] || grep -qF -- "$3" <<<"$out"; }; then ok "$1"; else bad "$1 (expected exit $2${3:+ and '$3'}, got $rc)" "$out"; fi
}

d="$work/docs-valid"; make_docs "$d"; run_docs "$d"
expect_docs "docs: valid set passes (template has every required section)" 0

d="$work/docs-unindexed"; make_docs "$d"; cp "$template" "$d/docs/sessions/2026-01-03-extra.md"
printf '**Last updated:** 2026-01-03\n' >"$d/docs/PROJECT_STATUS.md"; run_docs "$d"
expect_docs "docs: session log missing from index fails" 1 "not listed"

d="$work/docs-dup-index"; make_docs "$d"
printf '| 2026-01-02 | [2026-01-02-test.md](2026-01-02-test.md) |\n' >>"$d/docs/sessions/SESSION_LOG.md"; run_docs "$d"
expect_docs "docs: duplicate index entry fails" 1 "listed 2 times"

d="$work/docs-missing-log"; make_docs "$d"
printf '| 2026-01-01 | [2026-01-01-gone.md](2026-01-01-gone.md) |\n' >>"$d/docs/sessions/SESSION_LOG.md"; run_docs "$d"
expect_docs "docs: index link to a missing log fails" 1 "missing log"

d="$work/docs-missing-section"; make_docs "$d"
grep -vx '## Failed approaches' "$d/docs/sessions/2026-01-02-test.md" >"$work/tmp.md" && mv "$work/tmp.md" "$d/docs/sessions/2026-01-02-test.md"
run_docs "$d"
expect_docs "docs: session log without a required section fails" 1 "Failed approaches"

d="$work/docs-bad-status"; make_docs "$d"
printf '\n### D-003: Bad\n- **Status:** maybe\n' >>"$d/docs/DECISIONS.md"; run_docs "$d"
expect_docs "docs: invalid decision status fails" 1 "invalid status 'maybe'"

d="$work/docs-dup-decision"; make_docs "$d"
printf '\n### D-001: Again\n- **Status:** accepted\n' >>"$d/docs/DECISIONS.md"; run_docs "$d"
expect_docs "docs: duplicate decision ID fails" 1 "duplicate decision ID D-001"

d="$work/docs-broken-link"; make_docs "$d"
printf 'See [the plan](docs/NOPE.md).\n' >>"$d/README.md"; run_docs "$d"
expect_docs "docs: broken relative link fails" 1 "broken link"

d="$work/docs-stale-status"; make_docs "$d"
printf '**Last updated:** 2025-12-31\n' >"$d/docs/PROJECT_STATUS.md"; run_docs "$d"
expect_docs "docs: status older than the newest session log fails" 1 "older than the newest session log"

d="$work/docs-missing-file"; make_docs "$d"; rm "$d/docs/TODO.md"; run_docs "$d"
expect_docs "docs: missing required file fails" 1 "missing or empty: docs/TODO.md"

d="$work/docs-dup-session"; make_docs "$d"
sed 's/^\*\*Session ID:\*\*.*/**Session ID:** abc/' "$template" >"$d/docs/sessions/2026-01-02-test.md"
cp "$d/docs/sessions/2026-01-02-test.md" "$d/docs/sessions/2026-01-02-test-2.md"
printf '| 2026-01-02 | [2026-01-02-test-2.md](2026-01-02-test-2.md) |\n' >>"$d/docs/sessions/SESSION_LOG.md"; run_docs "$d"
expect_docs "docs: two logs for one session (same date and ID) warn" 0 "possible duplicate log"

# ======================================================================================
echo "== repo_audit.sh =="

d="$work/audit"
mkdir -p "$d"
(cd "$d" && git init -q && printf 'ignored.log\n' >.gitignore && printf 'one\n' >tracked.txt && git add -A && git commit -qm init)
printf 'new\n' >"$d/new.txt"
printf 'noise\n' >"$d/ignored.log"
out=$(cd "$d" && bash "$scripts/repo_audit.sh" --no-fetch 2>&1); rc=$?
check "audit: clean audit exits 0" [ "$rc" -eq 0 ]
check "audit: new file is a commit candidate" grep -qx "  new.txt" <<<"$(sed -n '/Candidate files/,/CANDIDATE_COUNT/p' <<<"$out")"
check "audit: ignored file is not a commit candidate" bash -c '! sed -n "/Candidate files/,/CANDIDATE_COUNT/p" <<<"$1" | grep -q ignored.log' _ "$out"
check "audit: ignored file is listed as ignored" grep -q "ignored.log" <<<"$(sed -n '/Ignored files present/,/Candidate files/p' <<<"$out")"

prefix="gh""p_"
fake_token="$prefix$(printf 'a%.0s' $(seq 1 36))"
printf 'token = %s\n' "$fake_token" >"$d/leak.txt"
printf '#!/usr/bin/env bash\r\necho hi\r\n' >"$d/crlf.sh"
out=$(cd "$d" && bash "$scripts/repo_audit.sh" --no-fetch 2>&1); rc=$?
check "audit: fake token is flagged and exit code is 2" [ "$rc" -eq 2 ]
check "audit: flagged line names the file" grep -q "leak.txt:" <<<"$out"
check "audit: CRLF script is flagged" grep -qx "  crlf.sh" <<<"$out"

# ======================================================================================
echo "== guard_no_push hook =="

json_escape() { local s=$1; s=${s//\\/\\\\}; s=${s//\"/\\\"}; s=${s//$'\n'/\\n}; printf '%s' "$s"; }
hook_rc() { # tool-name command -> exit code of the hook
  printf '{"tool_name":"%s","tool_input":{"command":"%s"}}' "$1" "$(json_escape "$2")" | bash "$hook" 2>/dev/null
  echo $?
}
expect_block() { local r; r=$(hook_rc "${2:-Bash}" "$1"); if [ "$r" = 2 ]; then ok "hook blocks: $1"; else bad "hook should block (exit 2, got $r): $1"; fi; }
expect_allow() { local r; r=$(hook_rc "${2:-Bash}" "$1"); if [ "$r" = 0 ]; then ok "hook allows: $1"; else bad "hook should allow (exit 0, got $r): $1"; fi; }

if [ -z "$python_bin" ]; then
  skip "hook tests need Python (python3 or python)"
else
  expect_block 'git push'
  expect_block 'git push -u origin main'
  expect_block 'git push --force origin HEAD'
  expect_block 'git -C "/c/some dir" push'
  expect_block 'git -c http.extraHeader=x push origin main'
  expect_block 'git --no-pager push'
  expect_block 'cd repo && git push'
  expect_block 'git status; git push'
  expect_block '/usr/bin/git push'
  expect_block 'git.exe push origin main'
  expect_block 'bash -c "git push origin main"'
  expect_block 'echo "$(git push)"'
  expect_block 'gh repo create slam-robot --private --source . --push'
  expect_block 'gh pr create --fill'
  expect_block 'gh -R owner/repo pr create'
  expect_block 'gh release create v1.0'
  expect_block 'gh repo sync'
  expect_block 'git push origin main' PowerShell
  expect_allow 'git status'
  expect_allow 'git fetch origin && git pull --ff-only'
  expect_allow 'git log --grep=push'
  expect_allow 'git stash push -m wip'
  expect_allow 'git commit -m "docs: explain how to push"'
  expect_allow 'grep -n "git push" README.md'
  expect_allow 'echo "SYNC: (first push needs: git push -u origin main)"'
  expect_allow 'gh repo create slam-robot --private --description "Docs"'
  expect_allow 'gh repo view nuhshaheer-2007/slam-robot'
  expect_allow 'git status' PowerShell
  r=$(printf '{"tool_name":"Write","tool_input":{"file_path":"x.md","content":"git push"}}' | bash "$hook" 2>/dev/null; echo $?)
  check "hook allows non-shell tools (Write)" [ "$r" = 0 ]
  r=$(printf 'not json' | bash "$hook" 2>/dev/null; echo $?)
  check "hook allows unparseable input (deny rules still apply)" [ "$r" = 0 ]

  # Static check: the helper scripts themselves contain no push command.
  out=$("$python_bin" - "$claude_dir/hooks" "$scripts"/*.sh "$here"/*.sh <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
import guard_no_push as g
found = []
for path in sys.argv[2:]:
    with open(path, encoding="utf-8") as fh:
        for n, line in enumerate(fh, 1):
            s = line.strip()
            if s and not s.startswith("#") and g.blocked_reason(s):
                found.append("%s:%d: %s" % (path, n, s))
print("\n".join(found))
sys.exit(1 if found else 0)
PY
)
  rc=$?
  if [ $rc -eq 0 ]; then ok "static: helper scripts contain no push commands"; else bad "static: push command found in helper scripts" "$out"; fi
fi

# Fallback path (no Python on PATH). Only possible where /usr/bin has no Python (Git Bash).
if PATH=/usr/bin:/bin command -v python3 >/dev/null 2>&1 || PATH=/usr/bin:/bin command -v python >/dev/null 2>&1; then
  skip "hook fallback without Python (this system has Python in /usr/bin)"
else
  r=$(printf '{"tool_name":"Bash","tool_input":{"command":"cd x && git -C y push origin main"}}' | PATH=/usr/bin:/bin bash "$hook" 2>/dev/null; echo $?)
  check "hook fallback (no Python) blocks git push" [ "$r" = 2 ]
  r=$(printf '{"tool_name":"Bash","tool_input":{"command":"git status"}}' | PATH=/usr/bin:/bin bash "$hook" 2>/dev/null; echo $?)
  check "hook fallback (no Python) allows git status" [ "$r" = 0 ]
fi

# ======================================================================================
echo
echo "SUMMARY: $passes passed, $fails failed, $skips skipped"
[ $fails -eq 0 ]

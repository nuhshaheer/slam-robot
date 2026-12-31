---
name: catchup
description: Start-of-session handoff for the Slam Robot project. Safely syncs from GitHub (fetch, then fast-forward only when safe; never pushes), reads the project docs in order, checks them against the repository, and reports a handoff summary with the next task. Run at the start of every session.
disable-model-invocation: true
argument-hint: "[optional: what you want to work on this session]"
allowed-tools: Bash(bash .claude/scripts/git_sync.sh *) Bash(bash .claude/scripts/check_docs.sh *) Bash(git status *) Bash(git log *) Bash(git diff *) Bash(git rev-parse *) Bash(git ls-files *) Bash(git remote -v *) Bash(git remote get-url *) Bash(git branch --show-current *) Bash(pwd) Read Glob Grep
---

# /catchup: restore project context

Claude session ID: ${CLAUDE_SESSION_ID}
User's focus for this session (may be empty): $ARGUMENTS

**Rules for this command**
- Never push, commit or stage. Never run destructive Git commands: `reset --hard`, `clean`, `checkout -- <path>`, `restore`, `stash drop` or `stash clear`, `rebase`, or anything forced.
- Pull only through `git_sync.sh`. It fast-forwards only when that can't touch local work. Don't run `git pull`, `git merge` or `git rebase` yourself.
- Don't edit project files during `/catchup`. Report problems; fix them only when the user asks, or as part of the task they give you.
- Run every command from the repository root.

## Step 1: Verify the repository
1. Run `git rev-parse --show-toplevel` and `git remote -v`.
2. Confirm this is Slam Robot: `CLAUDE.md` exists at the root and starts with `# CLAUDE.md: instructions for agents working on Slam Robot`, and the `origin` URL ends in `slam-robot.git`.
3. If either check fails, stop and tell the user what you found.

## Step 2: Safely retrieve updates from GitHub
Run `bash .claude/scripts/git_sync.sh`. It prints `KEY: value` lines and ends with `RESULT:`. Act on the result:

| RESULT | Meaning | What to do |
|---|---|---|
| `up-to-date` | Local matches GitHub | Continue |
| `pulled` | Fast-forwarded; `INCOMING_COMMITS` / `INCOMING_FILES` list what arrived | Continue. Read the incoming changes in Step 3 |
| `ahead` | Local commits not on GitHub yet | Continue. Remind the user to push them |
| `no-commits-anywhere`, `remote-branch-missing` | GitHub has nothing on this branch yet | Continue. The user still has to make or push the first commit |
| `behind` (`--check-only` only) | Not pulled by request | Continue |
| `behind-blocked-by-local-changes` | Incoming commits touch files with uncommitted local changes (`OVERLAP` lists them) | **Stop syncing.** Explain, and ask the user to commit or stash those changes. Continue reading docs, but note the local copy is out of date |
| `diverged` | Both sides have new commits | **Stop syncing.** Explain the situation and the options (`git pull --rebase` or a merge, done by the user). Never push |
| `detached-head`, `operation-in-progress`, `behind-unsafe-conflicts`, `pull-failed`, `local-unborn-remote-has-history`, `no-remote` | Unsafe or unusual state | **Stop syncing.** Explain the exact state and the safe next steps. Change nothing |
| `fetch-failed` | Offline or authentication problem | Say GitHub was not checked. Continue from local files |

Also report the `WORKTREE` line: any uncommitted changes that were already present.

## Step 3: Read the documentation, in this order
1. `CLAUDE.md` (already in context; re-read only if Step 2 pulled changes to it)
2. `docs/PROJECT_STATUS.md`
3. `docs/TODO.md`
4. `docs/PROJECT_BACKGROUND.md`
5. `docs/DECISIONS.md`
6. `docs/sessions/SESSION_LOG.md`
7. The most recent one or two session logs. Read older ones only when something needs deeper context.

If Step 2 pulled commits, also read the changed files listed in `INCOMING_FILES`. Look at source code, configuration, tests or `docs/guides/` only when you need them to check a claim.

## Step 4: Verify the documented state
1. Run `bash .claude/scripts/check_docs.sh`. Report every `FAIL` and `WARN`.
2. Cross-check the docs against the repository:
   - Files or folders that `docs/PROJECT_STATUS.md` says exist really exist; things it says are missing really are missing. Use Glob.
   - Every **Verified** claim names its evidence. Flag any that don't.
   - `docs/TODO.md` matches `docs/PROJECT_STATUS.md`: nothing marked done without evidence, and no open task that is clearly already done.
   - Pulled commits or uncommitted changes that the docs don't mention. These may be unfinished work from the last session.
   - Tentative or proposed decisions (for example the drive configuration, D-002) must not be treated as final.
   - Simulation results must not be described as hardware verification.
3. List stale information and contradictions. **Don't rewrite docs or decisions now.** Fixing them is a task for the user to approve, or for `/wrap`.

## Step 5: Handoff summary
Reply with this structure, in plain language, keeping it short:

```
## Catchup: Slam Robot
**Repository:** <root>, branch <branch>, remote <url>. Sync: <RESULT, and what arrived from GitHub or why it was not pulled>
**What the project is:** <1-2 sentences>
**What exists and works (verified):** <bullets, with evidence>
**Implemented but unverified / in progress:** <bullets>
**Recent work:** <from the latest session log(s)>
**Decisions:** <accepted ones>; open: <proposed/tentative ones that matter now>
**Bugs, blockers, open questions:** <bullets>
**Doc check:** <check_docs summary + discrepancies you found>
**Local changes needing attention:** <uncommitted files, unpushed commits, sync problems, or "none">
**Next tasks:** <top 3 from docs/TODO.md, highest priority first>
```

## Step 6: Prepare to work
- If the user gave a focus (`$ARGUMENTS`), connect it to the current state and propose how to start.
- Otherwise propose the highest-priority task from `docs/TODO.md` whose blockers are cleared. If the top tasks need the user (measurements, decisions), say exactly what you need from them.
- Don't start unrelated work. Before substantial changes, confirm the plan with the user unless they already asked for that work.

---
name: wrap
description: End-of-session handoff for the Slam Robot project. Audits the whole repository, updates PROJECT_STATUS, TODO, DECISIONS and BACKGROUND, creates or updates this session's log and the session index, runs checks, and prepares (never pushes) the changes with exact Git commands for the user to run. Safe to re-run in the same session.
disable-model-invocation: true
argument-hint: "[optional session topic, e.g. robot-design]"
allowed-tools: Bash(bash .claude/scripts/repo_audit.sh *) Bash(bash .claude/scripts/check_docs.sh *) Bash(bash .claude/scripts/tests/test_agent_scripts.sh *) Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git rev-parse *) Bash(git ls-files *) Bash(git check-ignore *) Bash(git remote -v *) Bash(git remote get-url *) Bash(git branch --show-current *) Bash(cygpath *) Bash(date *) Bash(pwd) Read Glob Grep
---

# /wrap: audit, document and hand off

Claude session ID: ${CLAUDE_SESSION_ID}
Topic hint from the user (may be empty): $ARGUMENTS

**Rules for this command**
- **Never push or publish to GitHub.** That means no `git push` in any form, and no `gh pr create`, `gh release ...`, `gh repo sync` or `gh repo create --push`. Deny rules and a hook enforce this; don't try to get around them.
- **Don't commit** unless the user explicitly asked for a commit in this conversation. By default, leave everything in the working tree.
- **Don't stage** unless asked. Never use `git add .` or `git add -A`.
- Never discard or overwrite the user's changes: no `reset --hard`, `clean`, `restore`, `checkout -- <path>`, or stash drops.
- Record only what really happened. Never invent results. Simulation is not hardware verification.
- Don't rewrite earlier sessions' logs. Only this session's log may be created or edited.
- Run every command from the repository root.

## Step 1: Audit the whole project (before changing anything)
1. Run `bash .claude/scripts/repo_audit.sh`. It reports branch, remote, sync state, recent commits, staged, unstaged, untracked and ignored files, commit candidates, large files, CRLF scripts and possible secrets.
   - **Exit code 2 means possible secrets.** Stop. Show the user the flagged lines. Never include those files in the commit commands until the user has reviewed them.
2. Inspect the changes: `git diff` for tracked files, and read the new untracked files that are commit candidates.
3. **Separate this session's work from changes that were already there.** Use what you did in this conversation (and the `WORKTREE` line from `/catchup`, if it ran). If a change wasn't made in this session and you can't tell where it came from, label it "pre-existing, not from this session" and let the user decide. Never claim it as this session's work.
4. Read `docs/PROJECT_STATUS.md`, `docs/TODO.md`, `docs/DECISIONS.md`, `docs/PROJECT_BACKGROUND.md`, `docs/sessions/SESSION_LOG.md` and the latest session log. Review the source code, configuration, tests and hardware notes related to what changed.
5. Write down the findings:
   - what was completed, partly done or only attempted
   - bugs, failed approaches and discoveries
   - decisions made or changed
   - documentation that is now out of date or contradictory
   - earlier work missing from the docs
   - generated files, secrets and unrelated changes that must not be committed

Don't treat something as done just because it was discussed or attempted.

## Step 2: Update the project state
Update every file that needs it, and only those. Don't touch files mechanically.
- **`docs/PROJECT_STATUS.md`:** rewrite it so it describes the **whole project as it is now**, not just this session. Cover sections 1–13, use the status words from `CLAUDE.md`, and set `**Last updated:** YYYY-MM-DD (session <log name>)` and the last local commit.
- **`docs/TODO.md`:** mark tasks done only with evidence, add newly found work, record blockers, and keep it consistent with the status file.
- **`docs/DECISIONS.md`:** add new entries (next free `D-NNN`). Update the status of changed ones. To replace a decision, mark the old one `superseded` and say why. Never delete. Only the user can make a design decision `accepted`.
- **`docs/PROJECT_BACKGROUND.md`:** lasting requirements, constraints, environment facts and lessons learned.
- **`CLAUDE.md`, `README.md`, `docs/ROADMAP.md`, `docs/guides/`:** only if instructions, structure, setup steps, workflows or the plan changed.

**This session's log.** Use the template in `.claude/skills/wrap/session-log-template.md` and keep every heading.
1. Get today's date: `date +%F`.
2. Look for an existing log for this session: Grep `docs/sessions/` for the line `**Session ID:** ${CLAUDE_SESSION_ID}`, and keep only files whose name starts with today's date.
   - **Found** (`/wrap` is being re-run): update that file in place, keep its filename, and update its row in `SESSION_LOG.md` in place.
   - **Not found, and the session did meaningful work** (files changed, decisions made, experiments, measurements or research recorded): create `docs/sessions/<today>-<topic>.md`, where `<topic>` is a short lowercase-hyphenated slug from `$ARGUMENTS` or the session's main work. If that filename already exists (another session), add `-2`, `-3`, and so on. Fill in every section; write "None" where one doesn't apply. Add exactly one row to `SESSION_LOG.md`.
   - **Not found, and nothing meaningful happened:** don't create a log or an index row. Say so in the report.
3. In the Commit section, record the local commit hash if the user committed during the session. Otherwise write "Not committed yet; changes left in the working tree for the user."

How session identity works (a documented limitation): a session is the Claude session ID plus the date. A session that runs past midnight gets a second log on the new date, which should link to the first. A new Claude session on the same topic gets its own log.

## Step 3: Verify the implementation
- If anything in `.claude/scripts/` or `.claude/hooks/` changed, run `bash .claude/scripts/tests/test_agent_scripts.sh` and record the summary line.
- Run whatever checks fit the changes: builds, unit or integration tests, linters, configuration validation, simulation. Right now the agent-tooling tests are the only automated tests. When robot code exists, add its build and test commands here and to `CLAUDE.md`.
- Hardware counts as verified **only** if it was tested on the physical hardware during this session (by the user, or with their report). If something couldn't be tested (missing hardware, dependencies or credentials), say so.
- Record every command and its outcome in the log's "Tests and results" section. Label each item: implemented / tested successfully / tested unsuccessfully / not tested / hardware verified. Never hide a failing test.

## Step 4: Check consistency and handoff quality
1. Run `bash .claude/scripts/check_docs.sh`. It must end with `0 failure(s)`. Fix the docs and re-run until it does. Report any warnings.
2. Confirm each of these:
   - [ ] `docs/PROJECT_STATUS.md` matches the actual files and the known hardware state.
   - [ ] `docs/TODO.md` matches the implementation and the status file.
   - [ ] The session log describes real work and real test results.
   - [ ] `docs/DECISIONS.md` has every important new decision.
   - [ ] Discoveries and failed approaches are recorded.
   - [ ] Open questions are listed explicitly.
   - [ ] No unsupported claims or invented results.
   - [ ] A new agent could find the next task from the files alone.
   - [ ] No secrets or private data are among the files to commit.

## Step 5: Prepare the local Git changes
1. Re-run `bash .claude/scripts/repo_audit.sh` to see the final state.
2. Sort every candidate file into one of three groups:
   - **include:** this session's project and documentation changes
   - **exclude:** generated files, secrets, unrelated files (give the reason)
   - **pre-existing user change:** the user decides
3. If something is already staged, say exactly what, and account for it in the commands (keep it, or `git restore --staged <file>` to unstage; that only unstages and loses nothing).
4. Check that `.gitignore` covers anything generated that showed up.
5. Read the audit's `SYNC` line before writing any push command:
   - `up-to-date` or `ahead`: commit, then `git push`.
   - `remote-branch-missing` or `no-commits-anywhere`: the first push is `git push -u origin main`.
   - `behind`: the user must integrate first. Give `git pull --ff-only` before the commit, and say that `/catchup` does it safely.
   - `diverged` or `local-unborn-remote-has-history`: **don't give a push command.** Explain the situation and how to integrate safely (for example, commit first, then `git pull --rebase`, resolve, then push). Never force-push.
6. Confirm the commands won't discard anything and that no force-push is needed.

## Step 6: Give the user exact commands
Write a copy-paste block that matches the **real** state: real file list, branch and remote. Include:
- **Where:** the project folder. Get it with `git rev-parse --show-toplevel`; on Windows, `cygpath -w` gives the Windows form. Give the `cd` line for Git Bash (`cd "/c/..."`) and for PowerShell (`cd "C:\..."`). Paths contain spaces, so quote them.
- **Which terminal:** the VS Code integrated terminal (*Terminal → New Terminal*, which opens in the project folder), or any Git Bash / PowerShell window.
- **The commands:**
  1. `git status`
  2. `git diff` (tracked files)
  3. `git add -- <explicit list of included files>`
  4. `git diff --cached --stat`
  5. `git commit -m "<suggested message>"`
  6. the push command chosen in Step 5
- **What each command does**, one line each.
- **What to check first:** files to review, and files left out on purpose.
- **What success looks like:** for example, `git status` says "Your branch is up to date with 'origin/main'" and the commit shows at https://github.com/nuhshaheer/slam-robot/commits/main.

## Step 7: Re-running `/wrap`
`/wrap` is safe to run again in the same session.
- It updates this session's existing log and index row instead of adding new ones.
- It doesn't commit.
- It doesn't rewrite older logs.
- It never pushes.
If a step fails partway, leave the files as they are, report what finished and what didn't, and keep the user's work.

## Step 8: Final report
End with these sections, kept short, all matching the repository as it actually is:
1. **Current project state:** what the project can actually do now.
2. **Session accomplishments:** what changed this session.
3. **Documentation updates:** files created or updated.
4. **Verification:** tests run and results; what is still unverified.
5. **Known issues:** bugs, blockers, open questions.
6. **Next steps:** the top tasks for the next agent.
7. **Local Git state:** branch, changed files, and whether anything is staged or committed.
8. **Manual GitHub commands:** the block from Step 6.
9. **Remaining actions for the user.**

Then say, **only if it is true**: **"Nothing has been pushed to GitHub. The changes are ready for you to review and push using the commands below."** (Put the commands right after it, or point to section 8.)

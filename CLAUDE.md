# CLAUDE.md: instructions for agents working on Slam Robot

## Project in one paragraph
Slam Robot is a portfolio and learning project. The goal is a small mobile robot that maps the user's room with a 2D lidar (SLAM) and then navigates it on its own, using ROS 2. The headline result is a measured comparison of how well the robot knows its position: wheel odometry alone vs. sensor fusion (EKF) vs. lidar SLAM. The project is in the **planning and design stage**: parts were ordered on 2027-01-01 (D-028), but no robot is built and no robot code exists yet. **The drive configuration isn't formally confirmed** (D-002); the ordered parts are for two wheels plus a caster. Do not assume mecanum wheels or any other unconfirmed hardware choice.

## Start of every session
Run `/catchup`. It syncs safely from GitHub and reads the docs. If you can't run it, read in this order:
1. `CLAUDE.md` (this file)
2. `docs/PROJECT_STATUS.md`: current state; the source of truth for "what exists and works"
3. `docs/TODO.md`: what to do next
4. `docs/PROJECT_BACKGROUND.md`: durable context, requirements, options, environment
5. `docs/DECISIONS.md`: what's decided, what's tentative, and why
6. `docs/sessions/SESSION_LOG.md`, then the most recent session log or two
7. Only when needed: `docs/ROADMAP.md`, `docs/RESEARCH.md`, `docs/guides/*.md`

## Commands
- **`/catchup`**: verifies the repo, runs `.claude/scripts/git_sync.sh` (fetch, then fast-forward only when safe, never push), reads the docs, runs `.claude/scripts/check_docs.sh`, compares docs with the repo, and reports a handoff summary and the next task.
- **`/wrap`**: audits the repo (`.claude/scripts/repo_audit.sh`), updates every relevant doc, creates or updates this session's log and the index, runs checks, and gives the user exact Git commands to commit and push **themselves**.
- Both live in `.claude/skills/`. Their helper scripts are tested by `bash .claude/scripts/tests/test_agent_scripts.sh`. Run that after changing anything in `.claude/scripts/` or `.claude/hooks/`.

## Git rules (strict)
- **Never push to GitHub.** No `git push` in any form, and no `gh` command that pushes or publishes (`gh pr create`, `gh release ...`, `gh repo sync`, `gh repo create --push`). The user runs every push. This is enforced by deny rules in `.claude/settings.json` and by the `.claude/hooks/guard_no_push.sh` PreToolUse hook. Don't try to work around them.
- **Don't commit** unless the user explicitly asks in the current conversation. The default is to leave changes in the working tree and hand the user the commands.
- Fetching and fast-forward pulls are allowed, through `git_sync.sh`.
- Never use `git reset --hard`, `git clean`, `git checkout -- <path>`, `git restore` on user changes, force-push, history rewrites or branch deletion. Never discard the user's uncommitted work.
- Never stage blindly (`git add .` or `git add -A`). Stage explicit paths that you have reviewed.
- Branch: `main`. Remote: `origin` = `https://github.com/nuhshaheer/slam-robot` (private). The GitHub account was renamed from `nuhshaheer-2007` to `nuhshaheer` before 2026-11-05; old URLs redirect, but use the new name.
- Commit messages: short imperative summary line, then details if needed.

## Documentation rules
Keep project knowledge **in the repository**, not in conversation history. A new agent must be able to continue from the files alone.

| File | Holds | Update when |
|---|---|---|
| `docs/PROJECT_STATUS.md` | The current state, concise | Anything about the current state changes |
| `docs/TODO.md` | Actionable tasks by priority, with how to verify each | Tasks are found, done or blocked |
| `docs/PROJECT_BACKGROUND.md` | Durable context: purpose, requirements, constraints, options, environment | Lasting facts are learned |
| `docs/DECISIONS.md` | Chronological decision record (never delete; supersede) | A decision is made, changed or reopened |
| `docs/sessions/SESSION_LOG.md` | Index: one row per session log | A session log is created or updated |
| `docs/sessions/YYYY-MM-DD-topic.md` | Detailed history of one session | `/wrap` |
| `README.md` | Public overview and navigation | Setup, structure or workflow changes |
| `docs/README.md` | Index of everything in `docs/` | A document or folder is added, moved or removed |
| `docs/RESEARCH.md` | Similar projects, facts and sources | Something is researched |
| `docs/guides/` | Step-by-step guides, and how to use this repo with Claude Code | A step or the workflow changes |
| `docs/ROADMAP.md` | Proposed build plan (planned, not done) | The plan changes |

**Status words** (use them exactly, everywhere):
- **Verified:** supported by an actual test result or other evidence (say what).
- **Implemented (unverified):** present in code or design, not adequately tested.
- **In progress:** partly implemented.
- **Planned:** not started.
- **Blocked:** can't proceed until a named dependency is resolved.
- **Tentative:** a possible direction, not finalized.

Rules:
- Never invent hardware specs, measurements, test results or history. Write "unknown" or "not measured yet".
- Keep three things distinct: a feature described in docs, a feature present in code, and a feature that works. **Simulation is not hardware verification.**
- Record failed approaches and why they failed, so nobody repeats them.
- Mark uncertainty explicitly ("user-reported, not verified", "estimate").
- Decision statuses in `docs/DECISIONS.md`: proposed, tentative, accepted, rejected, superseded. Only the user can make a design decision "accepted".
- Don't rewrite historical session logs. Only the current session's log may be edited.
- `check_docs.sh` must pass before a handoff.

## Working with the user
- Explain in plain language and define jargon. The user is learning (robotics, ROS, Git) and prefers step-by-step progress.
- Budget matters: buy parts only when their step comes up, and avoid parts that might go unused.
- Ask before making design decisions. Present options with a recommendation and let the user decide.

## Environment notes
- Current machine: Windows 11 laptop. Claude Code runs in VS Code; its Bash tool is Git Bash. The project folder is `C:\Users\nuhbm\OneDrive\Desktop\nuhs projects\slam robot`. On 2026-10-29 it was still named `1 - Mecanum SLAM Robot`, with a rename pending (D-017); check which name exists. Paths contain spaces, so always quote them. Neither name implies a drive type.
- The project folder is inside OneDrive. OneDrive sync and Git can occasionally conflict (locked files). If Git reports a lock or a strange error, pause OneDrive sync and retry. GitHub, not OneDrive, is the backup of record.
- The user plans to move development to Linux (Ubuntu + ROS 2) later; see `docs/guides/01-laptop-setup.md`. Keep scripts portable (bash, LF line endings, enforced by `.gitattributes`).
- Python is available as `python3` and `python`. jq is not installed.
- If the push-guard hook ever blocks a harmless command (for example a heredoc that writes text containing "git push"), use the Write tool for file content instead.

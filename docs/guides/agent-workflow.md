# Working with Claude Code: `/catchup` and `/wrap`

This repo is set up so that one AI session can end and a brand-new one can pick up exactly where it left off, using only the files in the repo.

- **Start of a session: type `/catchup`.**
  - It checks the repo and safely pulls new commits from GitHub (fast-forward only; it stops and explains if anything could overwrite your work).
  - It reads the docs in order, checks them against the actual files, and reports what exists, what's next, and any problems.
- **End of a session: type `/wrap`.**
  - It audits the whole repo, updates the status, TODO, decisions and background files, and writes this session's log (or updates it if you run `/wrap` again).
  - It runs the checks and tells you exactly which Git commands to run.
- **Claude never pushes to GitHub.** That's enforced by permission rules and a hook in `.claude/`. You run every push yourself.

The rules agents follow are in [CLAUDE.md](../../CLAUDE.md).

## Setup
Needs Git, GitHub CLI (`gh`), bash (Git Bash on Windows), Python 3 and Claude Code.

```bash
git clone https://github.com/nuhshaheer/slam-robot.git        # clone not tested yet
cd slam-robot
bash .claude/scripts/tests/test_agent_scripts.sh               # tests for the helper scripts
```
The repository is private for now, so cloning needs access (`gh auth login`).

For robot development (Ubuntu 24.04 + ROS 2 Jazzy), follow [01-laptop-setup.md](01-laptop-setup.md). Its commands were taken from the official docs but **have not been run on this project's laptop yet**.

## Committing and pushing after `/wrap`
`/wrap` ends with a ready-to-copy list of commands for the current state of the repo. Run them yourself in a terminal **in the project folder**. In VS Code, use *Terminal → New Terminal*; it opens in the project folder. Typical shape:

```bash
git status                     # see what changed
git diff                       # review changes to files Git already tracks
git add -- FILE1 FILE2 ...     # stage exactly the files /wrap listed (not "git add .")
git diff --cached --stat       # confirm what will be committed
git commit -m "Short summary of the session"
git push
```

Success looks like: `git status` says "Your branch is up to date with 'origin/main'", and the commit appears at https://github.com/nuhshaheer/slam-robot/commits/main.

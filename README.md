# Slam Robot

A small mobile robot that maps a room with a 2D lidar (SLAM) and then navigates it on its own, using ROS 2. It's a portfolio and learning project. The headline result will be a measured comparison of how well the robot knows its position: wheel odometry alone vs. sensor fusion (EKF) vs. lidar SLAM, against tape marks on the floor.

## Current status
**Planning and design stage.** No robot has been built and no robot software exists yet. The drive configuration (two-wheel differential, mecanum, or other) is still undecided. Full details: [PROJECT_STATUS.md](PROJECT_STATUS.md).

## Requirements (known so far)
- **Hardware owned:** 4× 12 V 200 RPM DC gearmotors, 4× mecanum wheels, 4× L298N motor drivers, 2× IRF520 MOSFET driver modules, an Arduino, a breadboard, a Creality Ender 3 printer. Nothing is measured or tested yet.
- **Lidars owned:** an RPLIDAR S3 (2D) and a Livox Mid-360 (3D), both bench-tested on the Windows laptop on 2026-12-17. Which one the robot uses isn't decided yet (D-024). Photos and screenshots: [docs/images/](docs/images/README.md).
- **Hardware planned, not bought:** encoders, an IMU, a Raspberry Pi Pico, battery and power parts. A 2D lidar was also planned, but probably isn't needed now. See [docs/ROADMAP.md](docs/ROADMAP.md).
- **Software planned:** Ubuntu + ROS 2 (slam_toolbox, Nav2, robot_localization), Gazebo for simulation, Onshape for CAD.
- **For the agent workflow in this repo:** Git, GitHub CLI (`gh`), bash (Git Bash on Windows), Python 3, Claude Code.

## Development environment setup
- **Robot development:** follow [steps/01-laptop-setup.md](steps/01-laptop-setup.md) (Ubuntu 24.04 + ROS 2 Jazzy). Its commands were taken from the official docs but **have not been run on this project's laptop yet**.
- **Agent workflow (Windows or Linux):**
  ```bash
  git clone https://github.com/nuhshaheer/slam-robot.git        # clone not tested yet; the first commit is on GitHub
  cd slam-robot
  bash .claude/scripts/tests/test_agent_scripts.sh               # verified 2026-10-29 on the Windows laptop
  ```
  The repository is private for now, so cloning needs access (`gh auth login`).

There is no robot code to run yet. The only runnable tests are the agent-workflow tests above.

## Documentation map
| File | What it holds |
|---|---|
| [PROJECT_STATUS.md](PROJECT_STATUS.md) | What exists and works right now (source of truth) |
| [TODO.md](TODO.md) | What to do next, by priority |
| [PROJECT_BACKGROUND.md](PROJECT_BACKGROUND.md) | Purpose, requirements, constraints, options, environment |
| [DECISIONS.md](DECISIONS.md) | Every significant decision and its status |
| [docs/ROADMAP.md](docs/ROADMAP.md) | The proposed build plan and buying plan |
| [RESEARCH.md](RESEARCH.md) | Similar projects, lessons, design references, sources |
| [steps/](steps/) | Step-by-step guides (robot design, laptop setup) |
| [docs/sessions/SESSION_LOG.md](docs/sessions/SESSION_LOG.md) | Index of work sessions, linking a detailed log for each |
| [docs/images/](docs/images/README.md) | Hardware photos and bench-test screenshots (checked for location data and personal details before adding) |
| [tools/](tools/) | Bench-test helpers. `rplidar_info.ps1`: read-only RPLIDAR info and health check on Windows (how to run it is in its header) |
| [CLAUDE.md](CLAUDE.md) | Rules for AI agents working on this repo |

## Working with Claude Code: `/catchup` and `/wrap`
This repo is set up so that one AI session can end and a brand-new one can pick up exactly where it left off, using only the files in the repo.

- **Start of a session: type `/catchup`.**
  - It checks the repo and safely pulls new commits from GitHub (fast-forward only; it stops and explains if anything could overwrite your work).
  - It reads the docs in order, checks them against the actual files, and reports what exists, what's next, and any problems.
- **End of a session: type `/wrap`.**
  - It audits the whole repo, updates the status, TODO, decisions and background files, and writes this session's log (or updates it if you run `/wrap` again).
  - It runs the checks and tells you exactly which Git commands to run.
- **Claude never pushes to GitHub.** That's enforced by permission rules and a hook in `.claude/`. You run every push yourself.

## Committing and pushing after `/wrap`
`/wrap` ends with a ready-to-copy list of commands for the current state of the repo. Run them yourself in a terminal **in the project folder**. In VS Code, use *Terminal → New Terminal*; it opens in the project folder. Typical shape:

```bash
git status                     # see what changed
git diff                       # review changes to files Git already tracks
git add -- FILE1 FILE2 ...     # stage exactly the files /wrap listed (not "git add .")
git diff --cached --stat       # confirm what will be committed
git commit -m "Short summary of the session"
git push                       # the very first push is: git push -u origin main
```

Success looks like: `git status` says "Your branch is up to date with 'origin/main'", and the commit appears at https://github.com/nuhshaheer/slam-robot/commits/main.

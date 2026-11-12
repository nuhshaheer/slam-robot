# Project status: Slam Robot

**Last updated:** 2026-11-11 (session `2026-11-11-irf520-modules`)
**Last commit:** `c02ca13` "Sync docs with GitHub rename and first push; add Drake research (D-023)" (2026-11-07), pushed by the user. `origin/main` points to it. The one before it is `9d58fb5` (2026-10-29).

This file describes the project **as it actually exists**. For the intended design, see `docs/ROADMAP.md` and `steps/`. Status words follow `CLAUDE.md`.

## 1. Overview and current goals
A small mobile robot that maps the user's room with a 2D lidar (SLAM) and navigates it on its own using ROS 2. Portfolio and learning project. Planned headline result: measured localization error of wheel odometry vs. EKF sensor fusion vs. lidar SLAM, against tape marks on the floor.

Current goals, in order:
1. Measure the parts on hand and the room, then decide the drive configuration.
2. Design the robot (`steps/00-robot-design.md`).
3. Set up the development computer (Linux + ROS 2) and simulate before buying parts.

## 2. Current development stage
**Planning and design.** No robot has been built. No robot software exists. No parts have been bought for this project. The repository holds planning docs, research notes, step guides, and the agent handoff tooling (`/catchup`, `/wrap`).

## 3. Architecture
None built. Proposed architecture (**Tentative**, see `docs/ROADMAP.md`): a laptop running ROS 2 connects over USB serial to a microcontroller that runs per-wheel speed PID loops and reads encoders and an IMU. A USB 2D lidar feeds slam_toolbox (mapping) and Nav2 (navigation). robot_localization (EKF) fuses wheel odometry and IMU. Later, an onboard computer could replace the laptop. Drive configuration: **undecided**.

## 4. Hardware
**Owned** (user-reported; nothing measured or tested yet):

| Item | Qty | Known details | Status |
|---|---|---|---|
| 12 V DC gearmotor | 4 | 200 RPM, 1:24 gearbox, 0.5 A rated, 6 mm D-shaft (user-reported). Body size, mounting, encoder rear shaft: unknown | Not measured |
| Mecanum wheel | 4 | Diameter, width, hub/bore, roller type: unknown | Not measured; use not decided |
| L298N motor driver board | 4 | Dual H-bridge; each board drives 2 motors | Not tested |
| IRF520 MOSFET driver module | 2 | Model user-reported (added 2026-11-08); board make and ratings unknown. From the IRF520 datasheet (general knowledge, not tested here): a single N-channel MOSFET switch, so it turns a load on/off or PWM-dims it in **one direction only** and can't reverse a motor; it isn't a logic-level MOSFET (rated at a 10 V gate), so 3.3–5 V logic may not switch it fully on | Not tested; use not decided |
| Arduino | 1 | Model unknown | Not tested |
| Breadboard | 1 | | |
| Creality Ender 3 3D printer | 1 | Variant and bed size unknown (standard Ender 3 is 220 × 220 mm). Filament on hand unknown | User-reported |
| Development laptop | 1 | Lenovo 83LY, Intel i9-14900HX, 32 GB RAM, NVIDIA RTX 5070 Laptop GPU, 1 TB SSD (296 GB free), Windows 11 Home, UEFI + GPT. Fast Startup on. Encryption query returned "not encrypted" (not confirmed in Settings) | **Verified** 2026-10-27 (PowerShell system query) |

**Not owned** (candidates only, nothing bought): 2D lidar (RPLIDAR C1 is the leading candidate), wheel encoders, IMU (MPU-6050 candidate), microcontroller (Raspberry Pi Pico 2 / 2 W candidate), 3S LiPo battery + balance charger + 5 V buck converter + switch/fuse, optional Raspberry Pi 5. See `docs/ROADMAP.md` for the staged buying plan.

**Pin assignments, wiring, dimensions, CAD:** none yet.

## 5. Software, dependencies and configuration
- **Robot software:** none.
- **Agent tooling** (in this repo):
  - `.claude/skills/catchup/`: the `/catchup` command
  - `.claude/skills/wrap/`: the `/wrap` command and its session-log template
  - `.claude/scripts/git_sync.sh`, `check_docs.sh`, `repo_audit.sh`: helper scripts
  - `.claude/scripts/tests/test_agent_scripts.sh`: tests for the scripts and hook
  - `.claude/hooks/guard_no_push.sh` + `guard_no_push.py`: blocks agent pushes
  - `.claude/settings.json`: permission deny/ask rules and the hook registration
- **Development tools on the laptop** (checked 2026-10-29): Git 2.54.0.windows.1, GitHub CLI 2.97.0 (logged in as `nuhshaheer`; `gh api user` confirms it on 2026-11-05, while `gh auth status` still shows the old cached name `nuhshaheer-2007`), Python 3.13.9 (`python`) and 3.14.3 (`python3`), Claude Code 2.1.201, Git Bash 5.3. Not installed: Linux, ROS 2, Gazebo, jq, Drake.
- **Git:** local repo on `main`, tracking `origin/main`. Remote `origin` = `https://github.com/nuhshaheer/slam-robot` (private). The account was renamed from `nuhshaheer-2007` before 2026-11-05; the old URL redirects. `.gitattributes` keeps `*.sh` and `*.py` LF.

## 6. Implemented features
- Project documentation and handoff system (this file set, session logs, `/catchup`, `/wrap`).
- No robot features.

## 7. Verified
- GitHub repository exists, private, with the requested description: `gh repo view`, 2026-10-29 (as `nuhshaheer-2007/slam-robot`) and 2026-11-05 (as `nuhshaheer/slam-robot`).
- Local repository connected to it: `git ls-remote origin` and `git fetch origin` succeed (authenticated read of a private repo), 2026-10-29.
- First commit pushed: on 2026-11-05, `git_sync.sh` fetched from GitHub and reported `up-to-date` (0 ahead, 0 behind), and `origin/main` is `9d58fb5`.
- Second commit `c02ca13` pushed: on 2026-11-08, `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind) with local HEAD `c02ca13`. `repo_audit.sh` reported the same on 2026-11-11.
- `/catchup` started by the user as a slash command, 2026-11-05: synced, read the docs, ran `check_docs.sh` (0 failures), and found the stale push status and the old username.
- `/wrap` started by the user as a slash command, 2026-11-07: ran `repo_audit.sh` (no secrets, 8 candidate files), updated the docs, wrote `docs/sessions/2026-11-07-drake-research-and-rename.md` and its index row, and passed `check_docs.sh`.
- Helper scripts and push-guard hook: test suite `bash .claude/scripts/tests/test_agent_scripts.sh` → 79 passed, 0 failed, 2026-10-29. It covers sync safety cases (behind, ahead, diverged, overlapping local edits, untracked collisions, paths with spaces, offline, empty remote), the doc checks, the secret and CRLF audit, and push-detection cases.
- Push-guard hook active in a live Claude Code session, 2026-10-29. A disguised push (`git -C <missing dir> push`) was blocked before it ran.
- `/catchup` works in a **fresh** Claude Code session, 2026-10-29: `claude -p "/catchup"` with edits disabled. It found and ran the command, read the docs in order, gave a correct handoff summary, flagged a real discrepancy (today's session log was missing at that moment; since fixed), and changed nothing. Two runs. In headless mode, the helper scripts were not pre-approved by the skill's `allowed-tools` (they waited for approval). The same permission pattern works as an explicit allow rule (verified), so the fix is user-side (section 9).
- `/wrap` procedure, 2026-10-29: run in-session by the agent following the skill. It audited the repo, updated the docs, created this session's log and index row, and passed `check_docs.sh` with 0 failures. The re-run lookup finds exactly one log for this session.
- Laptop hardware specs (section 4).

## 8. Implemented, unverified
- The `permissions.deny` and `ask` rules on their own: not tested separately, since the hook blocks the same commands first.
- A real fast-forward pull from GitHub: fetching from the real remote works (2026-11-05), but no incoming commits have needed pulling yet. The fast-forward logic is verified only against local stand-in repositories.

## 9. Bugs, limitations and blockers
- **Blocked:** drive configuration decision. Needs the floor type, wheel and motor measurements, and the user's choice.
- **Blocked:** encoder purchase. Needs the motor rear-shaft check.
- **Pending (user):** the folder rename from `1 - Mecanum SLAM Robot` to `slam robot` (D-017). Not done as of 2026-11-11: the repository root is still `1 - Mecanum SLAM Robot` (`repo_audit.sh`).
- **Limitation:** the project folder is inside OneDrive. OneDrive sync can occasionally lock Git files.
- **Limitation:** the push-guard hook can block harmless shell commands that contain `git push` as code (for example a heredoc). Use the Write tool for file content.
- **Limitation:** a new top-level `.claude/skills/` folder isn't picked up by a Claude Code session that was already running. Start a new session, or run `/reload-skills`. (The settings and hook did load live in this session.)
- **Limitation:** agents can't give themselves permissions. The auto-mode classifier blocked an attempt to add `permissions.allow` rules for the helper scripts, so they may ask for approval the first time they run. The user can approve with "don't ask again", or add the allow rules listed in the 2026-10-29 session log.

## 10. Unresolved decisions
See `DECISIONS.md`:
- **D-002** drive configuration
- **D-005** encoder approach
- **D-009** lidar model
- **D-010** microcontroller
- **D-012** ROS 2 bridge style
- **D-013** development OS
- **D-016** chassis design approach
- **D-020** repository visibility
- **D-023** whether and how to use Drake (pydrake) for learning

## 11. Test results and measurements
- No robot tests or hardware measurements yet.
- Agent tooling test results: section 7.

## 12. Highest-priority next steps
1. **User:** rename the project folder (with VS Code closed; steps in the 2026-10-29 session log).
2. **User:** fill in the measurement tables in `steps/00-robot-design.md` (motors, wheels, room, printer), including the floor type and the motor rear-shaft check.
3. Decide the drive configuration with the user (D-002), then the encoder approach (D-005).
4. Decide the development OS approach (D-013) and follow `steps/01-laptop-setup.md`.
5. **User:** describe the separate RL project (task, simulator, progress, OS) and choose whether and how to use Drake (D-023). Not blocking the robot.

## 13. Last update
2026-11-11, session `2026-11-11-irf520-modules` (Claude session `3780b87f-e8de-4d6d-b2ab-bd200cf368d1`, started 2026-11-08). Not committed yet. Previous: 2026-11-07, session `2026-11-07-drake-research-and-rename` (committed as `c02ca13`).

# Project status: Slam Robot

**Last updated:** 2026-12-16 (session `2026-12-16-lidar-bench-setup`)
**Last commit:** `a891a04` "Add IRF520 modules to owned hardware; sync docs with commit c02ca13" (2026-11-11), pushed by the user. `origin/main` points to it (`git_sync.sh`, 2026-12-16). Earlier: `c02ca13` (2026-11-07), `9d58fb5` (2026-10-29).

This file describes the project **as it actually exists**. For the intended design, see `docs/ROADMAP.md` and `steps/`. Status words follow `CLAUDE.md`.

## 1. Overview and current goals
A small mobile robot that maps the user's room with a 2D lidar (SLAM) and navigates it on its own using ROS 2. Portfolio and learning project. Planned headline result: measured localization error of wheel odometry vs. EKF sensor fusion vs. lidar SLAM, against tape marks on the floor.

Current goals, in order:
1. **In progress:** bench-test the two lidars that became available on 2026-12-16 (RPLIDAR S3, Livox Mid-360) on the Windows laptop. Then decide which one the robot uses (D-024).
2. Measure the parts on hand and the room, then decide the drive configuration (D-002).
3. Design the robot (`steps/00-robot-design.md`).
4. Set up the development computer (Linux + ROS 2) and simulate before buying parts.

## 2. Current development stage
**Planning and design.**
- No robot has been built. No robot software exists.
- No parts have been bought for this project.
- Two lidars became available to the user on 2026-12-16 (ownership unknown). Bench testing on the Windows laptop has started: the S3's USB link works, but no scan has been received yet.
- The repository holds planning docs, research notes, step guides, and the agent handoff tooling (`/catchup`, `/wrap`).

## 3. Architecture
None built. Proposed architecture (**Tentative**, see `docs/ROADMAP.md`):
- A laptop running ROS 2 connects over USB serial to a microcontroller. The microcontroller runs per-wheel speed PID loops and reads the encoders and an IMU.
- A 2D lidar feeds slam_toolbox (mapping) and Nav2 (navigation). Which lidar is open: D-024.
- robot_localization (EKF) fuses wheel odometry and the IMU.
- Later, an onboard computer could replace the laptop.
- Drive configuration: **undecided**.

## 4. Hardware
**Owned** (user-reported; nothing measured or tested yet):

| Item | Qty | Known details | Status |
|---|---|---|---|
| 12 V DC gearmotor | 4 | 200 RPM, 1:24 gearbox, 0.5 A rated, 6 mm D-shaft (user-reported). Body size, mounting, encoder rear shaft: unknown | Not measured |
| Mecanum wheel | 4 | Diameter, width, hub/bore, roller type: unknown | Not measured; use not decided |
| L298N motor driver board | 4 | Dual H-bridge; each board drives 2 motors | Not tested |
| IRF520 MOSFET driver module | 2 | Model user-reported (added 2026-11-08); board make and ratings unknown. From the IRF520 datasheet (general knowledge, not tested here): a single N-channel MOSFET switch, so it turns a load on/off or PWM-dims it in **one direction only** and can't reverse a motor. It isn't a logic-level MOSFET (rated at a 10 V gate), so 3.3–5 V logic may not switch it fully on | Not tested; use not decided |
| Arduino | 1 | Model unknown | Not tested |
| Breadboard | 1 | | |
| Creality Ender 3 3D printer | 1 | Variant and bed size unknown (standard Ender 3 is 220 × 220 mm). Filament on hand unknown | User-reported |
| Development laptop | 1 | Lenovo 83LY, Intel i9-14900HX, 32 GB RAM, NVIDIA RTX 5070 Laptop GPU, 1 TB SSD (296 GB free), Windows 11 Home, UEFI + GPT. Fast Startup on. Encryption query returned "not encrypted" (not confirmed in Settings). Wired Ethernet: Realtek PCIe GbE | **Verified:** specs 2026-10-27 (PowerShell system query); Ethernet port 2026-12-16 (`Get-NetAdapter -Physical`) |

**Available to the user** (reported 2026-12-16 as "got access"; **owned or borrowed: unknown**). Specs and sources: `RESEARCH.md`, "Lidars available".

| Item | Qty | Known details | Status |
|---|---|---|---|
| RPLIDAR S3 development kit (2D lidar) | 1 | Model confirmed by the user. Kit (official kit manual): S3, USB adapter (CP2102 USB-UART, 1M baud), Micro-USB cable, USB-DC power cord for extra adapter power. 5 V single supply (4.9–5.2 V). Range 40 m, 32 k samples/s, 10 Hz typical (listings). Startup current 1.2 A per one reseller (not official). Model ID, firmware, serial: unknown | **Verified (USB adapter + driver only):** shows as COM4, status OK (`Get-PnpDevice`, 2026-12-16). **Scan tested unsuccessfully:** RoboStudio froze on connect (section 9). Lidar head not yet shown working |
| Livox Mid-360 (3D lidar) | 1 | Model user-reported. With a splitter cable: two bare power wires (red, black) + RJ45 Ethernet (user-reported). Official specs: 360° × 59° field of view (−7° to +52°), 40 m at 10% reflectivity / 70 m at 80%, 0.1 m minimum range, 265 g, 65 × 65 × 60 mm, 9–27 V DC (12 V recommended), 6.5 W working and 18 W for ~8 s at startup, 100BASE-TX Ethernet (UDP), built-in IMU (ICM40609, 200 Hz), IP67. Splitter: red = +, black = −. Firmware version unknown | **Not tested.** **Blocked:** needs a 12 V DC supply rated 2 A or more and a barrel-to-screw-terminal adapter |

**Not owned** (candidates only, nothing bought):
- 2D lidar: the RPLIDAR C1 was the leading candidate (D-009). It may be unnecessary now (D-024).
- Wheel encoders.
- IMU: the MPU-6050 is the candidate. The Mid-360 has a built-in IMU, if it ends up on the robot.
- Microcontroller: Raspberry Pi Pico 2 / 2 W candidate.
- 3S LiPo battery, balance charger, 5 V buck converter, switch and fuse.
- Optional Raspberry Pi 5.
- **Needed now, only for the Mid-360 bench test:** a 12 V DC adapter (2 A or more) and a 5.5 × 2.1 mm barrel-to-screw-terminal adapter.

See `docs/ROADMAP.md` for the staged buying plan.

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
- **Development tools on the laptop** (checked 2026-10-29):
  - Git 2.54.0.windows.1
  - GitHub CLI 2.97.0, logged in as `nuhshaheer`. `gh api user` confirmed it on 2026-11-05, while `gh auth status` still shows the old cached name `nuhshaheer-2007`.
  - Python 3.13.9 (`python`) and 3.14.3 (`python3`)
  - Claude Code 2.1.201
  - Git Bash 5.3
  - Also available (2026-12-16): `pdftotext` in Git Bash (`/mingw64/bin`) and `pypdf` 6.19.0, for reading vendor PDFs.
  - Not installed: Linux, ROS 2, Gazebo, jq, Drake.
- **Lidar tools on the laptop (Windows, 2026-12-16):**
  - **Slamtec RoboStudio:** installed by the user from installer `install_robostudio_20241123`. The RoboStudio page lists 2.1.1; the installed version wasn't checked. The user is logged in with a Slamtec account.
  - **CP210x USB-UART driver:** installed automatically by Windows (service `slabser`).
  - **Livox Viewer 2.3.0 for Windows:** downloaded (zip), not unzipped or run yet as far as known.
  - **Laptop Ethernet:** not yet set to the static IP `192.168.1.50` that the Mid-360 needs.
- **Vendor downloads:** 7 files in the project root (Livox Viewer zip, three Livox PDFs, the RoboStudio app note PDF, the RoboStudio installer zip and its unpacked `.exe`). They are kept locally and ignored by Git (`.gitignore`, 2026-12-16), because the Livox zip exceeds GitHub's 100 MB file limit and the manuals belong to the vendors.
- **Git:**
  - Local repo on `main`, tracking `origin/main`.
  - Remote `origin` = `https://github.com/nuhshaheer/slam-robot` (private). The account was renamed from `nuhshaheer-2007` before 2026-11-05; the old URL redirects.
  - `.gitattributes` keeps `*.sh` and `*.py` LF.

## 6. Implemented features
- Project documentation and handoff system (this file set, session logs, `/catchup`, `/wrap`).
- No robot features.

## 7. Verified
- **GitHub repository** exists, is private, and has the requested description: `gh repo view`, 2026-10-29 (as `nuhshaheer-2007/slam-robot`) and 2026-11-05 (as `nuhshaheer/slam-robot`).
- **Local repository connected to it:** `git ls-remote origin` and `git fetch origin` succeed (an authenticated read of a private repo), 2026-10-29.
- **First commit pushed:** on 2026-11-05, `git_sync.sh` fetched from GitHub and reported `up-to-date` (0 ahead, 0 behind), with `origin/main` at `9d58fb5`.
- **Second commit `c02ca13` pushed:** on 2026-11-08, `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind) with local HEAD `c02ca13`. `repo_audit.sh` reported the same on 2026-11-11.
- **Third commit `a891a04` pushed:** on 2026-12-16, `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind), and `git rev-parse origin/main HEAD` gave `a891a04` for both.
- **`/catchup` as a slash command:** run by the user on 2026-11-05, 2026-11-08 and 2026-12-16. Each run synced, read the docs and ran `check_docs.sh` with 0 failures. On 2026-12-16 it found the stale last-commit entry that this update fixes.
- **`/wrap` as a slash command:** run by the user on 2026-11-07 and 2026-11-11. It ran `repo_audit.sh`, updated the docs, wrote that session's log and index row, and passed `check_docs.sh`.
- **Helper scripts and push-guard hook:** the test suite `bash .claude/scripts/tests/test_agent_scripts.sh` gave 79 passed, 0 failed on 2026-10-29. It covers:
  - sync safety cases: behind, ahead, diverged, overlapping local edits, untracked collisions, paths with spaces, offline, empty remote
  - the doc checks
  - the secret and CRLF audit
  - push-detection cases
- **Push-guard hook active in a live Claude Code session,** 2026-10-29. A disguised push (`git -C <missing dir> push`) was blocked before it ran.
- **`/catchup` works in a fresh Claude Code session,** 2026-10-29. It was run as `claude -p "/catchup"` with edits disabled, twice. It found and ran the command, read the docs in order, gave a correct handoff summary, flagged a real discrepancy (that day's session log was missing at the time; since fixed), and changed nothing.
  - In headless mode, the skill's `allowed-tools` didn't pre-approve the helper scripts, so they waited for approval. The same permission pattern works as an explicit allow rule (verified), so the fix is on the user's side (section 9).
- **`/wrap` procedure,** 2026-10-29: run in-session by the agent following the skill. It audited the repo, updated the docs, created that session's log and index row, and passed `check_docs.sh` with 0 failures. The re-run lookup finds exactly one log for the session.
- **Laptop hardware specs and wired Ethernet port** (section 4).
- **RPLIDAR S3 USB adapter and driver,** 2026-12-16. After the user plugged in the kit, `Get-PnpDevice` showed "CP210x USB to UART Bridge Controller (COM4)", status OK. The System event log shows the `slabser` driver service added with status 0. This verifies the adapter and driver only, not the lidar itself.

## 8. Implemented, unverified
- The `permissions.deny` and `ask` rules on their own: not tested separately, since the hook blocks the same commands first.
- A real fast-forward pull from GitHub: fetching from the real remote works (2026-11-05), but no incoming commits have needed pulling yet. The fast-forward logic is verified only against local stand-in repositories.

## 9. Bugs, limitations and blockers
- **Bug (open):** RoboStudio freezes ("Not Responding") when connecting to the RPLIDAR S3 on COM4. It happened twice on 2026-12-16.
  - The Lidars panel didn't list the S3 automatically. The manual-connect USB tab offers a COM port but no baud rate.
  - COM4 stayed present throughout, with no USB disconnect.
  - Suspected causes (unconfirmed): not enough power (the kit's extra USB-DC power cord may not have been connected), the lidar–adapter cable, or RoboStudio itself.
  - Next step: the read-only GET_INFO/GET_HEALTH check described in the 2026-12-16 session log.
- **Blocked:** Mid-360 bench test. Needs a 12 V DC adapter (2 A or more) and a barrel-to-screw-terminal adapter. The user didn't have one on 2026-12-16.
- **Open (user):** whether the Mid-360 and the S3 are owned or borrowed. This blocks D-024 and any firmware update.
- **Blocked:** drive configuration decision. Needs the floor type, the wheel and motor measurements, and the user's choice.
- **Blocked:** encoder purchase. Needs the motor rear-shaft check.
- **Pending (user):** the folder rename from `1 - Mecanum SLAM Robot` to `slam robot` (D-017). Not done as of 2026-12-16: `../slam robot` doesn't exist.
- **Limitation:** the project folder is inside OneDrive. OneDrive sync can occasionally lock Git files.
- **Limitation:** the push-guard hook can block harmless shell commands that contain `git push` as code (for example a heredoc). Use the Write tool for file content.
- **Limitation:** a new top-level `.claude/skills/` folder isn't picked up by a Claude Code session that was already running. Start a new session, or run `/reload-skills`.
- **Limitation:** agents can't give themselves permissions. The auto-mode classifier blocked an attempt to add `permissions.allow` rules for the helper scripts, so they may ask for approval the first time they run. The user can approve with "don't ask again", or add the allow rules listed in the 2026-10-29 session log.

## 10. Unresolved decisions
See `DECISIONS.md`:
- **D-002** drive configuration
- **D-005** encoder approach
- **D-009** lidar model (may be replaced by D-024)
- **D-010** microcontroller
- **D-012** ROS 2 bridge style
- **D-013** development OS
- **D-016** chassis design approach
- **D-020** repository visibility
- **D-023** whether and how to use Drake (pydrake) for learning
- **D-024** which lidar to use, now that an RPLIDAR S3 and a Livox Mid-360 are available

## 11. Test results and measurements
- **RPLIDAR S3 bench test** (2026-12-16, Windows):
  - USB adapter and driver: verified (COM4).
  - Scan in RoboStudio: tested unsuccessfully (it froze).
  - Lidar info and health: not read yet.
- **Livox Mid-360:** not tested (no 12 V supply).
- No other hardware tests or measurements. Motors, wheels, room and printer haven't been measured.
- Agent tooling test results: section 7.

## 12. Highest-priority next steps
1. **User + agent: finish the RPLIDAR S3 bench test.**
   - The user closes RoboStudio, connects the kit's extra USB-DC power cord, and reports whether the lidar spins.
   - The agent runs the read-only GET_INFO/GET_HEALTH check on COM4.
   - Retry RoboStudio. Record the model, firmware, serial and health.
2. **User:** get a 12 V DC adapter (2 A or more) and a barrel-to-screw-terminal adapter. Then do the Mid-360 bench test with Livox Viewer 2. The steps are in the 2026-12-16 session log.
3. **User:** say whether the lidars are owned or borrowed. Then decide D-024.
4. **User:** fill in the measurement tables in `steps/00-robot-design.md` (motors, wheels, room, printer), including the floor type and the motor rear-shaft check. This unblocks D-002 and D-005.
5. **User:** rename the project folder (with VS Code closed; steps in the 2026-10-29 session log).
6. Decide the development OS approach (D-013) and follow `steps/01-laptop-setup.md`. Describe the separate RL project for D-023 (not blocking).

## 13. Last update
2026-12-16, session `2026-12-16-lidar-bench-setup` (Claude session `160ee0b4-ea01-458e-89cd-32612bba14dc`). Not committed yet. Previous: 2026-11-11, session `2026-11-11-irf520-modules` (committed as `a891a04`).

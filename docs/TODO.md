# TODO: Slam Robot

Actionable tasks by priority. Keep this consistent with `PROJECT_STATUS.md`. Mark a task done only with evidence (say what). A task that was only attempted is not done.
**Owner:** User (needs the user's hands, eyes or decision), Agent, or both.

## P0: Now
- [ ] **(User + Agent) Decide which lidar the robot uses (D-024)**, and whether to drop the RPLIDAR C1 purchase (D-009). No longer blocked: both lidars are the user's to keep, and both passed a bench test on 2026-12-17. The options and the assistant's recommendation (the S3 as the main 2D lidar, the Mid-360 kept for later) are in `DECISIONS.md`.
  - *Verify:* D-024 updated with the user's choice and reason.
- [ ] **(User) Clean the Mid-360's optical window.** Viewer 2 raised warning `0x1040002` "The window is dirty" on 2026-12-17. Steps from the Mid-360 User Manual (Maintenance):
  1. Unplug the 12 V adapter.
  2. Blow the window off with compressed or canned air first. **Don't wipe a dusty window directly.**
  3. If stains remain, wipe gently with a clean, dry lens tissue or lens cloth.
  4. If still dirty, use a lens tissue with a small amount of isopropyl alcohol.

  While at it, look for scratches on the window and damage to the M12 connector and cable (the unit was used in an office without much care, user-reported).
  - *Verify:* at the next power-on, Viewer 2 shows the Mid-360 without the `0x1040002` warning. If it persists after a proper clean, record that (possible scratches).
- [ ] **(User, optional) Read the Mid-360 firmware version.** Viewer 2's main view doesn't show it; try the ⚙ settings panel (look only, change nothing). Don't upgrade the firmware until the release notes are checked (latest listed: v13.18.0244, 2025-04-11).
  - *Verify:* the version is recorded in `PROJECT_STATUS.md` section 4.
- [ ] **(Agent, next time the S3 is plugged in) Run the saved `tools/rplidar_info.ps1` end to end.** Close RoboStudio first. Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools\rplidar_info.ps1`.
  - *Verify:* it prints `DRIVER: ... version 11.6.0.420` with no warning, the same model/firmware/serial as on 2026-12-17, and `RESULT: ok`.
- [ ] **(User) Rename the project folder to `slam robot`.** Do it after closing VS Code (steps in the 2026-10-29 session log, "Remaining work"). Still pending on 2026-12-17.
  - *Verify:* VS Code opens the renamed folder, and `/catchup` reports branch `main` with remote `origin` reachable.
- [ ] **(User, optional) Pre-approve the read-only helper scripts** so `/catchup` and `/wrap` don't ask each time. Either choose "Yes, and don't ask again" when prompted, or add the allow rules listed in the 2026-10-29 session log to `.claude/settings.json`. Agents are not allowed to add these themselves.
  - *Verify:* `/catchup` runs `git_sync.sh` without a prompt.

## P1: Next (Step 0, design; see `docs/guides/00-robot-design.md`)
- [ ] **(User) Measure one motor:** body diameter, total length, screw holes on the gearbox face, weight. Check for a **rear shaft stub**.
  - *Verify:* motor table in `docs/guides/00-robot-design.md` section 1 filled in.
- [ ] **(User) Measure one wheel:** diameter, width, how it attaches to the 6 mm shaft, weight.
  - *Verify:* wheel table filled in.
- [ ] **(User) Room survey:** floor type (carpet or hard), narrowest gap, tallest bump, low hazards, mirrors and glass.
  - *Verify:* room table filled in.
- [ ] **(User) Printer:** Ender 3 variant and bed size; filament on hand.
  - *Verify:* printer table filled in.
- [ ] **(User + Agent) Decide the drive configuration (D-002).** The user is currently leaning away from mecanum.
  - *Blocked by:* floor type and measurements.
  - *Verify:* D-002 marked accepted by the user, with the reason.
- [ ] **(User + Agent) Decide the encoder approach (D-005).**
  - *Blocked by:* rear-shaft check.
  - *Verify:* D-005 updated. Encoders ordered only after the decision.
- [ ] **(User) Choose whether and how to use Drake (D-023).** Options and the recommendation are in `DECISIONS.md`. Nothing to buy. First tell the agent about the separate RL project (task, simulator, progress, Windows or Linux), because Drake may fit better there. A sibling folder named `3 - RL in Isaac Lab` suggests NVIDIA Isaac Lab (seen 2026-12-16; not confirmed by the user).
  - *Verify:* D-023 updated with the user's choice.
- [ ] **(Agent) Turn measurements into a concrete layout:** footprint, height, mass estimate, motor torque check, and the chosen lidar's mounting height.
  - *Blocked by:* measurements, drive decision and lidar decision.
  - *Verify:* numbers recorded in `docs/guides/00-robot-design.md` and `PROJECT_STATUS.md`.
- [ ] **(User + Agent) CAD model in Onshape and URDF export** (D-016).
  - *Blocked by:* drive decision.
  - *Verify:* Onshape link in the repo; URDF file committed.

## P2: Later (see `docs/ROADMAP.md`)
- [ ] **(User) Decide the OS approach (D-013)** and complete `docs/guides/01-laptop-setup.md`.
  - *Verify:* the guide's done checklist, including the TurtleBot3 simulation driving to a goal.
- [ ] **(User + Agent) First lidar test under ROS 2 on Linux:** `sllidar_ros2` for the S3, or Livox-SDK2 + `livox_ros_driver2` for the Mid-360, depending on D-024. Note the `192.168.1.x` address overlap with the home Wi-Fi (`PROJECT_STATUS.md` section 9).
  - *Blocked by:* the Linux + ROS 2 setup.
  - *Verify:* the scan or point cloud shows in RViz.
- [ ] **(User + Agent) Simulation:** own URDF in Gazebo with slam_toolbox and Nav2 (roadmap Step 2).
- [ ] Roadmap Steps 3–13 are broken into tasks here only when they come up.

## Maintenance
- [ ] **(User) Choose repository visibility (D-020).** Make it public when it's ready to show. Before that, blur the laptop's service QR sticker in `docs/images/rplidar-s3/s3-adapter-pin-labels.jpeg` and `s3-adapter-5pin-connector.jpeg` (see `docs/images/README.md`).
- [ ] **(Agent) After changing `.claude/scripts/` or `.claude/hooks/`, run the tests.**
  - *Verify:* `bash .claude/scripts/tests/test_agent_scripts.sh` ends with `0 failed`.
- [ ] **(Agent) Before adding any image to `docs/images/`,** check it for location metadata and on-screen personal details (procedure in `docs/images/README.md`).

## Done
- [x] **2026-10-26 to 27: Planning, research and step guides.**
  - *Evidence:* `RESEARCH.md`, `docs/guides/`, session log `2026-10-26-planning-and-research.md`.
- [x] **2026-10-29: GitHub repository created and connected.**
  - *Evidence:* `gh repo view` shows `nuhshaheer-2007/slam-robot` (private); `git ls-remote origin` and `git fetch origin` succeed.
- [x] **2026-10-29: Agent helper scripts and push guard written and tested.**
  - *Evidence:* `test_agent_scripts.sh` reports 79 passed, 0 failed. The hook blocked a disguised push in a live session.
- [x] **2026-10-29: Documentation set and `/catchup` / `/wrap` skills created.**
  - *Evidence:* `check_docs.sh` reports 0 failures. `/catchup` ran correctly in a fresh headless session. The `/wrap` procedure produced the 2026-10-29 log (session log "Tests and results").
- [x] **(User) First commit pushed** (commit dated 2026-10-29; push date not recorded).
  - *Evidence:* on 2026-11-05 `git_sync.sh` reported `up-to-date` against GitHub, and `origin/main` is `9d58fb5`.
- [x] **2026-11-05: `/catchup` run by the user as a slash command.**
  - *Evidence:* the handoff summary in session `2026-11-07-drake-research-and-rename`; `check_docs.sh` 0 failures.
- [x] **2026-11-07: `/wrap` run by the user as a slash command.**
  - *Evidence:* it produced `docs/sessions/2026-11-07-drake-research-and-rename.md` and passed `check_docs.sh`.
- [x] **(User) Second commit `c02ca13` pushed** (commit dated 2026-11-07).
  - *Evidence:* on 2026-11-08 `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind) with local HEAD `c02ca13`; `repo_audit.sh` reported the same on 2026-11-11.
- [x] **(User) Third commit `a891a04` pushed** (commit dated 2026-11-11).
  - *Evidence:* on 2026-12-16 `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind), and `origin/main` = HEAD = `a891a04`.
- [x] **(User) Fourth commit `e39fbfa` pushed** (commit dated 2026-12-16).
  - *Evidence:* on 2026-12-17 `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind), and `git rev-parse origin/main HEAD` gave `e39fbfa` for both.
- [x] **2026-12-17: Lidar ownership answered.** User: "i can keep both" (the RPLIDAR S3 and the Livox Mid-360).
  - *Evidence:* user statement, recorded in D-024.
- [x] **2026-12-17: RPLIDAR S3 bench test on Windows.**
  - *Evidence:* the GET_INFO/GET_HEALTH check returned model `0x81`, firmware 1.02, hardware revision 18, serial `8A65E1F7C2E399D7C2E592F17AB14110`, health good. RoboStudio scanned at 10.12 Hz and 32K samples/s (screenshot `docs/images/rplidar-s3/s3-robostudio-scanning.png`). The user reported a clear living-room outline. Required a driver change (session log 2026-12-17).
- [x] **2026-12-17: (User) 12 V DC adapter and barrel-to-screw-terminal adapter on hand.**
  - *Evidence:* user-reported, and used to power the Mid-360 successfully. Rating not reported.
- [x] **2026-12-17: Mid-360 first power-on with Livox Viewer 2.**
  - *Evidence:* Ethernet link at 100 Mbps; lidar at `192.168.1.199`; 2.89 MB/s of data; Viewer 2 "Sampling", serial `47MCNB70032799`, 20,064 points per 100 ms frame (screenshots in `docs/images/livox-mid360/`). The firmware version wasn't recorded (separate P0 task).
- [x] **No longer needed: playing the Mid-360 sample data in Viewer 2** (an optional task from 2026-12-16 to check that Viewer 2 runs on Windows 11).
  - *Evidence:* Viewer 2.3.0 ran on this Windows 11 laptop with the real lidar on 2026-12-17.
- [x] **2026-12-17: Bench-test helper and hardware images added to the repo** (user-approved).
  - *Evidence:* `tools/rplidar_info.ps1` (parses with 0 errors); `docs/images/` with 5 photos and 4 screenshots, checked for location data and personal details (`docs/images/README.md`).

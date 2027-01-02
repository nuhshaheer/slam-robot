# TODO: Slam Robot

Actionable tasks by priority. Keep this consistent with `PROJECT_STATUS.md`. Mark a task done only with evidence (say what). A task that was only attempted is not done.
**Owner:** User (needs the user's hands, eyes or decision), Agent, or both.

## P0: Now
Parts for the first robot are ordered (D-028). The target is January 15, 2027, but it isn't a hard deadline (user).
- [ ] **(User + Agent) Bench-test the Pico W, one L298N and one old motor.** Wiring and warnings are in the header of `tools/pico_motor_test.py`.
  1. Put MicroPython on the Pico W (the `.uf2` from micropython.org, with BOOTSEL held).
  2. Wire it with everything unplugged, then plug in only the Pico's USB.
  3. Send a photo of the wiring. Connect the 12 V only after it has been checked.
  4. The agent runs the test over USB (`pyserial` is installed).
  - *Verify:* the motor turns both ways and stops, and the script prints `RESULT: finished`. If it can't be made to work, order the Yahboom 4-channel driver as the backup (D-029).
- [ ] **(User) Send the motor listing's wiring picture** (the third one in the listing).
  - *Verify:* the six wires (motor +/−, encoder power, ground, A, B) are recorded in `PROJECT_STATUS.md` section 4.
- [ ] **(User) Check what's at home:** micro-USB data cable, soldering iron or lever connectors, filament, USB-C 5 V 3 A charger, microSD card size and a way to plug it into the laptop, and whether the barrel-to-screw-terminal adapter is 5.5 × 2.1 mm.
  - *Verify:* each item is marked as on hand or to buy in `PROJECT_STATUS.md` section 4.
- [ ] **(User) Decide on Ubuntu next to Windows (D-013),** then follow `docs/guides/01-laptop-setup.md`. This is the longest job and doesn't need any parts.
  - *Verify:* D-013 updated; later, the guide's done checklist, including the TurtleBot3 simulation driving to a goal.
- [ ] **(User) Confirm the drive configuration (D-002):** two wheels plus a caster. The ordered parts are for this layout.
  - *Verify:* D-002 marked accepted by the user.
- [ ] **(User + Agent) Set up the Raspberry Pi 4** when it arrives (expected 2027-01-03): Ubuntu Server 24.04 without a desktop, Wi-Fi, and ROS 2 Jazzy.
  - *Verify:* the laptop can log in over Wi-Fi, and a ROS 2 test message crosses between the two (needs ROS 2 on the laptop).
- [ ] **(User) Check the Pico kit's accelerometer module.** Look for "GY-521" or "MPU-6050" on the board, and check that the Pico W is there.
  - *Verify:* the label is recorded in `PROJECT_STATUS.md` section 4.
- [ ] **(Agent, next time the S3 is plugged in) Run the saved `tools/rplidar_info.ps1` end to end.** Close RoboStudio first. Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools\rplidar_info.ps1`.
  - *Verify:* it prints `DRIVER: ... version 11.6.0.420` with no warning, the same model/firmware/serial as on 2026-12-17, and `RESULT: ok`.
- [ ] **(User) Rename the project folder to `slam robot`.** Do it after closing VS Code (steps in the 2026-10-29 session log, "Remaining work"). Still pending on 2026-12-30.
  - *Verify:* VS Code opens the renamed folder, and `/catchup` reports branch `main` with remote `origin` reachable.
- [ ] **(User, optional) Pre-approve the read-only helper scripts** so `/catchup` and `/wrap` don't ask each time. Either choose "Yes, and don't ask again" when prompted, or add the allow rules listed in the 2026-10-29 session log to `.claude/settings.json`. Agents are not allowed to add these themselves.
  - *Verify:* `/catchup` runs `git_sync.sh` without a prompt.

## P1: Next (Step 0, design; see `docs/guides/00-robot-design.md`)
- [ ] **(User + Agent) Check the new motors when they arrive.** Check the wire order first. Then test that both turn, and that both encoders count up forward and down in reverse.
  - *Blocked by:* delivery, the wiring picture, and the bench test (P0).
  - *Verify:* counts per wheel turn measured for both motors (turn the wheel by hand 10 times) and recorded.
- [ ] **(Agent, then both) Write and tune the wheel-speed PID on the Pico W** (D-029). It must stop the motors when commands stop arriving and when a wheel is stuck.
  - *Blocked by:* the encoder check.
  - *Verify:* each wheel holds a set speed on the floor under the robot's weight, with the plots saved. Pulling the USB cable stops the motors.
- [ ] **(User) Measure the new parts:** motor diameter, length and screw holes; wheel diameter and width; caster height; battery, Pi and L298N size.
  - *Verify:* tables in `docs/guides/00-robot-design.md` section 1 filled in.
- [ ] **(User) Garage survey:** narrowest gap, cracks or bumps, low hazards, mirrors and glass, and the Wi-Fi strength there. The floor is hard (user, 2027-01-01).
  - *Verify:* room table filled in.
- [ ] **(User + Agent) IMU check:** read the kit's accelerometer/gyro module over USB on Windows, and measure the gyro's drift while it sits still.
  - *Blocked by:* the module's label check (P0).
  - *Verify:* live readings, and a recorded drift value with how it was measured.
- [ ] **(User) Choose whether and how to use Drake (D-023).** Options and the recommendation are in `DECISIONS.md`. Nothing to buy. First tell the agent about the separate RL project (task, simulator, progress, Windows or Linux), because Drake may fit better there. A sibling folder named `3 - RL in Isaac Lab` suggests NVIDIA Isaac Lab (seen 2026-12-16; not confirmed by the user).
  - *Verify:* D-023 updated with the user's choice.
- [ ] **(Agent) Turn measurements into a concrete layout:** footprint, height, mass estimate, motor torque check, and the S3's mounting height. Check whether the base fits the P1S bed (about 256 mm) in one piece (D-016).
  - *Blocked by:* the new parts' measurements.
  - *Verify:* numbers recorded in `docs/guides/00-robot-design.md` and `PROJECT_STATUS.md`.
- [ ] **(User + Agent) Print one motor mount** as a fit test before designing the full shell (PETG).
  - *Blocked by:* the final motors and their measurements.
  - *Verify:* the motor fits and holds without play.
- [ ] **(User + Agent) CAD model of the 3D-printed shell, and URDF export** (D-016). Onshape is the proposed tool.
  - *Blocked by:* the final motors, measurements and drive confirmation.
  - *Verify:* Onshape link in the repo; URDF file committed.

## P2: Later (see `docs/ROADMAP.md`)
- [ ] **(User + Agent) First lidar test under ROS 2 on Linux:** `sllidar_ros2` for the S3. For the Mid-360 later: Livox-SDK2 + `livox_ros_driver2`, and note the `192.168.1.x` address overlap with the home Wi-Fi (`PROJECT_STATUS.md` section 9).
  - *Blocked by:* the Linux + ROS 2 setup.
  - *Verify:* the scan or point cloud shows in RViz.
- [ ] **(User + Agent) Simulation:** own URDF in Gazebo with slam_toolbox and Nav2 (roadmap Step 2).
- [ ] Roadmap Steps 3–13 are broken into tasks here only when they come up.

**Only when the Mid-360 is used again** (a possible later upgrade, D-027):
- [ ] **(User) Clean the Mid-360's optical window.** Viewer 2 raised warning `0x1040002` "The window is dirty" on 2026-12-17. Steps from the Mid-360 User Manual (Maintenance):
  1. Unplug the 12 V adapter.
  2. Blow the window off with compressed or canned air first. **Don't wipe a dusty window directly.**
  3. If stains remain, wipe gently with a clean, dry lens tissue or lens cloth.
  4. If still dirty, use a lens tissue with a small amount of isopropyl alcohol.

  While at it, look for scratches on the window and damage to the M12 connector and cable (the unit was used in an office without much care, user-reported).
  - *Verify:* at the next power-on, Viewer 2 shows the Mid-360 without the `0x1040002` warning. If it persists after a proper clean, record that (possible scratches).
- [ ] **(User, optional) Read the Mid-360 firmware version.** Viewer 2's main view doesn't show it; try the ⚙ settings panel (look only, change nothing). Don't upgrade the firmware until the release notes are checked (latest listed: v13.18.0244, 2025-04-11).
  - *Verify:* the version is recorded in `PROJECT_STATUS.md` section 4.

## Maintenance
- [ ] **(User) Confirm the folder layout (D-026)**, applied on 2026-12-30.
  - *Verify:* D-026 marked accepted, or changed.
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
  - *Evidence:* Ethernet link at 100 Mbps; lidar at `192.168.1.199`; 2.89 MB/s of data; Viewer 2 "Sampling", serial `47MCNB70032799`, 20,064 points per 100 ms frame (screenshots in `docs/images/livox-mid360/`). The firmware version wasn't recorded (separate P2 task).
- [x] **No longer needed: playing the Mid-360 sample data in Viewer 2** (an optional task from 2026-12-16 to check that Viewer 2 runs on Windows 11).
  - *Evidence:* Viewer 2.3.0 ran on this Windows 11 laptop with the real lidar on 2026-12-17.
- [x] **2026-12-17: Bench-test helper and hardware images added to the repo** (user-approved).
  - *Evidence:* `tools/rplidar_info.ps1` (parses with 0 errors); `docs/images/` with 5 photos and 4 screenshots, checked for location data and personal details (`docs/images/README.md`).
- [x] **(User) Commits `8b25d5c` (2026-12-17) and `63f7b06` (2026-12-30) pushed.**
  - *Evidence:* on 2026-12-30 `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind), and `git rev-parse origin/main HEAD` gave `63f7b06` for both.
- [x] **2026-12-30: Working plan saved as tentative (D-027),** including a tentative lidar choice (D-024: the S3, with the Mid-360 later).
  - *Evidence:* the user's request, quoted in D-027 and session log `2026-12-30-working-plan.md`. Not a final decision.
- [x] **(User) Commit `bfc433f` (2026-12-30) pushed.**
  - *Evidence:* on 2027-01-01 `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind) with HEAD `bfc433f`.
- [x] **2027-01-01: Parts for the first robot chosen and ordered (D-028).**
  - *Evidence:* the user's screenshots, "yea i redered two motor kits", and "the pi i ordered comes sunday". Nothing has arrived yet.
- [x] **2027-01-01: Encoder approach settled (D-005)** by buying motors with built-in encoders.
  - *Evidence:* the order above. Looking at the back of an old motor is no longer needed.
- [x] **2027-01-01: Printer known.** The user has a Bambu Lab P1S for the robot's parts.
  - *Evidence:* user statement. Filament on hand is still unknown (P0).

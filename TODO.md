# TODO: Slam Robot

Actionable tasks by priority. Keep this consistent with `PROJECT_STATUS.md`. Mark a task done only with evidence (say what). A task that was only attempted is not done.
**Owner:** User (needs the user's hands, eyes or decision), Agent, or both.

## P0: Now
- [ ] **(User + Agent) Finish the RPLIDAR S3 bench test on Windows.** In progress since 2026-12-16. The USB adapter works (COM4), but RoboStudio froze on connect. Steps:
  1. Close RoboStudio.
  2. Plug the kit's USB-DC power cord into the adapter and into a second USB port.
  3. Report whether the lidar spins or the adapter's light comes on.
  4. Agent: run the read-only GET_INFO/GET_HEALTH check on COM4 (2026-12-16 session log, "Technical details").
  5. Retry RoboStudio: Lidars → Manually connect → USB → COM4 → Start Scan.
  - *Verify:* RoboStudio shows a live scan outline of the room. The model ID, firmware, hardware revision, serial number and health are recorded in `PROJECT_STATUS.md` section 4.
- [ ] **(User) Get a 12 V DC adapter rated 2 A or more** (label says 12V DC ⎓, center-positive), **plus a female 5.5 × 2.1 mm barrel-jack-to-screw-terminal adapter.** Needed only for the Mid-360 bench test. Both are also useful for later bench tests (D-008).
  - *Verify:* the user reports both on hand.
- [ ] **(User + Agent) Mid-360 first power-on with Livox Viewer 2.** Steps (2026-12-16 session log, "Technical details"):
  1. Unzip Viewer 2, preferably outside OneDrive.
  2. Set the laptop's Ethernet port to static `192.168.1.50` / `255.255.255.0`.
  3. With the adapter unplugged, wire red → + and black → −.
  4. Connect the Ethernet cable, then plug in the adapter last.
  - *Blocked by:* the 12 V adapter.
  - *Verify:* Viewer 2 shows a live point cloud, and the firmware version is recorded. Don't update the firmware until the release notes are checked (and only with the owner's OK if the unit is borrowed).
- [ ] **(User) Say whether the Mid-360 and the RPLIDAR S3 are owned or borrowed.** If borrowed: from whom, for how long, and is it OK to mount them on a robot?
  - *Verify:* recorded in `PROJECT_STATUS.md` section 4 and in D-024.
- [ ] **(User, optional) Watch the Mid-360 sample data.** Download "Mid-360 Point Cloud Data – Indoor" from Livox and play it in Viewer 2 (no lidar needed). This also tests whether Viewer 2 runs on Windows 11.
  - *Verify:* the user reports that it played (or the error it gave).
- [ ] **(User) Rename the project folder to `slam robot`.** Do it after closing VS Code (steps in the 2026-10-29 session log, "Remaining work"). Still pending on 2026-12-16.
  - *Verify:* VS Code opens the renamed folder, and `/catchup` reports branch `main` with remote `origin` reachable.
- [ ] **(User, optional) Pre-approve the read-only helper scripts** so `/catchup` and `/wrap` don't ask each time. Either choose "Yes, and don't ask again" when prompted, or add the allow rules listed in the 2026-10-29 session log to `.claude/settings.json`. Agents are not allowed to add these themselves.
  - *Verify:* `/catchup` runs `git_sync.sh` without a prompt.

## P1: Next (Step 0, design; see `steps/00-robot-design.md`)
- [ ] **(User + Agent) Decide which lidar to use (D-024)**, and whether to drop the RPLIDAR C1 purchase (D-009). The options and the recommendation are in `DECISIONS.md`.
  - *Blocked by:* the ownership answer and both bench tests.
  - *Verify:* D-024 updated with the user's choice.
- [ ] **(User) Measure one motor:** body diameter, total length, screw holes on the gearbox face, weight. Check for a **rear shaft stub**.
  - *Verify:* motor table in `steps/00-robot-design.md` section 1 filled in.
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
- [ ] **(Agent) Turn measurements into a concrete layout:** footprint, height, mass estimate, motor torque check.
  - *Blocked by:* measurements and drive decision.
  - *Verify:* numbers recorded in `steps/00-robot-design.md` and `PROJECT_STATUS.md`.
- [ ] **(User + Agent) CAD model in Onshape and URDF export** (D-016).
  - *Blocked by:* drive decision.
  - *Verify:* Onshape link in the repo; URDF file committed.

## P2: Later (see `docs/ROADMAP.md`)
- [ ] **(User) Decide the OS approach (D-013)** and complete `steps/01-laptop-setup.md`.
  - *Verify:* the guide's done checklist, including the TurtleBot3 simulation driving to a goal.
- [ ] **(User + Agent) Simulation:** own URDF in Gazebo with slam_toolbox and Nav2 (roadmap Step 2).
- [ ] Roadmap Steps 3–13 are broken into tasks here only when they come up.

## Maintenance
- [ ] **(User) Choose repository visibility (D-020).** Make it public when it's ready to show.
- [ ] **(Agent) After changing `.claude/scripts/` or `.claude/hooks/`, run the tests.**
  - *Verify:* `bash .claude/scripts/tests/test_agent_scripts.sh` ends with `0 failed`.

## Done
- [x] **2026-10-26 to 27: Planning, research and step guides.**
  - *Evidence:* `RESEARCH.md`, `steps/`, session log `2026-10-26-planning-and-research.md`.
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

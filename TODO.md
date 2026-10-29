# TODO: Slam Robot

Actionable tasks by priority. Keep this consistent with `PROJECT_STATUS.md`. Mark a task done only with evidence (say what). A task that was only attempted is not done.
**Owner:** User (needs the user's hands, eyes or decision), Agent, or both.

## P0: Now
- [ ] **(User) Review and push the first commit.** Exact commands are in the latest session log (`docs/sessions/`), under "Commit".
  - *Verify:* `git log --oneline origin/main` shows the commit, and https://github.com/nuhshaheer-2007/slam-robot shows the files.
- [ ] **(User) Rename the project folder to `slam robot`.** Do it after closing VS Code (steps in the 2026-10-29 session log, "Remaining work").
  - *Verify:* VS Code opens the renamed folder, and `/catchup` reports branch `main` with remote `origin` reachable.
- [ ] **(User) In a new Claude Code session, run `/catchup`.** At the end of that session, run `/wrap`; it hasn't yet been launched as a slash command by you.
  - *Verify:* both appear in the `/` menu, `/catchup` prints a handoff summary, and `/wrap` ends with Git commands and the "Nothing has been pushed" line.
- [ ] **(User, optional) Pre-approve the read-only helper scripts** so `/catchup` and `/wrap` don't ask each time. Either choose "Yes, and don't ask again" when prompted, or add the allow rules listed in the 2026-10-29 session log to `.claude/settings.json`. Agents are not allowed to add these themselves.
  - *Verify:* `/catchup` runs `git_sync.sh` without a prompt.

## P1: Next (Step 0, design; see `steps/00-robot-design.md`)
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

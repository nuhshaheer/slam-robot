# Session 2027-01-01: Parts chosen and motor bench test written

**Date:** 2027-01-01
**Session ID:** a56f453c-96be-4605-bfd3-c523e9303dee
**Agent:** Claude Code (Opus 5.6) in VS Code on Windows 11
**Log status:** final. If /wrap runs again in the same session, it updates this file instead of creating a new one.

<!--
Rules for this log (keep these comments; they do not render):
- Record only what actually happened in this session. Mark anything uncertain as uncertain.
- Use the status words from CLAUDE.md: Verified, Implemented (unverified), In progress,
  Planned, Blocked, Tentative.
- Write "None" in a section that does not apply. Never delete a section; check_docs.sh
  requires every heading below, spelled exactly as shown.
- Never claim hardware was verified unless it was tested on the physical hardware.
-->

## Starting state and objective
Previous session: [2026-12-30-working-plan.md](2026-12-30-working-plan.md). Its commit `bfc433f` was on GitHub and the working tree was clean. The plan was a 2D exploration robot with the RPLIDAR S3 on two wheels plus a caster (D-027, tentative). Nothing had been bought, and the old motors' encoder question was open (D-005).

The session started with `/catchup`. The user then said they were "willing to rethink the entrie building proocess and buy new parts". The objective became choosing the parts and the motor control, with a target of January 15, 2027 (later: "its not really a hard deadline").

## Work completed
- Parts for the first robot chosen and **ordered by the user** (D-028). User-reported from screenshots; nothing has arrived.
- Motor control chosen: the owned Pico W plus one owned L298N (D-029, accepted).
- Onboard computer chosen: a Raspberry Pi 4 (1 GB) that passes data to the laptop (D-030, accepted by purchase).
- Test area set: the user's garage, a hard floor.
- Motor bench test written: `tools/pico_motor_test.py`. **Implemented (unverified):** checked against a simulated Pico only.
- Motors, drivers, stores and Ender 3 parts researched; results are in `docs/RESEARCH.md`, "Parts search".
- Project documents updated to match.

## Files created or modified
- `tools/pico_motor_test.py`: new. MicroPython test for one motor.
- `docs/sessions/2027-01-01-parts-and-motor-test.md`: new. This log.
- `docs/sessions/SESSION_LOG.md`: one row added.
- `docs/PROJECT_STATUS.md`: plan, architecture, power wiring, hardware tables, risks and next steps.
- `docs/TODO.md`: new P0 and P1 tasks; finished items moved to done.
- `docs/DECISIONS.md`: D-028 to D-031 added. D-005 accepted. D-006, D-010 and D-022 superseded. Notes added to D-002, D-003, D-004, D-013, D-016 and D-027.
- `docs/PROJECT_BACKGROUND.md`: requirements, owned parts, environment and lessons.
- `docs/ROADMAP.md`: target dates and a new buying table.
- `docs/RESEARCH.md`: "Parts search" section.
- `docs/guides/00-robot-design.md`: measurement tables for the new parts, garage floor, P1S bed.
- `README.md`, `CLAUDE.md`: current status.

## Technical details
**Ordered parts** (prices from the user's screenshots, about $168 before tax):

| Item | Qty | Price |
|---|---|---|
| SatcOp 12 V encoder gear motor kit, 130 RPM, 65 mm wheel, coupling, bracket | 2 | $17.20 each |
| PlusRoc 1-inch ball casters (4-pack) | 1 | $9.49 |
| TalentCell 12 V 6000 mAh battery with charger | 1 | $33.99 |
| PlusRoc 12/24 V to 5 V 3 A USB-C converter | 1 | $8.99 (Prime price) |
| KOLACEN inline fuse holders with 5 A and 10 A fuses | 1 pack | $9.99 |
| Raspberry Pi 4 Model B, 1 GB | 1 | $71.49 |

**Bench-test wiring** (one motor, L298N channel A):
- Pico GP16 → ENA (jumper cap off; the signal pin in line with IN1, not the 5 V pin)
- Pico GP17 → IN1, GP18 → IN2, Pico GND → L298N GND
- 12 V + → L298N 12V; 12 V − → L298N GND (same screw as the Pico's ground)
- Motor → OUT1 and OUT2
- Never connect the L298N's 5V terminal to the Pico. Plug the 12 V in last and unplug it first.

**Test program:** 1 kHz PWM, 60% power at most, 5% steps every 0.15 s, a 2 s hold, forward then reverse, about 14 s. A `try/finally` block switches the motor off however the test ends.

**Power plan for the robot:** see `docs/PROJECT_STATUS.md` section 3.

**Calculated, not measured:**
- Top speed about 0.44 m/s (130 RPM, 65 mm wheels). Through the L298N, about 0.4 m/s on a full battery and 0.26 m/s on a nearly empty one.
- Robot weight about 2.5 kg, needing under 1 kg·cm per motor.
- Battery run time about 3–4 hours.

## Commands and configuration changes
Run from the repository root in Git Bash:
- `/catchup`: `git_sync.sh`, `check_docs.sh`
- `/wrap`: `repo_audit.sh`, `check_docs.sh`, `git_sync.sh --check-only`, and the simulated motor check
- A one-off script outside the repository made the edits to the existing documents. It writes only if every edit matches exactly once.

No settings or configuration changed. Nothing was installed.

## Tests and results
- **Tested successfully:** `git_sync.sh` at `/catchup`: up to date, 0 ahead, 0 behind, HEAD `bfc433f`.
- **Tested successfully:** `check_docs.sh` at `/catchup` and at the start of `/wrap`: 0 failures, 0 warnings.
- **Tested successfully:** `repo_audit.sh` at the start of `/wrap`: exit 0, no secrets, nothing staged, one new file (`tools/pico_motor_test.py`).
- **Tested successfully, in simulation only:** `tools/pico_motor_test.py` on a simulated Pico, run three times with the same result. The full run took 13.8 s with power at most 60.0%. Both direction pins were never on together, and the direction never changed under power. The motor ended off after the full run and after four different interruptions. The checking script was temporary and isn't in the repository.
- **Tested successfully:** at the end of `/wrap`, `check_docs.sh` gave 0 failures and 0 warnings, and `repo_audit.sh` found no secrets, nothing staged, and 12 files to commit.
- **Not tested:** the same program on a real Pico, L298N or motor. MicroPython isn't on the Pico yet, and no Pico or Raspberry Pi was found on USB when checked.
- **Not run:** `test_agent_scripts.sh`, because nothing in `.claude/scripts/` or `.claude/hooks/` changed.

## Hardware experiments and measurements
None.

## Bugs and troubleshooting
Mistakes the assistant made and corrected:
- Called motor PID something the user wanted to learn. The user asked "was the PID ever really even part of the praoject?" It had only been the assistant's proposal (D-006).
- Explained the battery's splitter cable the wrong way round. The battery has a socket, so one **male** end goes into it and the other goes to the screw-terminal adapter.
- Advised against the $71.49 Pi before knowing it was already ordered. The user kept it.
- Said the caster had no screw holes. Its listing shows four.
- Wrote "about 12 seconds" in the motor test. The simulation gave 13.8, so the text now says about 14.
- Suggested controlling Chrome to search Amazon. The browser tool isn't allowed to open that site, so the user sent screenshots.

## Failed approaches
- **Ender 3 parts as the drive system.** Steppers with TMC2209 drivers, or the printer's own mainboard over USB. Dropped by the user as more work than it's worth (D-004).
- **Ordering from RobotShop or Hiwonder.** $30–34 and $25 shipping on small orders.
- **Add-on encoders for the old motors.** Dropped in favour of motors with built-in encoders.
- **The 500 RPM version of the motor kit.** Too fast and too weak for slow mapping.
- **Arduino car kits.** No encoders seen, and weak motors.
- **Relay modules or the IRF520 modules as motor drivers.** They can't do both directions and smooth speed.
- **Reading store pages directly.** Amazon, RobotShop, Cytron, Newegg and some others refused automated access.

## Decisions
- **D-028** parts for the first robot: accepted (the user bought them).
- **D-029** Pico W plus L298N: accepted. User: "ok id say we go with the pico and l298n". Backup: the Yahboom 4-channel driver, only if the bench test fails.
- **D-030** onboard Pi 4 passes data, laptop does the heavy work: accepted by purchase. Supersedes D-022.
- **D-031** Kai Nakamura's projects are inspiration only: accepted (user).
- **D-005** encoders: accepted (built into the new motors).
- **D-006** and **D-010**: superseded.
- **D-002** drive configuration: still tentative. The ordered parts are for two wheels plus a caster, but the user hasn't confirmed it in words.

## Open questions and blockers
- Is installing Ubuntu next to Windows OK (D-013)? Asked, not answered. It blocks all ROS 2 work on the laptop.
- Is two wheels plus a caster final (D-002)?
- What is the order of the new motors' six wires? The listing's third picture looks like the guide. Don't connect them without it.
- Gear ratio, encoder counts, torque and stall current of the new motors: unknown.
- When do the motors, battery and other parts arrive? Only the Pi's date (Sunday 2027-01-03) was given.
- Does the converter work down to the battery's 9 V?
- On hand at home? Micro-USB data cable, soldering iron or lever connectors, filament, USB-C charger, microSD card size and reader.
- How strong is the Wi-Fi in the garage?

## Remaining work
- Run the motor test on hardware.
- Set up the Pi and the laptop.
- Encoder reading and speed PID on the Pico.
- Measure the parts, then design and print the base.
- Older items still open in `docs/TODO.md`: folder rename, kit accelerometer check.

## Recommended next task
Bench-test the Pico W, one L298N and one old motor, following the header of `tools/pico_motor_test.py`. Have a photo of the wiring checked before connecting the 12 V. It's done when the motor turns both ways and stops, and the script prints `RESULT: finished`.

## Commit
Not committed yet: changes left in the working tree for the user to review, commit and push.

# Decisions: Slam Robot

Chronological record of significant decisions and open design questions.
- **Statuses:** proposed (suggested or open, not decided), tentative (leaning, not final), accepted (decided by the user), rejected, superseded (replaced by a later entry).
- Never delete an entry. When a decision changes, mark the old entry superseded and add a new one.
- Only the user can accept a design decision. Agents may propose.

History note: entries dated before 2026-10-26 come from the user's original README, which existed before any recorded session. Its earlier history is unknown.

---

### D-001: Project goal and concept
- **Date:** before 2026-10-26 (original README)
- **Status:** accepted (goal set by the user)
- **Decision / question:** Build a robot that maps the user's room and navigates it on its own, using lidar SLAM and ROS 2. The main measured result compares raw wheel odometry with EKF-fused localization against tape-marked ground truth.
- **Context and reasoning:** User's original project definition.
- **Alternatives considered:** None recorded.
- **Evidence:** Original README text (preserved in the 2026-10-26 session log).

### D-002: Drive configuration (wheel layout)
- **Date:** before 2026-10-26 (original plan); reopened 2026-10-26; confirmed open 2026-10-29
- **Status:** tentative (undecided; leaning away from mecanum; do not assume any drive type)
- **Decision / question:** Which drive layout? The original README planned 4-wheel mecanum. On 2026-10-26 the user said: "we don't have to use mecanum wheels, I just have them". On 2026-10-29 the user said the wheel configuration must stay undecided until confirmed. Later on 2026-10-29 the user said: "I probably won't use mecanum wheels". That's a leaning, not a final decision.
- **Context and reasoning:** The user already owns 4 mecanum wheels and 4 gearmotors. Mecanum allows sideways motion and slips a lot, which makes the odometry-vs-EKF result larger. A 2-wheel differential drive with a caster is simpler, better documented, and handles carpet better.
- **Alternatives considered:**
  - 4-wheel mecanum
  - 2-wheel differential drive + caster (2 of the owned motors)
  - 4-wheel skid steer
  - Two-wheel self-balancing (see D-003)
- **Evidence:** A mecanum-on-carpet preprint (start-up deadzone about 75% wider, turning differs by direction; see RESEARCH.md). gm0 mecanum guidance. linorobot2 supports both mecanum and 2WD with the candidate parts.
- **Recommendation history:** 2026-10-26, before the portfolio goal was stated, the assistant recommended 2WD for simplicity. Later that day, after the user stated the portfolio goal, it recommended mecanum on a hard floor and 2WD on carpet. Neither recommendation was accepted.
- **Blocked on:** floor type and wheel/motor measurements (`docs/guides/00-robot-design.md`), then the user's choice.
- **Update 2026-12-30:** the working plan (D-027) uses a 2-wheel differential drive with a caster. The user agreed to save that plan but said "nothing final", so the status stays tentative. The assistant's reasons: simplest layout, works on carpet and hard floors, and needs only two encoders.
- **Update 2027-01-01:** the user chose the garage (hard floor) as the test area and ordered two motor-and-wheel kits plus ball casters (D-028), which fits only this layout. The user hasn't said in words that the drive type is final, so the status stays tentative until they do.

### D-003: Two-wheel self-balancing robot with lidar
- **Date:** 2026-10-26
- **Status:** proposed (assistant recommends not combining this with the first robot; the user has not decided)
- **Decision / question:** User asked whether a PID-balanced two-wheel robot with a lidar on top is feasible or "too much".
- **Context and reasoning:** It's feasible, but it's a different robot, not an add-on:
  - Mecanum wheels don't work for balancing.
  - Balancing needs fast loops (about 200–500 Hz) on the microcontroller.
  - The 2D lidar tilts as the robot rocks: at a 30 cm mount height and 5° lean, the beam hits the floor about 3.4 m away and creates fake walls.
  - Falls risk damaging the lidar.
  - It doesn't serve the mapping goal.
- **Alternatives considered:** Build it as a second robot later, reusing the firmware, IMU, lidar and ROS setup.
- **Evidence:** Engineering reasoning (geometry and control), not tested.
- **Update 2027-01-01:** user: "im sure we can do a differnet PID project in the future sometime". The assistant suggested this robot for that. Not decided.

### D-004: Use the Ender 3's stepper motors as drive motors
- **Date:** 2026-10-26
- **Status:** superseded by D-006
- **Decision / question:** Assistant suggested using the Ender 3's NEMA 17 steppers. Step counting replaces encoders, and the parts are already owned.
- **Context and reasoning:** Superseded the same day after the user stated the portfolio and learning goal. DC motors with encoders teach closed-loop PID, which is more job-relevant. The printer is also needed to print the chassis.
- **Alternatives considered:** DC gearmotors with encoders (D-006).
- **Evidence:** Reasoning only.
- **Update 2027-01-01:** reconsidered, because the user now has a Bambu Lab P1S and the Ender 3 sits unused. Two versions were looked at: the steppers with separate TMC2209 drivers, and reusing the printer's own mainboard over USB. Dropped by the user: "i think im gonna dodge the ender 3 idea it just seems like more work than its cut out to be". Notes in RESEARCH.md, "Parts search".

### D-005: Encoder approach
- **Date:** 2026-10-26
- **Status:** accepted (the user ordered two motors with built-in encoders, 2027-01-01; D-028)
- **Decision / question:** How to get wheel rotation feedback for the owned gearmotors?
- **Context and reasoning:** If the motor has a rear shaft stub, add magnetic hall quadrature encoders (~$50 for 4, estimate). If not, buy matching gearmotors with built-in hall encoders (~$120, estimate), with the same body and a 6 mm D-shaft so the wheels still fit.
- **Alternatives considered:** Slotted optical disks (rejected as too coarse; lidarbot replaced them). Stepper motors (D-004, superseded).
- **Evidence:** lidarbot project notes (RESEARCH.md). Prices are rough marketplace estimates.
- **Update 2026-12-30:** the user believes the owned motors have no encoders (not checked). With two drive wheels (D-027), only two encoders are needed, roughly half the prices above: ~$25 for two add-on encoders, or ~$60 for two motors with encoders built in. The back of a motor settles it:
  - a small circuit board with about 6 wires: it probably already has an encoder
  - a shaft stub: an encoder can probably be added
  - closed: buy motors with built-in encoders
- **Update 2027-01-01:** settled by buying two new motors with built-in encoders. The back of the old motors no longer needs checking.

### D-006: Keep DC gearmotors with encoders and per-wheel speed PID; the Ender 3 stays a printer
- **Date:** 2026-10-26
- **Status:** superseded by D-028 (new motors) and D-029 (speed control)
- **Decision / question:** Drive with the owned 12 V DC gearmotors plus encoders, with a speed PID loop per wheel on the microcontroller.
- **Context and reasoning:** Closed-loop motor control is a core learning goal and is job-relevant. The motors are already owned, and the printer is needed for the chassis.
- **Alternatives considered:** Ender 3 steppers (D-004).
- **Evidence:** Reasoning. linorobot2 uses the same pattern (PID gains Kp 0.6, Ki 0.8, Kd 0.5 as a starting point).
- **Correction 2027-01-01:** calling PID "a core learning goal" was the assistant's reading. The user asked "was the PID ever really even part of the praoject?" It was the assistant's proposal, never a stated requirement. It stays in the plan because DC motors need it to hold a steady speed.

### D-007: Project purpose is portfolio and learning
- **Date:** 2026-10-26
- **Status:** accepted (user statement)
- **Decision / question:** User: "it's just a learning opportunity for a portfolio project ... to improve my engineering knowledge and chance to get a job."
- **Context and reasoning:** This favors measured results, self-written components (firmware, exploration) and clear write-ups over quick shortcuts.
- **Alternatives considered:** None.
- **Evidence:** User statement.

### D-008: Buy parts only when their step comes up
- **Date:** 2026-10-26
- **Status:** accepted (user statement)
- **Decision / question:** User: "the worst thing we can do is to buy parts that won't be used."
- **Context and reasoning:** The buying plan in `docs/ROADMAP.md` is staged by build step.
- **Alternatives considered:** Buy everything up front (rejected).
- **Evidence:** User statement.

### D-009: Lidar model
- **Date:** before 2026-10-26 (original README listed RPLIDAR C1); price-checked 2026-10-26
- **Status:** tentative (not purchased)
- **Decision / question:** RPLIDAR C1 (~$80–100).
- **Context and reasoning:** Supported by linorobot2 and `sllidar_ros2`. The LD19 alternative was not cheaper in the US ($104–141).
- **Alternatives considered:** LD19/LD06, RPLIDAR A1. A hobbyist wiki says the A1 needs tighter power and is not ideal for a first robot.
- **Evidence:** Vendor listings and project wikis (RESEARCH.md, "Price checks").
- **Update 2026-12-16:** an RPLIDAR S3 and a Livox Mid-360 became available to the user (ownership unknown), so buying the C1 may be unnecessary. See D-024. The status is unchanged until the user decides.
- **Update 2026-12-17:** the user can keep both lidars, and the S3 passed its bench test. So the C1 purchase is likely unnecessary. The status stays tentative until the user decides D-024.
- **Update 2026-12-30:** the working plan (D-027) uses the owned S3, so the C1 isn't on the buying list any more. Not final.

### D-010: Microcontroller and quantity
- **Date:** 2026-10-26
- **Status:** superseded by D-029 (the owned Pico W)
- **Decision / question:** One Raspberry Pi Pico 2 or Pico 2 W (a second as an optional spare), not the original "Pico 2 W ×2–3".
- **Context and reasoning:** One Pico can run all motors, encoders (via PIO) and the IMU. linorobot2 runs everything on one board. Wi-Fi micro-ROS is not recommended on the Pico.
- **Alternatives considered:** The owned Arduino (limited interrupt pins for 4 quadrature encoders; kept for bench tests). ESP32.
- **Evidence:** linorobot2_hardware README.
- **Update 2026-12-30:** the user owns a Raspberry Pi **Pico W** in a starter kit (user-reported, not tested). The working plan (D-027) uses it instead of buying a Pico 2. It's the older, slower chip (RP2040), but its PIO hardware can also read encoders. Connect it over USB: upstream linorobot2 doesn't support Wi-Fi to the microcontroller, and Pico W support in a fork is marked untested (RESEARCH.md, "Pico W starter kit"). Status unchanged.

### D-011: Software stack and build order
- **Date:** 2026-10-26 (revised 2026-10-27)
- **Status:** proposed
- **Decision / question:** Use ROS 2 with slam_toolbox (mapping), Nav2 (navigation) and robot_localization (EKF). Changes to the original build order:
  - simulate first
  - EKF before SLAM
  - add autonomous frontier exploration
  - measure three estimates (odometry, EKF, SLAM)
- **Context and reasoning:**
  - Simulating first lets the whole software stack be learned for free.
  - SLAM and Nav2 consume the EKF's output.
  - Without exploration, "maps the room on its own" means a person drives it.
  - Hobby builds never quantify the EKF gain, so measuring it is the differentiator.
- **Alternatives considered:** The original order (EKF last, no exploration, two-way comparison), which this supersedes as a plan.
- **Evidence:** linorobot2, lidarbot, the RBE 3002 projects, and the encoder vs. EKF thesis (RESEARCH.md).

### D-012: How the microcontroller talks to ROS 2
- **Date:** 2026-10-26
- **Status:** proposed
- **Decision / question:** A custom serial protocol plus a ros2_control hardware interface (recommended: industry-standard, teaches more) or micro-ROS on the Pico (faster to get running; linorobot2's approach)?
- **Alternatives considered:** Both listed above.
- **Evidence:** lidarbot and Articulated Robotics use ros2_control; linorobot2 uses micro-ROS.

### D-013: Development operating system
- **Date:** 2026-10-26; user comment 2026-10-27
- **Status:** tentative (on hold by the user)
- **Decision / question:** Ubuntu 24.04 + ROS 2 Jazzy, dual-booted with Windows (recommended), or Linux only. User, 2026-10-27: "I'll probably change this PC to a linux or smth", then asked to hold until the robot design is done.
- **Context and reasoning:** Nav2 and slam_toolbox are built for Ubuntu. WSL2 works, but USB passthrough for the microcontroller and lidar adds hassle. Ubuntu 26.04 + ROS 2 Lyrical is the fallback if the new laptop hardware needs a newer kernel.
- **Alternatives considered:** WSL2. Linux only. Ubuntu 26.04 + Lyrical.
- **Evidence:** Laptop check (2026-10-27). Official install docs (`docs/guides/01-laptop-setup.md`).
- **Update 2027-01-01:** this is now the next decision needed, since the laptop runs all the mapping and navigation (D-030). The user was asked whether installing Ubuntu next to Windows is OK and hasn't answered yet.

### D-014: Demo phases, mission manager and autonomous exploration
- **Date:** 2026-10-27; updated 2026-12-30
- **Status:** tentative (part of the working plan, D-027; was proposed until 2026-12-30)
- **Decision / question:** Model the final demo on WPI's RBE 3002 final project:
  1. Explore an unknown room until the map is complete, and save it.
  2. Return to start.
  3. Drive to a goal someone else picks at random.

  Write the frontier exploration node and a state-machine mission manager yourself.
- **Context and reasoning:** The user shared two RBE 3002 projects as inspiration. It gives a clear, testable demo script.
- **Alternatives considered:** Manual driving during mapping (doesn't meet "on its own"). Using `m-explore-ros2` as is (kept as a fallback).
- **Evidence:** Kai Nakamura portfolio page; Team 15 report (RESEARCH.md).
- **Update 2026-12-30:** the user described the project as autonomous exploration of an unknown environment with frontier-based exploration. Frontier exploration on a 2D map is part of the working plan (D-027).

### D-015: Design the robot before setting up the laptop
- **Date:** 2026-10-27
- **Status:** accepted (user-directed)
- **Decision / question:** User: "hold on ... we still need to do more research. First we need to think of the robot design itself."
- **Context and reasoning:** Design became Step 0 and laptop setup Step 1 (`docs/ROADMAP.md`).
- **Alternatives considered:** Laptop setup first (the previous plan).
- **Evidence:** User statement.

### D-016: Chassis design approach
- **Date:** 2026-10-27; updated 2026-12-30
- **Status:** tentative (a 3D-printed shell is the current idea; was proposed until 2026-12-30)
- **Decision / question:** Proposed design:
  - two decks
  - battery low and centered
  - lidar as the highest point, with its scan plane low (~15–20 cm)
  - flat plywood or acrylic plates with 3D-printed PETG brackets (the Ender 3 bed is too small for a one-piece frame)
  - CAD in Onshape, exported to URDF with onshape-to-robot
  - only if a 4-wheel layout is chosen: a lockable pivoting rear axle so all wheels stay on the floor
- **Alternatives considered:** Fully printed frame in pieces. Aluminum extrusion. Fusion 360 (doesn't run on Linux). FreeCAD. Rigid 4-wheel frame. Independent springs.
- **Evidence:** TurtleBot3 and Yahboom X3 reference designs, gm0, suspension threads, PLA/PETG reports (RESEARCH.md "Robot design references").
- **Update 2026-12-30:** user: "we can do a 3d printerd shells fill ecerythign esle with electronics". So the current idea is a 3D-printed shell with the electronics inside, not plywood or acrylic plates:
  - base: motors, wheels, caster, with the battery low in the middle
  - inside: one L298N, the Pico W, and the IMU mounted flat and firmly near the center
  - lid: the S3 on top, with nothing above it
  - needs: a lid that unscrews, a battery door, openings for USB and the power switch, vents near the L298N, PETG for the motor mounts
  - **Open problem: size.** The design guide estimates 250–280 mm across for two typical 37 mm gearmotors end to end, which is wider than a 220 mm bed. If the real motors are that long, the shell must be split into pieces or the motors offset. Measure first.
  - Don't design the shell until the motors are settled (D-005), because motors with encoders may be a different size. Print one motor mount as a fit test before the full base.
- **Update 2027-01-01:** the user has a Bambu Lab P1S (bed about 256 × 256 mm), and the ordered motors look smaller than the 37 mm type assumed above. A one-piece base is more likely to fit. Measure the parts when they arrive. The caster needs a printed holder or spacer to match its height to the wheels.

### D-017: Project name and repository
- **Date:** 2026-10-29
- **Status:** accepted (user)
- **Decision / question:** Project name "Slam Robot". GitHub repository `slam-robot`, description "Documentation, software, and development of the Slam Robot project." The local folder `1 - Mecanum SLAM Robot` is to be renamed `slam robot` (user request, 2026-10-29).
- **Context and reasoning:** User request. The rename is done by the user after closing VS Code and Claude Code, because Windows can't rename a folder that a running program is using, and renaming it mid-session would cut the session off. Git and the remote are unaffected by renaming the folder. Until the rename is done, the old name is only a leftover and does not imply a drive decision.
- **Alternatives considered:** None.
- **Evidence:** Repository created 2026-10-29 (`gh repo view`).

### D-018: Agents never push; the user pushes manually
- **Date:** 2026-10-29
- **Status:** accepted (user requirement)
- **Decision / question:** Claude must never push, publish or upload to GitHub. Agents may fetch and safely fast-forward pull. Agents don't commit unless the user explicitly asks.
- **Context and reasoning:** User wants to execute every push. Enforced in depth:
  - `permissions.deny` rules for `git push` (and similar) in `.claude/settings.json`
  - a PreToolUse hook (`.claude/hooks/guard_no_push.sh`) that catches compound and indirect forms
  - an `ask` rule on `git commit`
- **Alternatives considered:** Instructions only (weaker). Deny rules only (miss `git -C dir push` and compound commands).
- **Evidence:** Hook test cases in `.claude/scripts/tests/test_agent_scripts.sh`.

### D-019: Handoff system: documentation structure, /catchup and /wrap
- **Date:** 2026-10-29
- **Status:** accepted (structure requested by the user; implementation details chosen by the agent)
- **Decision / question:** Documentation files:
  - `PROJECT_STATUS.md`: current state
  - `PROJECT_BACKGROUND.md`: durable context
  - `DECISIONS.md`: decision record
  - `TODO.md`: actionable tasks
  - `docs/sessions/`: one log per session plus an index

  `/catchup` and `/wrap` are project skills in `.claude/skills/`. The Git-safety and doc-validation steps are deterministic bash scripts (`.claude/scripts/`) covered by a test suite, not left to the agent's judgment.
- **Alternatives considered:** Legacy `.claude/commands/*.md` files (still supported; skills are preferred and allow supporting files). Instructions without scripts (less reliable).
- **Evidence:** Claude Code skills documentation (code.claude.com/docs/en/skills), checked 2026-10-29. Test results in the 2026-10-29 session log.

### D-020: GitHub repository visibility
- **Date:** 2026-10-29
- **Status:** tentative (agent default; user to decide)
- **Decision / question:** Created as **private**. For the portfolio it will probably become public later: `gh repo edit nuhshaheer/slam-robot --visibility public --accept-visibility-change-consequences`, or GitHub → Settings → Danger Zone. (The command was updated on 2026-11-05 after the GitHub account was renamed from `nuhshaheer-2007` to `nuhshaheer`.)
- **Context and reasoning:** Private exposes nothing while the setup is reviewed, and it's reversible.
- **Alternatives considered:** Public from the start.
- **Evidence:** `gh repo view` shows `"visibility":"PRIVATE"`.

### D-021: Keep the project folder in OneDrive
- **Date:** 2026-10-29
- **Status:** tentative
- **Decision / question:** The Git repository was created in the existing OneDrive folder, not moved, to preserve the user's structure.
- **Context and reasoning:** Git inside OneDrive usually works on a single machine, but sync can lock files. GitHub becomes the backup of record. After the planned Linux move, the user will clone from GitHub.
- **Alternatives considered:** Move the repo to a non-synced folder such as `C:\dev\slam-robot`.
- **Evidence:** Known OneDrive/Git interaction issues (general knowledge, not observed here yet).

### D-022: Raspberry Pi 5 is optional and bought last
- **Date:** 2026-10-26
- **Status:** superseded by D-030
- **Decision / question:** Start tethered to the laptop. Buy an onboard computer only when untethered operation is needed.
- **Context and reasoning:** Pi 5 prices rose in 2026 (4 GB about $110, 8 GB about $175 as of April 2026, against the README's ~$80 estimate). It needs a real 5 V 5 A supply, or its USB ports (and the lidar) are limited to 600 mA.
- **Alternatives considered:** Buy the Pi 5 at the start. Use another onboard computer.
- **Evidence:** Price reports and the Raspberry Pi power whitepaper (RESEARCH.md).
- **Update 2026-12-30:** prices rechecked (RESEARCH.md, "Onboard computer prices"): Pi 5 8 GB about $175–190, Intel N150 mini PC about $280–380, Jetson Orin Nano Super $399 list. Still last and optional. The working plan (D-027) runs from the laptop over USB first, so the 5 V buck converter can wait too.

### D-023: Use Drake (pydrake) as a learning track
- **Date:** 2026-11-05
- **Status:** proposed (the user wants to learn Drake; how to use it is not decided)
- **Decision / question:** User: "any way to integrate drake into this project? i am interested in learning the language." Options:
  1. **Drivetrain model and wheel-speed PID tuning** in Drake: model one DC motor + gearbox + wheel, tune the per-wheel speed PID (D-006) in simulation, then fit the model to real motor step responses once encoders exist (system identification). Assistant's recommended starting point.
  2. **Write your own EKF** in Python, using Drake's automatic differentiation for the Jacobians. Run it on recorded robot data and compare it with robot_localization.
  3. **Trajectory optimization** with Drake's `MathematicalProgram`, compared with Nav2's path planner. Later and more advanced.
  4. **Drake as the main simulator** instead of Gazebo, or a live ROS 2 bridge (`drake-ros`). Assistant recommends against (see evidence).
- **Context and reasoning:** Drake is a C++ library with Python bindings (pydrake), not a separate language. Its strengths are dynamics modeling, control design and optimization. It has no SLAM or navigation stack, so it doesn't replace slam_toolbox, Nav2 or Gazebo. Options 1–3 run offline in Python and leave the ROS 2 pipeline unchanged. Drake is free (no budget impact, D-008).
- **Alternatives considered:**
  - Not using Drake.
  - Plain NumPy/SciPy for options 1–2 (works, but teaches less Drake).
  - Using Drake in the user's separate reinforcement-learning project instead (outside this repo; raised by the user 2026-11-05). Assistant's view: the SLAM robot doesn't need Drake. Drake fits an RL project best as the model-based baseline (LQR or trajectory optimization) that an RL policy is measured against. Drake isn't the usual RL simulator: MuJoCo is, and it is faster. Drake does have an experimental Gym wrapper (`pydrake.gym`). Pending: the user's description of the RL project.
  - A standalone Drake learning project (user asked what Drake is best for, 2026-11-05). Drake fits best for balancing and swing-up control (pendulum, cart-pole, drones), robot-arm manipulation, trajectory optimization and contact-heavy simulation. The assistant suggested a cart-pole or pendulum comparing LQR, trajectory optimization and an RL policy. It's free and simulation-only, and it could double as the user's RL project if that project is a control task.
- **Evidence** (web check, 2026-11-05):
  - [Drake installation page](https://drake.mit.edu/installation.html): pip install on Ubuntu 24.04 x86_64 (Python 3.12; also 3.13–3.14 via pip) and on macOS arm64. Windows isn't listed, so on this laptop Drake needs WSL2 (unofficial community route) or the planned Ubuntu install (D-013).
  - [drake-ros README](https://github.com/RobotLocomotion/drake-ros): experimental. The listed configurations are ROS 2 Humble (Ubuntu 22.04) and Rolling; Jazzy, the planned version (D-013), isn't listed.
  - No official Drake differential-drive example was found. A Stack Overflow answer points to Drake's PR2 example, which models the mobile base as x, y and rotation joints.
  - [pydrake.systems.estimators](https://drake.mit.edu/pydrake/pydrake.systems.estimators.html): a Luenberger observer and a steady-state Kalman filter for linear systems. No ready-made EKF was found in the pages checked.

### D-024: Which lidar to use, now that an RPLIDAR S3 and a Livox Mid-360 are available
- **Date:** 2026-12-16; updated 2026-12-17 and 2026-12-30
- **Status:** tentative (option A, the S3 as the main lidar; the user may change it). Proposed until 2026-12-30
- **Decision / question:** User, 2026-12-16: "i got access to a livox mid 360 and a rplidar". The RPLIDAR is an S3 (confirmed by the user). Which should the robot use, and is buying the RPLIDAR C1 (D-009) still needed? Options:
  - **A.** The S3 as the main 2D lidar; the Mid-360 kept for a later stage. One later use: a fourth position estimate from 3D lidar-inertial odometry, added to the comparison. Assistant's recommendation.
  - **B.** The Mid-360 as the only lidar. Its 3D point cloud would be flattened to a 2D scan (`pointcloud_to_laserscan`) for slam_toolbox and Nav2, and its 3D view would help obstacle detection.
  - **C.** Both on the robot at once. More weight, power and wiring; the assistant advises against it at first.
- **Context and reasoning:**
  - The plan is built around a 2D lidar (slam_toolbox, Nav2), which the S3 fits directly. The S3 runs on 5 V over USB.
  - The Mid-360 is a 3D lidar. It needs its own 9–27 V supply and an Ethernet connection.
  - The Mid-360 sees from −7° to +52°. Mounted at about 20 cm, its lowest beam reaches the floor about 1.6 m away (calculated), so it still misses low obstacles close to the robot.
  - The Mid-360 has a built-in IMU, which could replace the planned MPU-6050.
  - True 3D SLAM is a bigger, more advanced topic.
  - If either lidar is borrowed, the robot shouldn't be designed around it.
  - The user said "i can start with the livox". That was about bench testing, not a design choice.
- **Alternatives considered:** Buy the RPLIDAR C1 as planned (D-009).
- **Evidence:**
  - Livox Mid-360 spec page and User Manual v1.2.
  - The livox_ros_driver2 README lists ROS 2 Jazzy on Ubuntu 24.04.
  - Slamtec S3 development kit manual v1.0. The S3 support page lists ROS and ROS 2 packages.
  - Details and links: RESEARCH.md, "Lidars available (checked 2026-12-16)".
- **Blocked on:** whether the lidars are owned or borrowed (and for how long), and a working bench test of each. *(Both resolved on 2026-12-17; see the update.)*
- **Update 2026-12-17:**
  - **Ownership:** user: "i can keep both". The robot can be designed around either lidar.
  - **Bench tests:** both work on the Windows laptop (details in `PROJECT_STATUS.md` section 7):
    - The S3 scanned at 10.12 Hz and 32K samples/s on laptop USB power alone, after a USB-adapter driver update.
    - The Mid-360 streamed about 200,000 points/s over Ethernet from a 12 V adapter. It needed a fixed IP on the laptop and the right network adapter selected in Viewer 2, because the home Wi-Fi uses the same `192.168.1.x` range.
  - **New facts relevant to the choice:**
    - The S3 needs only one USB cable.
    - The Mid-360 needs its own 9–27 V supply and an Ethernet link.
    - The Mid-360 showed a "window dirty" warning; the unit was used in an office without much care (user-reported).
    - The Mid-360 sees a whole person in 3D, where a 2D lidar sees one slice.
  - **Status unchanged:** proposed. The assistant still recommends option A (the S3 as the main 2D lidar, the Mid-360 for a later stage). Waiting for the user's choice.
- **Update 2026-12-30:** the user asked why the "weaker" lidar should be chosen, and considered making the project 3D lidar exploration with the Mid-360. After seeing what that needs (3D SLAM software, its own power, probably an onboard computer), the user said: "then maybe we do 2d SLAM and autonomous naviagtion instead?" Option A is now the working plan (D-027), not final:
  - **S3:** the main lidar.
  - **Mid-360:** a possible later upgrade. The mount on the lid could be designed to take either lidar.
  - **Reminder:** the Mid-360 must not be connected to PoE. It's powered through its red and black wires.

### D-025: Keep bench-test evidence and helper scripts in the repository
- **Date:** 2026-12-17
- **Status:** accepted (user)
- **Decision / question:**
  - Hardware photos and bench-test screenshots go in `docs/images/<item>/`, with descriptive file names and an index (`docs/images/README.md`).
  - Before an image is added, it's checked for location metadata (EXIF GPS, XMP, IPTC) and for personal details on screen. A logged-in account's email, for example, is painted over.
  - Bench-test helper scripts go in `tools/`.
  - User, 2026-12-17: "just remove any location tracking and then organize for photos", "yes save the script", and "yes add them" (the screenshots).
- **Context and reasoning:**
  - The images are evidence for the portfolio and for later agents (D-007).
  - The 2026-12-16 diagnostic script lived only in a temporary folder and had to be rewritten on 2026-12-17. A script in `tools/` survives between sessions.
  - The repository is private now but may become public (D-020), so privacy is checked before adding, not after.
- **Alternatives considered:** Keep images out of Git (ignored, local only). Leave scripts in the agent's temporary folder.
- **Evidence:** `docs/images/README.md` (checks done on 2026-12-17); `tools/rplidar_info.ps1`.

### D-026: Repository folder layout
- **Date:** 2026-12-30
- **Status:** tentative (the user asked for the tidy-up; the exact layout is the agent's choice and waits for the user's OK)
- **Decision / question:** User: "make everything neat and tidy in the folder so its easy for people to navigate on the github". Layout applied:
  - The root holds only `README.md`, `CLAUDE.md` and the Git dotfiles, plus the folders `docs/`, `tools/` and `.claude/`.
  - `PROJECT_STATUS.md`, `PROJECT_BACKGROUND.md`, `DECISIONS.md`, `TODO.md` and `RESEARCH.md` moved from the root to `docs/`, next to `ROADMAP.md`. File names are unchanged.
  - `steps/` became `docs/guides/`.
  - New `docs/README.md` (index of the documents) and `docs/guides/agent-workflow.md` (the Claude Code and commit instructions, moved out of `README.md`).
  - Vendor installers and manuals moved into `vendor/`, which exists only on the laptop (ignored by Git).
- **Context and reasoning:**
  - The root had 7 Markdown files, so a GitHub visitor had to scroll past them to reach the README.
  - `README.md` and `CLAUDE.md` stay in the root because GitHub and Claude Code look for them there.
  - The handoff system (D-019) is unchanged apart from the paths. `check_docs.sh`, its tests, `/catchup`, `/wrap` and `CLAUDE.md` were updated to match.
  - Older session logs keep the old paths, because they are history.
- **Alternatives considered:** Keep the handoff files in the root and move only `RESEARCH.md` and `steps/` (less change, but the root stays crowded).
- **Evidence:** the test suite and `check_docs.sh`, run after the move on 2026-12-30.

### D-027: Working plan: 2D SLAM and frontier exploration on a two-wheel, 3D-printed robot
- **Date:** 2026-12-30
- **Status:** tentative (user: "yes save this plan in the project docs but i mighj t chyange later wre will see nnothing final")
- **Decision / question:** What is being built first? The current plan:
  - **Lidar:** the owned RPLIDAR S3 (D-024). No RPLIDAR C1 purchase (D-009).
  - **Software:** 2D SLAM, Nav2 navigation, and self-written frontier exploration on the 2D map (D-011, D-014).
  - **Drive:** two wheels plus a caster (D-002).
  - **Body:** a 3D-printed shell with the electronics inside (D-016).
  - **Controller:** the Pico W the user already owns (D-010), and the kit's accelerometer module as the IMU if it turns out to be an MPU-6050.
  - **Computer:** the laptop over USB at first. An onboard computer comes later, if at all (D-022).
  - **Later upgrade:** the Livox Mid-360 and 3D SLAM, which could be compared with the 2D result on the same robot.
- **Context and reasoning:** It's the simplest route to a robot that maps and drives itself, it uses mostly owned parts, and frontier exploration works on a 2D map. Estimated remaining cost for the first cable-connected version: about $140–175 (`docs/ROADMAP.md`).
- **Alternatives considered:**
  - **3D lidar exploration with the Mid-360 as the main lidar.** Looks feasible: FAST-LIO2 has a ROS 2 Jazzy version with a Mid-360 profile (RESEARCH.md, "3D lidar exploration option"). It would flatten the 3D map to 2D for navigation. Set aside for now as slower and harder to start with, not rejected.
  - **4-wheel mecanum** (D-002): no wheels to buy, but four encoders and more tuning.
- **Evidence:** Both lidars' bench tests (2026-12-17). Web checks on 2026-12-30 (RESEARCH.md). Nothing in this plan has been built or simulated.
- **Next:** check the back of one motor for an encoder or shaft stub, then measure (`docs/TODO.md`). *(No longer needed; see the update.)*
- **Update 2027-01-01:** parts chosen and ordered (D-028). Changes to the plan: new motors with encoders, an onboard Raspberry Pi 4 from the start instead of a USB cable to the laptop (D-030), and the garage as the test area. The plan as a whole stays tentative.

### D-028: Parts for the first robot
- **Date:** 2027-01-01
- **Status:** accepted (the user bought them)
- **Decision / question:** Which parts to buy? Bought, from the user's screenshots and messages:
  - 2× SatcOp 12 V encoder gear motor kits, 130 RPM, each with a 65 mm wheel, coupling and bracket
  - PlusRoc 1-inch ball casters (4-pack, one needed)
  - TalentCell 12 V 6000 mAh battery with charger
  - PlusRoc 12 V to 5 V 3 A USB-C converter
  - KOLACEN inline fuse holders with 5 A fuses
  - Raspberry Pi 4, 1 GB

  Details and prices: `PROJECT_STATUS.md` section 4. About $168 before tax.
- **Context and reasoning:**
  - 130 RPM with 65 mm wheels gives about 0.44 m/s at most (calculated). Mapping needs about 0.2–0.3 m/s. A 500 RPM version was rejected as too fast and too weak.
  - Shipping decided the store. RobotShop wanted $30–34 and Hiwonder $25 for small orders.
  - The ready-made battery replaces the planned LiPo, balance charger and voltage alarm.
  - The Pi cost about twice its list price, but it arrives on 2027-01-03, and the cheaper stores were sold out or not much cheaper with shipping. User: "i think im good with 70 its fine".
- **Alternatives considered:** Yahboom 520 motors and driver from RobotShop (about $73 with shipping). Hiwonder 520 motors. Add-on encoders for the old motors. Ready-made Arduino car kits (no encoders seen, weak motors). Ender 3 steppers (D-004). Notes in RESEARCH.md, "Parts search".
- **Evidence:** The user's screenshots and statements. Nothing has arrived or been tested. The motors' ratio, encoder counts, torque and stall current are unknown.

### D-029: Motor control with the owned Pico W and one L298N
- **Date:** 2027-01-01
- **Status:** accepted (user: "ok id say we go with the pico and l298n")
- **Decision / question:** Which board drives the motors and holds their speed steady? The owned Pico W reads the encoders and runs our own speed PID. One owned L298N powers both motors.
- **Context and reasoning:**
  - It costs nothing and can be tested before the new motors arrive.
  - The L298N suits DC motors. Its weak points are a drop of about 2 V, about 2 A per channel, and no useful current limit, so the firmware must stop a stuck motor.
  - The MicroPython bench test is a first check only. The language for the final firmware isn't decided.
- **Alternatives considered:**
  - Yahboom 4-channel driver (about $20): reads encoders and runs PID by itself. The assistant's first choice, and the **backup** if the bench test fails.
  - Maker-ESP32: same work as the Pico route, but it has to be bought.
  - Yahboom Robot Expansion Board V4.0: adds an IMU, but its speed control seems made for Yahboom's own robots.
  - Relay modules and the IRF520 modules: can't do both directions and smooth speed.
- **Evidence:** Reasoning and product pages. The bench test hasn't been run on hardware.

### D-030: Onboard Raspberry Pi 4 passes data; the laptop does the heavy work
- **Date:** 2027-01-01
- **Status:** accepted (the user bought the Pi; the split of work is the assistant's proposal and is untested)
- **Decision / question:** How does the robot run without a cable? A Raspberry Pi 4 (1 GB) on the robot reads the S3 and talks to the Pico over USB. It sends the data over Wi-Fi to the laptop, which runs SLAM, navigation and exploration.
- **Context and reasoning:**
  - Replaces D-022 (start tethered, buy a Pi 5 last).
  - 1 GB should be enough to pass data along, with Ubuntu Server (no desktop). Running everything on the robot would need 4 GB or more.
  - If the Wi-Fi drops, the motors must stop.
  - Garage Wi-Fi strength is unknown. A hotspot from the laptop is the fallback.
- **Alternatives considered:** USB cable to the laptop (the previous plan). Raspberry Pi 3 (slower, needs a different power plug). Pi 5.
- **Evidence:** Reasoning only.

### D-031: Kai Nakamura's projects are inspiration only
- **Date:** 2027-01-01
- **Status:** accepted (user)
- **Decision / question:** User: "we dont need to use his code at all. but he can be a source of inspiration". No code from his repositories is copied into this project, and he gets credit as an inspiration.
- **Context and reasoning:** The exploration node and firmware are meant to be self-written (D-007, D-014).
- **Alternatives considered:** Building on his ROS 2 Jazzy repository, which is MIT-licensed.
- **Evidence:** User statement. Link in RESEARCH.md, "Parts search".

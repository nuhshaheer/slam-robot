# Session 2026-10-26: planning and research

**Date:** 2026-10-26 (continued 2026-10-27)
**Session ID:** 9e708631-c6fd-4c94-8bde-4105391d9fe3
**Agent:** Claude Code (Opus 5.5) in VS Code on Windows
**Log status:** final. Written retroactively on 2026-10-29 from the conversation record of the same Claude session, which continued into the 2026-10-29 GitHub setup. No Git repository existed during this session.

## Starting state and objective
The project folder held one file, `README.md`, written by the user before this session (its earlier history is unknown). Its content at the start, verbatim:

```text
# Mecanum SLAM Navigation Robot

## Goal
Get the robot to map my room and navigate it on its own.

## What this project is about
A four-wheel mecanum-drive robot that builds a map of a room with LIDAR SLAM and then navigates it with ROS 2 (slam_toolbox + Nav2). The main measured result compares raw wheel odometry against EKF-fused localization. Mecanum odometry is bad, so the improvement from sensor fusion is large and easy to show.

## Hardware

### Have
- 4× 12V 200RPM gearmotors (1:24, 0.5A, 6mm D-shaft)
- 4× mecanum wheels
- 4× L298N motor drivers
- Arduino
- Breadboard

### To buy
| Item | Est. cost |
|---|---|
| RPLIDAR C1 | ~$100 |
| Encoders | ~$50 |
| MPU-6050 IMU | ~$5 |
| Raspberry Pi Pico 2 W ×2–3 | ~$15 |
| 3S LiPo + buck converter | ~$35 |
| Raspberry Pi 5 (later, for untethered operation) | ~$80 |

Start with the laptop running ROS 2. Add the Pi 5 later to run untethered.

## Build order
1. CAD and 3D-print the chassis
2. Mount the drivetrain
3. Pico firmware: PIO quadrature decoding, PWM, velocity PID
4. Serial bridge to ROS 2
5. URDF and TF tree
6. Odometry calibration
7. LIDAR integration
8. slam_toolbox (mapping)
9. Nav2 (navigation)
10. robot_localization EKF (sensor fusion)

## Result / deliverable
Dead-reckoning drift over a 10 m closed loop vs. EKF-fused localization error, both measured against a tape-marked ground truth.

## First action
Pull a motor and check it for a rear shaft stub. That decides whether encoders are a ~$50 fix or a ~$120 one.
```

Objective: answer the user's questions about the plan, review every step, research similar projects, and avoid buying parts that won't be used.

## Work completed
In conversation order:
1. **Two-wheel balancing question** (user: can a PID-balanced 2-wheel robot carry the lidar?). Explained that PID was already planned (per-wheel speed PID), and that a self-balancing robot is feasible but is a different robot. Recommended not combining it with this build (D-003).
2. **Plain-language explanation of the whole plan** (user was confused by the README).
3. **Ender 3 motors question.** First suggested its stepper motors could replace encoders (D-004). Withdrawn later the same day in favor of DC motors + encoders + PID, keeping the printer (D-006).
4. **Explained "raw wheel odometry vs. EKF-fused localization"** and compared mecanum with 2-wheel differential drive. First recommended 2WD for simplicity. After the user said it's a portfolio and learning project for job prospects, recommended mecanum on a hard floor and 2WD on carpet (D-002 history). The user had edited the README's description line to "...mecanum-drive robot or we can do different wheels...".
5. **Web research** on similar projects and prices (linorobot2, a linorobot2 fork wiki, lidarbot, Articulated Robotics, Automatic Addison, LGDXRobot2, a mecanum-on-carpet preprint, an encoder vs. EKF thesis, Pi 5 and lidar prices). Wrote `RESEARCH.md` and rewrote `README.md` with a reviewed plan:
   - a staged buying list that added the missing LiPo charger and safety parts
   - 1 Pico instead of 2–3
   - simulate first
   - EKF before SLAM
   - a three-way measurement
6. **RBE 3002 inspiration** (pasted by the user): Kai Nakamura's portfolio page, then the "Autonomous Pathfinding Robot" write-up, then (2026-10-27) Team 15's final report as a PDF. Added autonomous frontier exploration, a mission-manager state machine, demo phases and lessons (D-014).
7. **Laptop check** (2026-10-27, read-only PowerShell query): Lenovo 83LY, i9-14900HX, 32 GB RAM, RTX 5070 Laptop GPU, 1 TB SSD with 296 GB free, UEFI + GPT, Fast Startup on, encryption query code 0.
8. **Wrote the laptop setup guide** (Ubuntu 24.04 dual boot, ROS 2 Jazzy, Nav2 TurtleBot3 simulation test, GitHub repo). Install commands were checked against the official ROS 2 docs source.
9. **2026-10-27:** the user asked to hold the Linux install and design the robot first (D-015). Wrote the robot design guide (measurements, requirements, two-deck layout, chassis options, CAD-to-simulation workflow). Moved design to Step 0 and laptop setup to Step 1. Added design references to `RESEARCH.md`.

All of this is planning and documentation. Nothing was built or tested on hardware.

## Files created or modified
- `README.md`: rewritten into the reviewed plan, then revised several times. (Replaced by the repo README on 2026-10-29; the plan moved to `docs/ROADMAP.md`.)
- `RESEARCH.md`: new; similar projects, lessons, price checks, design references.
- `steps/00-laptop-setup.md`: new; renamed to `steps/01-laptop-setup.md` on 2026-10-27.
- `steps/00-robot-design.md`: new (2026-10-27).

## Technical details
- Lidar tilt on a balancing robot: at a 30 cm mount height and 5° lean, the beam hits the floor at 0.30 / tan 5° ≈ 3.4 m (fake walls in a 2D map).
- Raspberry Pi 5 needs 5 V 5 A, or its USB ports are limited to 600 mA total (it would power the lidar over USB).
- Pi 5 price after the April 2026 increase: 4 GB about $110, 8 GB about $175 (README estimate was ~$80).
- RPLIDAR C1: about $80 (Waveshare) to $99 (Yahboom). LD19 is $104–141 in the US.
- linorobot2 supports Pico 2 W, mecanum and 2WD, MPU-6050, L298-style drivers and RPLIDAR C1 (Jazzy and Lyrical).
- Mecanum on loop-pile carpet: start-up PWM 30–35 vs. 15–20 on hard floor, and direction-dependent turning (preprint, not peer-reviewed).

## Commands and configuration changes
- Laptop check (PowerShell, read-only): `Get-CimInstance` for computer system, processor, video controller, logical disks; `Get-Disk`; the `System.Volume.BitLockerProtection` property; the `HiberbootEnabled` registry value.
- `Move-Item steps\00-laptop-setup.md steps\01-laptop-setup.md` (2026-10-27).
- No configuration changes on the laptop.

## Tests and results
No code existed, so nothing was tested. The laptop query results are in Work completed, item 7.

## Hardware experiments and measurements
None. The motor, wheel and room measurements are still to be done by the user.

## Bugs and troubleshooting
- docs.ros.org returned a bot-protection page to the web fetcher. The ROS 2 install commands were taken from the documentation source on GitHub (`ros2/ros2_documentation`, jazzy branch) instead.
- docs.nav2.org pages returned 404 to the fetcher. The Nav2 Jazzy install steps came from search results quoting the official Getting Started page.
- Twice, a write to `README.md` failed because the file had changed on disk (user edits). It was re-read and the user's change kept.

## Failed approaches
- Steppers as drive motors (D-004): withdrawn. They give up the closed-loop learning goal and would take the printer out of service.
- The early "use 2WD for simplicity" recommendation was revised once the portfolio goal was known (D-002). Neither recommendation was accepted by the user.

## Decisions
D-002 (reopened), D-003, D-004, D-005, D-006, D-007, D-008, D-009, D-010, D-011, D-012, D-013, D-014, D-015, D-016, D-022. All are recorded in `DECISIONS.md`. Most are proposed or tentative. The user accepted D-007, D-008 and D-015.

## Open questions and blockers
- Floor type (carpet or hard)?
- Motor rear shaft stub?
- Wheel and motor dimensions?
- Ender 3 variant and filament?
- Dual boot or Linux only?

## Remaining work
Fill in the measurement tables in `steps/00-robot-design.md`, decide the drive configuration, then design and CAD.

## Recommended next task
Measure the motors, wheels and room (design guide section 1), including the floor type and the rear-shaft check.

## Commit
None. No Git repository existed during this session. These files first enter Git with the initial commit prepared on 2026-10-29.

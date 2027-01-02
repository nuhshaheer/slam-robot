# Slam Robot

A small mobile robot that maps a room with a lidar (SLAM) and then navigates it on its own, using ROS 2. It's a portfolio and learning project.

The headline result will be a measured comparison of how well the robot knows its position, checked against tape marks on the floor:
1. **Wheel odometry** alone
2. **Sensor fusion** (EKF: wheels + gyro)
3. **Lidar SLAM**

<img src="docs/images/livox-mid360/mid360-viewer2-room.png" alt="3D point cloud of a room from the Livox Mid-360 bench test" width="560">

*A room seen by the Livox Mid-360 lidar during its bench test, 2026-12-17. [More photos and screenshots](docs/images/README.md)*

## Current status
**Planning and design stage, with the first parts ordered (2027-01-01).** No robot has been built and no robot software exists yet.

| Area | State |
|---|---|
| Lidars | RPLIDAR S3 (2D) and Livox Mid-360 (3D) both bench-tested on Windows |
| Working plan (not final) | 2D mapping and self-driven exploration with the S3, on two wheels plus a caster, in a 3D-printed shell. A Raspberry Pi on the robot sends data to a laptop. The Mid-360 is a possible later upgrade |
| Motor control | Bench-test script written; not yet run on hardware |
| Chassis, wiring, firmware, ROS 2 | Not started |

Full details: [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md). What's next: [docs/TODO.md](docs/TODO.md).

## Where to find things

| I want to... | Go to |
|---|---|
| See what exists and works right now | [Project status](docs/PROJECT_STATUS.md) |
| See the build plan and buying plan | [Roadmap](docs/ROADMAP.md) |
| See what's being worked on next | [To-do list](docs/TODO.md) |
| Know why something was chosen | [Decisions](docs/DECISIONS.md) |
| Read the goals, requirements and constraints | [Project background](docs/PROJECT_BACKGROUND.md) |
| See similar projects and sources | [Research](docs/RESEARCH.md) |
| Follow a step-by-step guide | [Robot design](docs/guides/00-robot-design.md), [laptop setup](docs/guides/01-laptop-setup.md) |
| Look at hardware photos and test screenshots | [Images](docs/images/README.md) |
| Read what happened in each work session | [Session logs](docs/sessions/SESSION_LOG.md) |

## Folder layout
```
slam-robot/
├── README.md       You are here
├── CLAUDE.md       Rules for AI agents working on this repo
├── docs/           All project documents (start with docs/README.md)
│   ├── guides/     Step-by-step guides
│   ├── images/     Hardware photos and bench-test screenshots
│   └── sessions/   One log per work session
├── tools/          Bench-test helper scripts
└── .claude/        Claude Code commands, helper scripts and safety rules
```

## Hardware and software
- **Owned:** the two lidars, a Raspberry Pi Pico W starter kit, 4× L298N motor drivers, 4× 12 V 200 RPM DC gearmotors, 4× mecanum wheels, 2× IRF520 MOSFET driver modules, an Arduino, a breadboard, and Bambu Lab P1S and Creality Ender 3 printers. Only the lidars have been tested so far.
- **Ordered, not arrived:** two 12 V encoder motor kits with wheels, ball casters, a 12 V battery, a 5 V converter, fuses, and a Raspberry Pi 4.
- **Software planned:** Ubuntu + ROS 2 (slam_toolbox, Nav2, robot_localization), Gazebo for simulation, Onshape for CAD.

There's no robot code to run yet. What can be run today:
- [tools/rplidar_info.ps1](tools/rplidar_info.ps1): read-only RPLIDAR info and health check for Windows. Instructions are at the top of the file.
- [tools/pico_motor_test.py](tools/pico_motor_test.py): spins one motor with a Pico W and an L298N. Not yet run on hardware. Wiring is at the top of the file.
- The tests for the repo's own helper scripts: see [Working with Claude Code](docs/guides/agent-workflow.md).

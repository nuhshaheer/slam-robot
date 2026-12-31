# Roadmap: Slam Robot (proposed build plan)

**Status: Planned.** Nothing below is built yet. This is the proposed plan (D-011, D-014, D-015). What actually exists is in `PROJECT_STATUS.md`.
**Working plan (D-027, tentative; the user said "nothing final"):** 2D SLAM and frontier exploration with the owned RPLIDAR S3, two wheels plus a caster, a 3D-printed shell, the owned Pico W, and the laptop connected by USB at first. The Livox Mid-360 and 3D SLAM are a possible later upgrade.
**The drive configuration isn't final** (D-002). Steps marked *(mecanum only)* or *(2WD only)* apply only if that layout is chosen.

Get a rough version of each step working end to end before polishing it. Both RBE 3002 write-ups (`RESEARCH.md`) say fitting the pieces together was the hardest part.

## The measured result (deliverable)
How well does the robot know where it is, and how much does combining sensors help? Three estimates are compared against tape marks on the floor:
1. **Wheel odometry:** position from counting wheel turns only.
2. **EKF fusion:** wheel counts + IMU gyro, combined by robot_localization.
3. **SLAM:** position corrected by the lidar against the map.

**Demo phases** (modeled on WPI's RBE 3002 final project, D-014):
1. Explore an unknown room, know when the map is complete, and save it.
2. Drive back to the start without hitting anything.
3. Drive to a goal someone else picks at random.

**What to publish:**
- Results table: end-point error for each method over repeated laps
- Mission results: time to a complete map, goal success rate, collisions
- Path plots, PID step-response plots, an architecture diagram
- Video of all three phases
- Short explainers with code snippets for the parts written from scratch
- The GitHub repo

## Buy in stages (D-008)
Buy each item only when its step comes up. Prices are estimates from October 2026; check before buying.

| Step | Item | Est. cost | Notes |
|---|---|---|---|
| Done | 12 V DC adapter (2 A or more) + 5.5 × 2.1 mm barrel-to-screw-terminal adapter | — | The user had both on 2026-12-17 and used them for the Mid-360 bench test (rating not reported). Also useful for later bench tests |
| Later, optional | Canned air + lens tissue or lens cloth | not price-checked | To clean the Mid-360's optical window (warning `0x1040002`, 2026-12-17), when that lidar is used again |
| 0 | 2 encoders, or 2 motors with encoders built in | ~$25 or ~$60 | Depends on the back of the owned motors (D-005). Double this for a 4-wheel layout |
| 0 | *(2WD only)* 2 rubber wheels + caster | ~$15 | Or print them |
| 3 | PETG filament (if none on hand), M3 standoffs and screws | ~$15, filament not price-checked | 3D-printed shell (D-016). The fallback is plywood or acrylic plates, about the same cost |
| 3 | *(4-wheel layouts only)* 2 skate bearings + bolt | ~$5 | Pivoting axle so all wheels touch the floor |
| 4 | 3S LiPo battery | ~$30 | |
| 4 | LiPo balance charger | ~$30 | A LiPo can't be charged without one |
| 4 | Power switch, fuse, XT60 connectors, LiPo voltage alarm | ~$15 | Safety; over-draining a LiPo ruins it |
| With an onboard computer | 5 V buck converter rated for 5 A | ~$10–15 | Not needed while the laptop powers the Pico W and the S3 over USB |
| 4 | Capacitors (220–470 µF), wire, terminals | ~$10 | |
| 8 | MPU-6050 IMU | ~$5 | Only if the Pico kit's accelerometer module isn't one |
| Last, optional | Raspberry Pi 5 + microSD + active cooler | ~$130+ (4 GB); the 8 GB board alone is $175–190 | Only to run without the laptop (D-022). An Intel N150 mini PC is the alternative |

Rough total for the first cable-connected version: **$140–175** (two wheels, two encoders, battery parts; filament not included).
**Already owned:** RPLIDAR S3, Pico W, gearmotors, L298N boards, 3D printer.
**Not buying in this plan:** the RPLIDAR C1, a Pico 2, new motor drivers (the owned L298Ns work), stepper drivers, a magnetometer, extra Picos, depth cameras.

## Build order

### 0. Design the robot (free)
- Measure the motors, wheels, room and printer.
- Decide the drive configuration (D-002) and the encoder approach (D-005).
- Pick the layout (tentative: a 3D-printed shell, D-016):
  - battery low and centered, electronics inside
  - lidar on the lid as the highest point, as low as practical
  - a lid that unscrews, a battery door, USB and switch openings, vents near the L298N
  - check the size against the printer bed before drawing the shell
  - *(4-wheel layouts only)* a pivoting axle
- Model it in Onshape and export a URDF with onshape-to-robot.
- Guide: [guides/00-robot-design.md](guides/00-robot-design.md)
- Done when: the guide's checklist is complete and the URDF is exported.

### 1. Set up the laptop (free)
- Ubuntu 24.04 + ROS 2 Jazzy (D-013), and a clone of the GitHub repo.
- Guide: [guides/01-laptop-setup.md](guides/01-laptop-setup.md)
- Done when: Nav2's TurtleBot3 simulation drives itself to a goal you click.

### 2. Simulate first (free)
- Load the URDF in Gazebo with slam_toolbox and Nav2. Use linorobot2's simulation (mecanum or 2WD) or Automatic Addison's tutorials as references.
- Give the simulation its own `ROS_DOMAIN_ID`, separate from the real robot's (Team 15 lesson).
- The exploration node (Step 12) can be written and tested here too.
- Done when: the simulated robot maps a simulated room and drives itself to a goal.

### 3. Build the chassis
- Print one motor mount first as a fit test. Then print the base and lid (PETG for the motor mounts) and assemble. With the plate design instead: cut the plates and print the brackets.
- Done when: the frame sits with every wheel on your floor, and the battery slides in and out.

### 4. Mount the drivetrain and wire it
- *(mecanum only)* Wheels must go on so the rollers form an X seen from above, or it can't strafe.
- Each L298N drives 2 motors. Remove the ENA/ENB jumpers so the Pico can control speed with PWM.
- Shared ground between the Pico and the drivers.
- Motors run straight off the battery. The laptop powers the Pico W and the S3 over USB at first; an onboard computer later runs off the buck converter. Capacitors on every power line.
- Power encoders at 3.3 V where possible (the Pico's pins need 3.3 V signals).
- Done when: every motor spins both ways from a simple test.

### 5. Pico firmware: encoders, PWM, PID
- Read encoders with PIO (start from pico-examples `quadrature_encoder`).
- One speed PID loop per wheel at a fixed rate (50–100 Hz). Use the measured loop time.
- Lift the wheels for first tests. Cap the top speed at about 85% so the PID has headroom.
- Measure and compensate for the motor deadzone.
- Plot step responses before and after tuning.
- Done when: each wheel holds a commanded speed and the plots look clean.

### 6. Bridge to ROS 2
- Recommended: a serial protocol plus a ros2_control hardware interface with `diff_drive_controller` (2WD) or `mecanum_drive_controller` (mecanum). Alternative: micro-ROS (D-012).
- Done when: keyboard driving works and `/odom` is published.

### 7. Odometry calibration
- Drive 2–3 m straight and fix the wheel radius. Spin 10 turns and fix the wheel spacing.
- *(mecanum only)* Strafe 2 m and fit a separate sideways scale.
- Drive a square clockwise and counter-clockwise; errors differ by direction.
- Done when: the numbers are recorded. These are the "before" numbers.

### 8. IMU + EKF
- Calibrate the MPU-6050 while still. Fuse only the gyro turn rate.
- robot_localization in 2D mode. Start from linorobot2's or lidarbot's `ekf.yaml`.
- Compare against raw odometry; a misconfigured EKF can be worse.
- Done when: the EKF beats raw odometry on the square test.

### 9. Lidar integration
- Test the S3 on the laptop under ROS 2 (`sllidar_ros2`), then mount it rigidly and check scan alignment in RViz.

### 10. Mapping (slam_toolbox), driven by hand
- Online async mode, drive slowly, save the map. Limit the lidar range to the room size (Team 15 lesson).

### 11. Navigation (Nav2)
- 2WD: the standard differential setup.
- *(mecanum only)* MPPI with the Omni motion model, and the velocity smoother's Y limits set equal to X.
- Start slow. Doorways are a known trouble spot.
- Done when: it drives itself to goals clicked in RViz.

### 12. Autonomous exploration + mission manager
- **Frontier exploration node**, written from scratch:
  1. Find frontiers on the map.
  2. Score them by size and distance.
  3. Send the best one to Nav2 as a goal.
  4. Repeat until no reachable frontiers remain, then save the map.
- Handle map and position shifts from SLAM corrections, and skip frontiers it fails to reach.
- **Mission manager:** a state machine that runs the demo phases.
- `m-explore-ros2` is a reference or fallback only.
- Stretch: your own A* planner (in C-space) as a Nav2 plugin.

### 13. Measure the result
- Record every run with `ros2 bag` (MCAP); one drive gives all three estimates.
- 10 m closed loop marked with tape: at least 5 laps clockwise and 5 counter-clockwise *(plus a strafing run, mecanum only)*.
- Measure the end-point offset with a tape measure. Report the average and spread; plot with `evo`.
- Mission runs in the room and in a rearranged cardboard-box arena: time to map, goal success, collisions.

### Later, optional: 3D upgrade with the Livox Mid-360
- Mount the Mid-360 and run 3D SLAM (FAST-LIO2 is the candidate), then compare it with the 2D result on the same robot.
- It needs its own 9–27 V power (never PoE), an Ethernet port on the computer, and a clean optical window.
- A cheap first test needs no robot: carry the lidar around the room by hand and see whether the 3D map comes out clean.
- Background: `RESEARCH.md`, "3D lidar exploration option".

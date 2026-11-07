# Research: similar projects and what to learn from them

Checked October 2026. Prices change, so confirm them before buying.
Much of this was researched while 4-wheel mecanum was the default plan. The drive configuration is now undecided (`DECISIONS.md`, D-002), so read mecanum-specific notes as conditional.

## Similar projects

| Project | What it is | What to take from it |
|---|---|---|
| [linorobot2](https://github.com/linorobot/linorobot2) + [linorobot2_hardware](https://github.com/linorobot/linorobot2_hardware) | Open-source ROS 2 robot framework. Closest match to this project. | Supports **Pico 2 W, 2WD and mecanum, MPU-6050, L298-style drivers, RPLIDAR C1**, EKF, slam_toolbox, Nav2 and Gazebo. Jazzy and Lyrical. Borrow its wiring guide, wheel-orientation guide, `ekf.yaml` and Nav2 configs. Its PID starting gains are Kp 0.6, Ki 0.8, Kd 0.5. |
| [hippo5329 linorobot2 fork wiki](https://github.com/hippo5329/linorobot2_hardware/wiki) | Has a mecanum build on a Pi 5 + Pico + LD19 lidar. | Power tips (capacitors on every line, separate IMU power, 5V encoder outputs need a level shifter). Nav2 tip for mecanum: set Y velocity limits equal to X, or it drives like a 2WD. |
| [lidarbot](https://github.com/TheNoobInventor/lidarbot) | 2WD, Pi 4, ROS 2 Jazzy, ros2_control, MPU-6050, robot_localization, slam_toolbox, Nav2. | Clean ros2_control example with a custom hardware interface. Lessons: 20-slot encoder disks were too coarse, so the author swapped motors. Use a Wi-Fi 5+ router. Record bags in MCAP format. **Shows filtered vs. unfiltered odometry but never measures it.** That's the gap this project fills. |
| Kai Nakamura: Autonomous Mapping Robot (portfolio page, pasted in chat, no link) | WPI course project (RBE 3002). Lidar SLAM with autonomous exploration. | Wrote their own **frontier exploration** (expanding wavefront frontier detection), **A\*** path planning, **pure pursuit** path following, and used Monte Carlo localization. Presentation model: video explaining each concept, plus short code snippets each with a one-line explanation, plus a source link. All software. This project adds custom hardware, firmware PID and a measured result. |
| Team 15 RBE 3002 final report (Haahr, Morris, Shin, Dec 2021; PDF shared in chat, plus a blog write-up of the same project) | Same WPI course. TurtleBot3 (360° lidar, 6-axis IMU, Dynamixel servos, Pi onboard, PC over Wi-Fi). ROS 1 with gmapping and AMCL. Nodes: frontier finder, C-space mapping, A\* planner, localization helper, and one controller (state machine) per phase. | **Phases** as acceptance tests: explore until the map is complete, return home, go to a random goal. **Frontiers:** OpenCV edge detection between known and unknown space, cleaned up with dilate/erode. Best frontier = frontier length ÷ distance, with a penalty for ones right next to the robot. **A\*:** Euclidean heuristic plus a turn penalty for straighter paths. If the start or goal is inside C-space, search outward for the nearest free cell. If the goal is unreachable, go to the closest reachable cell. **Localization helper:** before Phase 3, spin, then drive toward the most open direction until AMCL is confident (covariance below a threshold). **Problems:** lidar noise made false frontiers. Textured toolboxes confused the lidar. C-space on a 700×700 grid took up to 20 s. Running Gazebo while the real robot was on broke the robot. Stop-and-turn driving added odometry error. P-only heading control missed targets. **Their "if we had more time":** smooth arc driving, PID motion control, custom service types, less duplicated code, filtering max-range lidar readings. |
| [Articulated Robotics: Build a Mobile Robot with ROS](https://articulatedrobotics.xyz/category/build-a-mobile-robot-with-ros) | The most popular ROS 2 mobile-robot tutorial series. 2WD, Arduino with `diffdrive_arduino`, RPLIDAR, ros2_control. | Best place to learn ros2_control and the URDF/Gazebo workflow. (Couldn't load its parts list.) A fork that follows it: [AdrianCobo/my_bot](https://github.com/AdrianCobo/my_bot). |
| [Automatic Addison: mecanum in Gazebo](https://automaticaddison.com/how-to-simulate-a-mobile-robot-in-gazebo-ros-2-jazzy/) | Jazzy (and Lyrical) tutorial: mecanum robot with ros2_control in Gazebo. | Derives the mecanum wheel math step by step. Good for Step 2 (simulation). Note: the old `gazebo_planar_move` plugin doesn't work on Jazzy. |
| [LGDXRobot2](https://hackaday.io/project/205360-lgdxrobot2) | Open-source ROS 2 mecanum robot with lidar, 9-DOF IMU, Nav2. | Built a GUI tool for PID tuning and IMU calibration with live plots. A small plotting tool like that is a good portfolio extra. |
| [Mecanum robot on carpet (preprint)](https://engrxiv.org/preprint/view/7347) | Yahboom ROSMASTER X3 (commercial mecanum robot) on ROS 2 Jazzy, tested on carpet vs. hard floor. | On loop-pile carpet the motors needed ~75% more PWM to start moving, and rotation worked much better in one direction than the other. Standard Nav2 failed at a doorway. Softer TPU wheels helped. Not peer-reviewed. |
| [Encoder vs. EKF thesis](https://repositorio.comillas.edu/jspui/bitstream/11531/94419/1/TFM%20-%20Pandelet%20Duran%2c%20Ernesto.pdf) | Student project using robot_localization. | On a closed loop, encoder-only ended ~1.45 m from the start, EKF ~0.1 m. That's the size of result to expect. (It fused visual odometry, not an IMU.) |
| [Robotics at Home with Raspberry Pi Pico](https://orionrobots.co.uk/2023/03/17/robotics-at-home-book-launched.html) | Book by Danny Staple. | Covers PIO encoders and PID on the Pico in one project. Matches Step 5. |

## Lessons that changed the plan

1. **Simulate first.** linorobot2, lidarbot and Automatic Addison all have Gazebo setups. The whole software stack can be learned before buying parts.
2. **EKF before SLAM.** linorobot2 and lidarbot both run the EKF first, because SLAM and Nav2 use its output.
3. **Autonomous exploration was missing.** Without it, "maps my room on its own" really means "maps my room while I drive it." Both RBE 3002 projects show how to write it.
4. **Floor type matters for mecanum.** Carpet causes start-up deadzones and lopsided turning. Hard floors are fine.
5. **All 4 mecanum wheels must touch the floor.** A rigid 4-wheel frame lifts a wheel on uneven ground ([Chief Delphi](https://www.chiefdelphi.com/forums/showthread.php?p=1617343)).
6. **Encoder resolution matters.** Slotted optical disks are too coarse. Use hall/magnetic quadrature encoders.
7. **An EKF can make things worse if misconfigured** ([ROS Answers](https://answers.ros.org/question/324129/)). Always compare against raw odometry.
8. **Mapping is the easy part, Nav2 tuning is the hard part.** Several builders report this. Budget time for it.
9. **Nobody measures the result.** Hobby builds claim the EKF helps but don't put numbers on it. Measuring it is the differentiator.
10. **RBE 3002 is a known benchmark.** Both pasted projects come from WPI's RBE 3002 final project, done on a bought TurtleBot3. This project is a self-built version of it, plus custom hardware, firmware and a measured localization result.
11. **Integration is the hardest part** (both write-ups). Get a rough end-to-end version working early, in simulation first.
12. **Plan for position jumps.** SLAM corrections shift the robot's position mid-drive. Exploration and navigation code must tolerate it.
13. **Use the phases as the demo.** Explore and know when done, return to start, reach a random goal. It's a clear, testable script for the video and the results.
14. **Keep the simulation and the real robot apart.** Team 15 broke their robot by running Gazebo while it was on. In ROS 2, give each its own `ROS_DOMAIN_ID`.
15. **Limit the lidar's range for mapping.** Max-range readings grew Team 15's map to 700×700 cells and made C-space take 20 s. Set slam_toolbox's max laser range to fit your room. Use NumPy/OpenCV, not Python loops, for any grid processing.
16. **Their wish list is built into this plan.** PID motion control, smooth driving instead of stop-and-turn (Nav2's controllers), and a clean node design. Draw the node graph and define custom message types before coding.
17. **Let localization settle before acting.** Before Phase 3, spin and move toward open space until the position estimate is confident. Start from the same spot you mapped from.

## Robot design references

| Source | Key point |
|---|---|
| [gm0: holonomic drivetrains](https://gm0.org/en/latest/docs/common-mechanisms/drivetrains/holonomic.html) | Rollers should form an **X** seen from above (turns faster). Strafing is slower and slips more than driving forward. Ball-bearing rollers strafe better than bushings. Mecanum has less traction than normal wheels. |
| [TurtleBot3 specs](https://emanual.robotis.com/docs/en/platform/turtlebot3/features/) | Burger 138×178×192 mm, ~1 kg, 0.22 m/s. Waffle Pi 281×306×141 mm, 1.8 kg, 0.26 m/s. Climbs thresholds up to 10 mm. A size reference for a room robot. |
| [Yahboom ROSMASTER X3](https://category.yahboom.net/blogs/news/transbot-and-rosmaster-x3) ([kit listing](https://openelab.io/products/yahboom-rosmaster-x3-advanced-raspberry-pi-5-8gb)) | Commercial mecanum ROS robot: ~24×20×26.5 cm, four encoder gearmotors, aluminum chassis with suspension, 12.6V 6000mAh battery, ~1.5 h runtime. |
| Suspension: [Chief Delphi](https://www.chiefdelphi.com/forums/showthread.php?p=1617343), [RobotShop thread](https://community.robotshop.com/forum/t/how-to-fix-suspension-problems-mecanum-bot/11989), [Roboflock](https://roboflock-documentation.readthedocs.io/en/latest/construction_docs/design_overview.html), [Sawppy rocker joints](https://docs.ncnynl.com/en/sawppy/Print%20Suspension%20Rocker%20Joints/) | A rigid 4-wheel frame lifts a wheel on uneven floors. A center pivot makes one axle act like a single point, so all 4 stay down. Some builders prefer independent springs. Roboflock and Sawppy show printed pivot hardware. |
| PLA vs. PETG: [Duet3D forum](https://forum.duet3d.com/post/46116), [Chief Delphi](https://www.chiefdelphi.com/t/pla-vs-petg/522335) | PLA softens around 60 °C and bends over time near warm motors. PETG is tougher but a bit more flexible. Forum reports, not lab data. |
| Lidar blind spots: [Hackaday log](https://hackaday.io/project/161085/log/153243), [eufy on mirrors](https://service.eufy.com/article-description/The-Working-Mechanism-of-eufy-Laser-Robot-Vacuum-Cleaner-and-Its-Interaction-Issues-With-Mirrors), [OpenELAB](https://openelab.com/blogs/learn/what-can-lidar-not-detect-blind-spots-sensor-fusion-guide) | A 2D lidar sees one horizontal slice. Anything below it (shoes, cables, chair bases) is invisible. Mirrors and glass look like open space. Matte black objects can vanish. |
| Nav2 footprint: [setup guide](https://docs.nav2.org/setup_guides/footprint/setup_footprint.html), [tuning guide](https://docs.nav2.org/tuning/index.html) | Use `robot_radius` for a round robot and the true polygon `footprint` otherwise. A polygon lets it plan through tighter spaces. |
| [onshape-to-robot](https://onshape-to-robot.readthedocs.io/en/v1.0.9/index.html), [The Construct tutorial](https://theconstruct.ai/?p=40837) | Exports an Onshape assembly to URDF. Joints come from mate connectors named `dof_...`. Connects the CAD straight to the simulation. |

## Price checks

| Item | Found | Source |
|---|---|---|
| RPLIDAR C1 | ~$80 (Waveshare), $99 (Yahboom) | [Waveshare](https://www.waveshare.com/rplidar-c1.htm), [Yahboom](https://category.yahboom.net/collections/j-lidar/products/rplidar_slamtec) |
| LD19 lidar (alternative) | $104–141 in the US, so not cheaper. Keep the C1 | [RobotShop](https://www.robotshop.com/products/hiwonder-ld19-d500-lidar-developer-kit-360-dtof-laser-scanner-supports-ros1-2-raspberry-pi-jetson-nano) |
| Raspberry Pi 5 | 4GB ~$110, 8GB ~$175 after the April 2026 increase (was $60 / $80) | [Liliputing](https://liliputing.com/?p=198888), [Gigazine](https://www.gigazine.net/gsc_news/en/20260402-raspberry-pi-price-increases) |
| Pi 5 power | Needs 5V 5A, or USB ports are limited to 600 mA (the lidar runs on USB) | [Raspberry Pi whitepaper](https://pip-assets.raspberrypi.com/categories/685-app-notes-guides-whitepapers/documents/RP-009856-WP-1-USB%20Power%20delivery%20on%20Raspberry%20Pi%205.pdf) |

## Drake (pydrake), checked 2026-11-05
Looked into because the user wants to learn Drake (D-023). Nothing installed or tried yet.
- **What it is:** a C++ robotics toolbox from MIT and Toyota Research Institute, used mostly from Python (pydrake). It's not a separate language. Tagline: "model-based design and verification for robotics". Strong at dynamics modeling, control design (for example LQR), trajectory optimization, contact simulation and manipulation. No SLAM or navigation stack.
- **Platforms:** pip install on Ubuntu 24.04 x86_64 (Python 3.12; 3.13–3.14 via pip) and macOS arm64. Windows isn't listed, so this laptop needs WSL2 (an unofficial community route) or the planned Ubuntu install. [Drake installation](https://drake.mit.edu/installation.html)
- **ROS 2 bridge:** `drake-ros` is experimental. Its listed configurations are Humble (Ubuntu 22.04) and Rolling, not Jazzy. [drake-ros](https://github.com/RobotLocomotion/drake-ros)
- **Mobile robots:** no official differential-drive example found. A Stack Overflow answer points to the PR2 example, which models the base as x, y and rotation joints. [Stack Overflow archive](https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/62052183/differential-drive-robot-simulation-in-drake)
- **Estimation:** `pydrake.systems.estimators` has a Luenberger observer and a steady-state Kalman filter for linear systems. No ready-made EKF was found in the pages checked. [pydrake.systems.estimators](https://drake.mit.edu/pydrake/pydrake.systems.estimators.html)
- **Reinforcement learning:** `pydrake.gym` (experimental) wraps a Drake simulation as a Gymnasium environment for Stable-Baselines3, with cart-pole and box flip-up examples. [pydrake.gym](https://drake.mit.edu/pydrake/pydrake.gym.html), [drake-gym examples](https://github.com/ggould-tri/drake-gym), [Robotic Manipulation: environments](https://manipulation.mit.edu/environments.html)
- **Drake vs. MuJoCo for RL:** no head-to-head benchmark found. Reviews name MuJoCo the leading RL simulator and find it faster; Drake is positioned for model-based control and accurate contact. [arXiv 2103.04616](https://arxiv.org/pdf/2103.04616), [arXiv 2407.08590](https://arxiv.org/abs/2407.08590v2)
- **Learning material:** Russ Tedrake's free MIT course notes, *Underactuated Robotics* (underactuated.mit.edu) and *Robotic Manipulation* (manipulation.mit.edu), both use Drake.

## Other references
- `mecanum_drive_controller` in ros2_controllers (Jazzy): [docs.ros.org](https://docs.ros.org/en/jazzy/p/mecanum_drive_controller/__PACKAGE.html)
- PIO quadrature decoding on the Pico: [MicroPython forum thread](https://forum.micropython.org/viewtopic.php?p=66659), [PicoEncoder library](https://reference.arduino.cc/reference/en/libraries/picoencoder)
- Mecanum slip on straight paths and sideways drift: [Robotics Stack Exchange](https://answers.ros.org/question/409782/), [ROS Answers](https://answers.ros.org/question/275168/)

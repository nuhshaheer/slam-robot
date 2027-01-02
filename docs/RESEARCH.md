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

## Lidars available (checked 2026-12-16)
These facts were gathered when the user got access to these two lidars (D-024). Both were bench-tested on the Windows laptop on 2026-12-17. Results are in `PROJECT_STATUS.md` section 7; corrections from those tests are marked "(2026-12-17 test)" below. The user's local copies of the vendor PDFs are in `vendor/` and ignored by Git.

### Livox Mid-360 (3D lidar)
Sources:
- [spec page](https://www.livoxtech.com/mid-360/specs) and [downloads page](https://www.livoxtech.com/mid-360/downloads)
- Mid-360 User Manual v1.2 (2024) and Livox Viewer 2 User Manual v1.2, from the local copies
- [User Manual v1.0 (2023)](https://terra-1-g.djicdn.com/65c028cd298f4669a7f0e40e50ba1131/Mid360/Livox_Mid-360_User_Manual_EN.pdf)

Facts:
- **Sensor:**
  - Field of view 360° × 59° (−7° to +52°).
  - Range 40 m at 10% reflectivity and 70 m at 80% (at 100 klx); minimum range 0.1 m.
  - 265 g, 65 × 65 × 60 mm, IP67, −20 to 55 °C.
  - Built-in ICM40609 IMU (3-axis accelerometer and gyro), 200 Hz by default.
  - Point rate 200,000 points/s (manual's spec table). Viewer 2 showed 20,064 points per 100 ms frame (2026-12-17 test).
- **Power:** 9–27 V DC, 12 V recommended.
  - 6.5 W when working.
  - At startup: 18 W for about 8 s below 35 °C (9 W above 35 °C).
  - Up to 14 W in self-heating mode at −20 to 0 °C, for at most 10 minutes.
  - Raise the supply voltage if using a long extension cable, but never exceed 27 V.
- **Connector:** an M12 aviation connector. The "1-to-3 splitter cable" is sold separately and "can only be used for testing and debugging". It breaks out into:
  - a power cable with bare wires: **red = +, black = −**
  - an RJ-45 Ethernet cable
  - a function cable (GPS/PPS time sync; not required)

  The manual warns: "DO NOT connect any PoE device to the RJ-45 network connector."
- **Network:** UDP over 100BASE-TX, with PTPv2 or GPS time sync.
  - The lidar has a static IP by default: `192.168.1.1XX`, where XX is the last two digits of its serial number.
  - Set the computer to a static `192.168.1.50` with subnet mask `255.255.255.0` (Mid-360 manual). The generic Viewer 2 manual (2022) says `192.168.1.2`; use the Mid-360 manual's value.
  - Connect directly to the computer the first time.
  - (2026-12-17 test) This unit is at `192.168.1.199` (serial `47MCNB70032799`). It starts sending point data to `192.168.1.50` as soon as it's powered. The link runs at 100 Mbps and carried about 2.9 MB/s.
  - (2026-12-17 test) If the computer's Wi-Fi is also on `192.168.1.x`, Windows prefers Wi-Fi for that range. In Viewer 2, setting "Adapter" to `192.168.1.50` was enough.
- **Windows software:** Livox Viewer 2, distributed as a zip; run `LivoxViewer2.exe`.
  - Its manual lists Windows 10 64-bit and Ubuntu 18.04. Windows 11 isn't listed. (2026-12-17 test) Viewer 2.3.0 works on this Windows 11 laptop. The CPU must support AVX2.
  - It plays back `lvx2` and `csv` recordings without a lidar.
  - Firmware upgrades are under Tools. The upgrade screen lists the device type, status and serial number; the manual doesn't say where the current firmware version is shown.
  - The manual says to disable the firewall. (2026-12-17 test) Allowing Viewer 2 at the Windows prompt for Public networks was enough; the firewall stayed on. A direct cable with no gateway is an "Unidentified network", which Windows treats as Public.
  - "Adapter" in the toolbar picks the computer's network address to use; after changing IP settings, use its Refresh option. Once the right adapter was set, Viewer 2 connected and started capturing by itself (2026-12-17 test).
- **Firmware:** the latest on the downloads page is `LIVOX_MID360_FW_v13.18.0244` (2025-04-11). Check the installed version in Viewer 2 first. (2026-12-17) Not read yet.
- **Maintenance (User Manual):** the only routine maintenance is cleaning the optical window. Blow it off with compressed or canned air first, and don't wipe a dusty window directly. Then use a clean, dry lens tissue, and a little isopropyl alcohol only if needed. (2026-12-17 test) Viewer 2 reported warning `0x1040002`, "The window is dirty, which will influence the reliability of point cloud, please clean the window".
- **ROS 2 (later, on Ubuntu):** build [Livox-SDK2](https://github.com/Livox-SDK/Livox-SDK2) first, then [livox_ros_driver2](https://github.com/Livox-SDK/livox_ros_driver2).
  - The driver README lists Ubuntu 24.04 with ROS 2 Jazzy (`./build.sh jazzy`).
  - An August 2025 talk ([slides](https://www.docswell.com/s/dandelion1124/K9MLQV-2025-08-15-154452)) reported problems with the official driver and pointed to a community fork with a `jazzy` branch. Not checked.
  - The older `Livox-SDK` and `livox_ros_driver` (v1) are for older Livox models, not the Mid-360.
- **For this robot:**
  - slam_toolbox and Nav2 need a 2D scan; `pointcloud_to_laserscan` can make one from the 3D point cloud.
  - Mounted at about 20 cm, the lowest beam (−7°) reaches the floor about 1.6 m away (calculated). So it doesn't solve the problem of low obstacles near the robot.

### RPLIDAR S3 (2D lidar, development kit)
Sources:
- [S3 development kit user manual v1.0](https://wiki.slamtec.com/download/attachments/83066883/SLAMTEC_rplidarkit_usermanual_S3_v1.0_en.pdf?api=v2) (official)
- listings: [Core Electronics](https://core-electronics.com.au/rplidar-s3-40m-range-2d-point-cloud-map-32khz-sampling-01125-angular-resolution-80000-lux-light-resistance-ip65-high-safety-for-human-eye.html), [rcdrone](https://rcdrone.top/products/slamtec-rplidar-s3-lidar), [Seeed](https://www.seeedstudio.com/RPLiDAR-S3M1-p-5753.html)

Facts:
- **Sensor** (listings and datasheet summaries): 40 m range radius, 32,000 samples per second, 10 Hz (600 rpm) typical scan rate, IP65.
- **Kit:** the S3 (with a built-in PWM motor driver), a USB adapter, a Micro-USB cable, and a power cable. The power cable is a USB-DC cord that feeds extra power to the adapter.
- **Power:** one 5 V DC supply (4.9–5.2 V) feeds both the scan core and the motor.
  - Current figures from listings: 400 mA (Core Electronics); 450 mA running and 1200 mA at startup (rcdrone).
  - The official manual refers to the datasheet for these figures; the datasheet hasn't been read.
  - 1.2 A is more than a laptop USB port usually supplies, so connect the extra power cord. (2026-12-17 test) Not needed on this laptop: the S3 scanned at 10.12 Hz and 32K samples/s on one laptop USB port, without the cord.
- **USB adapter:** CP2102 USB-UART chip, 1M baud (kit manual). (2026-12-17 test) This adapter's chip reports itself as a **CP2102N** (USB `VID_10C4&PID_EA60`). Pin labels on the lidar side: PWM, GND, TX, RX, 5V; the other end has the Micro-USB port and a DC socket for the extra power cord.
  - **Driver:** (2026-12-17 test) Windows 11 installed Silicon Labs driver **4.40.1.0 from 2007** by itself (COM4). With it, opening the port at 1,000,000 baud failed ("The parameter is incorrect"), opening at 256,000 baud froze, and RoboStudio froze on connect. The current **CP210x Universal Windows Driver** from silabs.com (11.6.0.420, dated 2026-08-13; port then COM6) fixed all of it. The silabs.com driver page blocks automated fetches (HTTP 403), so open it in a browser.
- **Windows software:** Slamtec RoboStudio and its Lidars plugin. The GUI demo is Windows-only and requires a login.
  - Download it from [slamtec.com/en/robostudio](https://www.slamtec.com/en/robostudio) (Windows 2.1.1 listed). The Slamtec wiki "Overseas Help Center" page lists only old builds (1.7.5 and 1.8.1).
  - After connecting, the lidar doesn't spin until you press Start Scan.
  - Pre-heat for 2 minutes or more for the best accuracy.
  - Use it between −10 and 50 °C.
- **ROS 2 (later):** Slamtec's S3 support page links ROS and ROS 2 packages ("RPLIDAR SDK is required"). The roadmap's Step 9 names `sllidar_ros2`.
- **Protocol, for a check without the GUI:** every request is `A5 <cmd>`.
  - STOP: `A5 25`, no reply.
  - GET_INFO: `A5 50`. The reply is a 7-byte descriptor starting `A5 5A`, then 20 bytes: model, firmware minor, firmware major, hardware revision, and a 16-byte serial number.
  - GET_HEALTH: `A5 52`. The reply is the descriptor, then a status byte (0 good, 1 warning, 2 error) and a 2-byte error code.

  This comes from general knowledge of the RPLIDAR protocol; Slamtec's Protocol document hasn't been read. (2026-12-17 test) It works on this S3 at 1,000,000 baud. Reply: `A5 5A 14 00 00 00 04 81 02 01 12 …`, which decodes to model `0x81`, firmware 1.02, hardware revision 18; health `A5 5A 03 00 00 00 06 00 00 00` (good). Implemented in `tools/rplidar_info.ps1`.
  - Model `0x81` read as series 8 → "S3", sub-model 1 → "M1" matches RoboStudio's "S3M1" and the label "S3M1-R2". The decoding rule is from memory of Slamtec's SDK and wasn't checked against its source.

## 3D lidar exploration option (checked 2026-12-30)
Looked up when the user considered making the project 3D lidar exploration with the Mid-360 (D-027). Set aside for now. These notes come from search summaries; the pages weren't read in full.
- **FAST-LIO2** estimates position and builds a 3D map from a lidar plus its IMU. The original is for ROS 1.
  - [Intel's guide](https://docs.openedgeplatform.intel.com/dev/edge-ai-suites/robotics-ai-suite/software_references/humanoid/sample_pipelines/fast_lio2_demo.html) has a ROS 2 version said to be validated on Humble and Jazzy, with a Mid-360 profile.
  - [FAST_LIO_ROS2](https://github.com/Ericsii/FAST_LIO_ROS2) is a community version.
- **Speed on a Raspberry Pi 5: unknown.** No figures found. One [ROS 2 version](https://github.com/rohrschacht/FAST_LIO_SLAM_ros2) lists the Pi 4B (8 GB) as supported, without timings. A [blog](https://www.cnblogs.com/agrifmixture/p/19323683) reports it running on an Orange Pi 5 Max.
- **Approach considered:** a ground robot can choose frontiers on a 2D map flattened from the 3D data, then drive with Nav2, while still building a 3D map. Nothing found covers this exact combination with a Mid-360. The [OctoMap frontier planner paper](https://arxiv.org/pdf/2011.02182) covers full 3D frontiers.
- **S3 vs. Mid-360 in one flat slice (rough estimate):** in 0.1 s the S3 puts about 3,200 points in its slice. The Mid-360 spreads about 20,000 over 59°, so about 340 per 1° of height, assuming an even spread.
- **Found, not read:** [Room-Mapping Robot: Comparing Frontier, RL and LLM Exploration](https://arxiv.org/pdf/2612.08579). The title is close to this project.

## Onboard computer prices (checked 2026-12-30)
| Option | Price | Notes |
|---|---|---|
| Raspberry Pi 5, 8 GB | $175–190 | [PiShop](https://www.pishop.us/product/raspberry-pi-5-8gb/) $175, [SparkFun](https://www.sparkfun.com/raspberry-pi-5-8gb.html) $180, Amazon $189.99 ([price tracker](https://pricehistory.app/p/raspberry-pi-5-8gb-R9cc6ow8)). Board only |
| Intel N150 mini PC | $280–380 | From $279 ([minipc.sh](https://minipc.sh/processors/intel-n150)); $379.95 with 16 GB RAM and a 512 GB SSD ([ameriDroid](https://ameridroid.com/products/ameridroid-intel-n100-mini-pc-16gb-ram-512gb-ssd)). Check the input voltage before buying for a robot |
| Jetson Orin Nano Super | $399 list | [NVIDIA FAQ](https://developer.nvidia.com/embedded/faq). Third-party kits cost more. Its graphics chip mainly helps with cameras and AI, not with the planned software |

## Pico W starter kit (2026-12-30)
- The user's kit has a Pico W and an accelerometer module that looks like a GY-521 (MPU-6050). The maker is probably Freenove. Neither the exact kit nor the chip is confirmed.
- [linorobot2_hardware](https://www.github.com/linorobot/linorobot2_hardware) supports the Pico and Pico 2 (with PIO encoders) and the MPU-6050. It doesn't support Wi-Fi to the microcontroller. The [hippo5329 fork wiki](https://github.com/hippo5329/linorobot2_hardware/wiki) calls its Pico W code experimental and untested. So plan on USB, and test it.
- A [GY-521 lesson from a similar Pico W kit](https://ultimate-starter-kit-for-pico-w.readthedocs.io/en/latest/2.Python_Tutorial/5.3_gy521_module.html) shows reading the module in Python.

## Parts search (checked 2027-01-01)
Prices change quickly. Amazon pages couldn't be opened, so Amazon facts come from search summaries or the user's screenshots.

**Motors with encoders**
| Option | Price | Notes |
|---|---|---|
| SatcOp / Garosa-type 65 mm wheel kit, 12 V (**bought**, 130 RPM) | $17.20 each | Kit with wheel, coupling and bracket. [Same type of kit](https://www.amazon.co.uk/Encoder-Mounting-Bracket-Magnetic-Reduction/dp/B07WP3Y5CS). A [buying guide](https://microcontrollerslab.com/best-geared-dc-motors-buying-guide/) says two-signal Hall encoder; torque and counts not listed |
| [XiaoR GEEK 25 mm, 1:45](https://www.amazon.com/XiaoR-Motor-Encoder-100RPM-Ratio/dp/B0FFMK7CLT) | not seen | Useful as a comparison: 130 RPM no-load, 6 kg·cm stall, 3 A or less stall, 11 pulses per motor turn, 4 mm D-shaft |
| [Yahboom 520, 205 RPM](https://www.robotshop.com/products/yahboom-yahboom-520-dc-gear-motor-with-encoder-205rpm156-motorbracketcouplingrubber-tire) | $11.90 each | 1:56, 8.3 kg·cm stall, 4 A stall, 6 mm D-shaft. $30–34 shipping at RobotShop |
| [Hiwonder 520](https://www.hiwonder.com/products/hall-encoder-dc-geared-motor) | $19.99 for two | 1:60, 170 RPM, 3.2 A stall. $25 shipping; no wheels or brackets |
| [DFRobot FIT0186](https://www.dfrobot.com/product-634.html) | $16.50 each | 7 A stall, too much for small drivers |

**Motor driver boards**
- [Yahboom 4-channel driver](https://www.robotshop.com/products/yahboom-4-channel-encoder-motor-drive-module-separate-module), $19: reads encoders and runs PID itself, 4 A per motor, USB serial or I2C. One person's [ROS 2 bridge for it](https://dev.to/shaifurcodes/building-a-ros-2-hardware-bridge-for-yahboom-520-motor-drivers-without-serial-conflicts-cmb). This is the backup (D-029).
- [Maker-ESP32](https://github.com/nulllaborg/maker-esp32) and its [Pro version](https://github.com/nulllaborg/maker-esp32-pro) (encoder pins): ESP32 plus motor driver, 6–16 V. You write the PID.
- Yahboom Robot Expansion Board: built-in IMU and Pi power. [OrbiBot](https://github.com/jewel-nath/orbibot) uses the V3.0 with a Pi 5, ROS 2 Jazzy, lidar SLAM and Nav2, after replacing its firmware. Close to this project and worth reading.

**Ender 3 parts (D-004, dropped)**
- Steppers: sellers list about 0.4 N·m and 0.8–1 A. They need current-limiting drivers such as the TMC2209. Without encoders, skipped steps go unnoticed.
- The mainboard has stepper drivers built in and could take movement commands over USB. The listings found say 24 V input. No example of driving a robot this way was found, so smoothness is unknown.

**Raspberry Pi 4, 1 GB:** list price $35. PiShop and Adafruit were sold out; SparkFun listed $45; CanaKit came to $60 with shipping (user-reported); Amazon $71.49 (bought).

**Kai Nakamura's [slam_robot](https://github.com/KaiNakamura/slam_robot)** (MIT): ROS 2 Jazzy, slam_toolbox and Nav2 on a simulated TurtleBot3. Read, not run. Inspiration only (D-031).

## Other references
- `mecanum_drive_controller` in ros2_controllers (Jazzy): [docs.ros.org](https://docs.ros.org/en/jazzy/p/mecanum_drive_controller/__PACKAGE.html)
- PIO quadrature decoding on the Pico: [MicroPython forum thread](https://forum.micropython.org/viewtopic.php?p=66659), [PicoEncoder library](https://reference.arduino.cc/reference/en/libraries/picoencoder)
- Mecanum slip on straight paths and sideways drift: [Robotics Stack Exchange](https://answers.ros.org/question/409782/), [ROS Answers](https://answers.ros.org/question/275168/)

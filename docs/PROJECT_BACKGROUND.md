# Project background: Slam Robot

Durable context that future agents should not have to rediscover. Current state lives in `PROJECT_STATUS.md`; decisions and their status in `DECISIONS.md`; detailed research and sources in `RESEARCH.md`.

## 1. Motivation and purpose
- **Portfolio and learning project.** The user wants to improve their engineering knowledge and their chances of getting a job (D-007). They are learning robotics, ROS and Git, and prefer plain-language, step-by-step explanations.
- **Goal:** get a robot to map the user's room and navigate it on its own (D-001).

## 2. Requirements

### Confirmed (stated by the user)
| Requirement | Source |
|---|---|
| Map the user's room and navigate it on its own | Original README (D-001) |
| Measured localization result against tape-marked ground truth (originally: raw wheel odometry vs. EKF fusion) | Original README (D-001) |
| Portfolio quality: shows real engineering and learning | 2026-10-26 (D-007) |
| Don't buy parts that won't be used; buy in stages | 2026-10-26 (D-008) |
| Design the robot before setting up the computer | 2026-10-27 (D-015) |
| Project name "Slam Robot"; GitHub repo `slam-robot` | 2026-10-29 (D-017) |
| Agents never push to GitHub; the user pushes manually | 2026-10-29 (D-018) |
| Drive configuration stays undecided until the user confirms it. Parts for two wheels plus a caster are ordered | 2026-10-29 (D-002), 2027-01-01 (D-028) |
| The working plan is saved but not final; any part may change | 2026-12-30 (D-027) |
| The robot runs in the user's garage | 2027-01-01 |
| Target date January 15, 2027, but "not really a hard deadline" | 2027-01-01 |
| The robot should run without a cable to the laptop | 2027-01-01 (D-030) |
| Kai Nakamura's work is inspiration only; none of his code is used | 2027-01-01 (D-031) |

### Ideas under consideration (not confirmed)
- **The working plan (D-027, tentative):** 2D SLAM and frontier exploration with the RPLIDAR S3, two wheels plus a caster, a 3D-printed shell, the owned Pico W, and an onboard Raspberry Pi 4.
- Autonomous frontier exploration so mapping needs no human driver (D-014, part of the working plan).
- Exploring with the Mid-360 and 3D SLAM instead of 2D. The user described this version on 2026-12-30, then leaned back to 2D. A possible later upgrade.
- RBE 3002-style demo phases: explore until the map is complete, return home, reach a random goal (D-014).
- A three-way localization comparison: odometry vs. EKF vs. SLAM (D-011).
- Simulating in Gazebo before buying hardware (D-011).
- A separate PID project later (user, 2027-01-01). A two-wheel self-balancing robot is one idea (D-003).
- Learning Drake (pydrake), either inside this project (motor model and PID tuning) or in a separate project (D-023). The user also has a separate reinforcement-learning project outside this repo; its details are unknown. A sibling folder named `3 - RL in Isaac Lab` (seen 2026-12-16) suggests it uses NVIDIA Isaac Lab; not confirmed by the user.
- Using the owned Livox Mid-360 3D lidar, either later (for example a fourth position estimate from lidar-inertial odometry) or as the only lidar (D-024).

## 3. Constraints
- **Owned hardware** (user-reported, not yet measured):
  - 4× 12 V 200 RPM DC gearmotors (1:24, 0.5 A, 6 mm D-shaft), now only for bench tests
  - 4× mecanum wheels
  - 4× L298N driver boards
  - 2× IRF520 MOSFET driver modules (one-direction on/off or PWM switches; can't reverse a motor; added 2026-11-08)
  - an Arduino (model unknown)
  - a breadboard
  - a Raspberry Pi Pico W starter kit, probably Freenove (added 2026-12-30): Pico W, an accelerometer module that looks like an MPU-6050 (label not checked), and small electronics. The useful parts are listed in `PROJECT_STATUS.md` section 4
  - a Bambu Lab P1S printer, used for the robot's parts (2027-01-01), and an unused Creality Ender 3
  - a microSD card, and M3 screws and nuts (2027-01-01)
  - an RPLIDAR S3 2D lidar with its Slamtec USB adapter (available since 2026-12-16; the user can keep it, 2026-12-17). The kit's extra USB-DC power cord isn't on hand.
  - a Livox Mid-360 3D lidar with a splitter cable (bare red/black power wires + Ethernet) (same dates). It was used in an office before and "not taken care of the best" (user-reported).
  - a 12 V DC adapter and a barrel-to-screw-terminal adapter for bench tests (2026-12-17; rating not reported)

  Both lidars passed a bench test on 2026-12-17. The working plan uses the S3 (D-024, tentative).
- **Ordered 2027-01-01** (D-028): two 130 RPM encoder motor kits, ball casters, battery, converter, fuses and a Raspberry Pi 4 (1 GB). Details in `PROJECT_STATUS.md` section 4.
- **Printer bed:** about 256 × 256 mm on the P1S (general knowledge, not measured). This limits one-piece printed frames.
- **Budget:** buy only what each step needs (D-008). The first order came to about $168 before tax.
- **Development computer:** one Windows 11 laptop (section 7). Nav2 and slam_toolbox target Ubuntu, so Linux is planned (D-013).
- **Environment:** the user's garage, a hard floor (2027-01-01). Its size, floor cracks and Wi-Fi strength are unknown. The original goal says "room"; the garage is where the robot will be tested.

## 4. Hardware options and trade-offs

### Drive configuration (D-002, not final; the working plan uses 2-wheel differential + caster)
| Option | Pros | Cons |
|---|---|---|
| 4-wheel mecanum | Owned; moves sideways; distinctive demo; large odometry error makes the EKF gain easy to show | More complex; poor on carpet (start-up deadzone, direction-dependent turning); all 4 wheels must stay on the floor (may need a pivoting axle); fewer tutorials |
| 2-wheel differential + caster | Simplest; most ROS tutorials and examples; good on carpet; uses 2 owned motors | Needs regular wheels (~$10–15 or printed) and a caster; smaller odometry error |
| 4-wheel skid steer | Uses all 4 motors; sturdy | Wheels scrub when turning; odometry for turns is poor |
| Two-wheel self-balancing | Impressive control project | A different robot; the lidar tilts as it rocks; risky for the lidar; doesn't serve the mapping goal (D-003) |

### Other parts (candidates, see `RESEARCH.md` for sources and prices)
- **Motors:** two new 12 V 130 RPM gear motors with built-in encoders (D-028), with a speed PID per wheel on the Pico (D-029). The Ender 3 steppers were considered twice and dropped (D-004).
- **Encoders:** built into the new motors (D-005).
- **Lidar:** the RPLIDAR C1, ~$80–100, was the purchase candidate (D-009); LD19 was not cheaper in the US. The user now owns an RPLIDAR S3 (2D, 40 m range, USB-powered) and a Livox Mid-360 (3D, 9–27 V, Ethernet); both work (bench-tested 2026-12-17). Either makes the purchase unnecessary (D-024). Specs and sources: `RESEARCH.md`, "Lidars available".
- **Microcontroller:** the owned Raspberry Pi Pico W (D-029), or a Pico 2 / 2 W if it turns out too slow. The PIO hardware on all of them reads quadrature encoders. The owned Arduino is for bench tests.
- **Motor drivers:** one owned L298N is the choice (D-029), with a Yahboom 4-channel encoder driver (about $20) as the backup. The L298N drops about 2 V, which lowers top speed; that's acceptable indoors. A newer driver isn't needed. The 2 owned IRF520 MOSFET modules can't replace them: each switches one direction only, so it can't reverse a drive motor.
- **IMU:** MPU-6050 (~$5, or the one that is probably in the Pico kit). Fuse only its gyro turn rate; skip the magnetometer indoors. The Mid-360 has a built-in IMU (ICM40609, 200 Hz), which could replace it only if the Mid-360 goes on the robot.
- **Power:** TalentCell 12 V 6000 mAh pack with its own charger and switch, 5 A fuses, and a 12 V to 5 V 3 A USB-C converter for the Pi (D-028). This replaced the planned LiPo set.
- **Onboard computer:** a Raspberry Pi 4 (1 GB) that passes data to the laptop (D-030). To run everything on the robot later: a Raspberry Pi 5 costs about $110 for 4 GB or $175–190 for 8 GB, and needs a real 5 V 5 A supply. An Intel N150 mini PC or a Jetson are the alternatives (`RESEARCH.md`, "Onboard computer prices"). It processes data; the battery powers everything.
- **Body:** a 3D-printed shell is the current idea (D-016). Check its size against the P1S bed once the parts are measured.

## 5. Software direction (tentative)
ROS 2 (Jazzy on Ubuntu 24.04 proposed) with:
- slam_toolbox (mapping)
- Nav2 (navigation)
- robot_localization (EKF)
- ros2_control, or micro-ROS, to reach the microcontroller (D-012)
- Gazebo for simulation
- CAD in Onshape, exported to URDF with onshape-to-robot (D-016)

The full proposed plan is in `docs/ROADMAP.md`.

## 6. Research, references and inspiration
- `RESEARCH.md`: similar projects, lessons, design references and price checks, with sources.
  - **linorobot2:** the closest open-source match. It supports Pico 2 W, mecanum and 2WD, MPU-6050, L298-style drivers, RPLIDAR C1, EKF, slam_toolbox and Nav2.
  - **lidarbot:** a clean ros2_control example. It never quantified its EKF gain.
- **Inspiration from WPI RBE 3002** (shared by the user):
  - Kai Nakamura's "Autonomous Mapping Robot" portfolio page: frontier exploration, A*, pure pursuit.
  - Team 15's final report (Haahr, Morris, Shin, Dec 2021). The user shared the PDF in chat; it isn't stored in the repo. It covers frontier finding with OpenCV, A* in C-space, a localization helper, and state-machine controllers. Their lessons are summarized in `RESEARCH.md`.
- Step guides:
  - `docs/guides/00-robot-design.md`: measurements, requirements, layout options
  - `docs/guides/01-laptop-setup.md`: Ubuntu and ROS 2 install guide; commands checked against the official docs, not yet run

## 7. Development environment
- **Laptop:** Lenovo 83LY, Intel i9-14900HX, 32 GB RAM, NVIDIA RTX 5070 Laptop GPU, 1 TB SSD (296 GB free on 2026-10-27), Windows 11 Home, UEFI + GPT. Fast Startup on. Encryption query returned "not encrypted".
- **Tools (2026-10-29):** Git 2.54.0.windows.1 (`core.autocrlf=true`, credential manager), GitHub CLI 2.97.0 logged in as `nuhshaheer` (account renamed from `nuhshaheer-2007` before 2026-11-05), Python 3.13.9 (`python`; 3.11.0 in Git Bash on 2027-01-01) and 3.14.3 (`python3`), Claude Code 2.1.201 in VS Code, Git Bash 5.3. No jq. No Linux or ROS yet.
- **Laptop wired Ethernet:** Realtek PCIe GbE port (verified 2026-12-16). The Mid-360 plugs in directly. Since 2026-12-17 the port has the static IP `192.168.1.50` / `255.255.255.0`, with no gateway and no DNS. Wi-Fi is unaffected. The home Wi-Fi uses the same `192.168.1.x` range (see section 8).
- **Lidar tools on Windows (set up 2026-12-16 and 2026-12-17):**
  - Slamtec RoboStudio, installed. The user has a Slamtec account. Its GUI lidar demo is Windows-only.
  - Silicon Labs CP210x Universal Windows Driver 11.6.0.420, installed by the user on 2026-12-17. The S3 adapter is on COM6.
  - Livox Viewer 2.3.0 in `C:\Users\nuhbm\LivoxViewer2\LivoxViewer_2.3.0_Win64\` (outside OneDrive). Allowed through Windows Firewall on Public networks.
  - `tools/rplidar_info.ps1` in this repo: a read-only S3 info and health check.
  - Vendor downloads (installers, manuals) sit in `vendor/` and are ignored by Git.
- **Reading vendor PDFs (agents):** `pdftotext` is available in Git Bash, and `pypdf` 6.19.0 in Python. The web-fetch agent can't extract PDF text, but it saves the PDF locally, so run `pdftotext` on that file.
- **Project folder:** `C:\Users\nuhbm\OneDrive\Desktop\nuhs projects\`, to be renamed from `1 - Mecanum SLAM Robot` to `slam robot` (D-017; still pending on 2026-12-17). It is synced by OneDrive (D-021).
- **GitHub:** `https://github.com/nuhshaheer/slam-robot`, private (D-020), branch `main`. Created 2026-10-29 under the old account name `nuhshaheer-2007`; old URLs redirect.

## 8. Important discoveries and lessons learned
- The mapping goal needs autonomous exploration, or a person ends up driving the robot during mapping.
- Hobby builds claim the EKF helps but never measure it. Measuring it is the portfolio differentiator.
- A 2D lidar sees one horizontal slice. Low obstacles (chair bases, cables) are invisible, and mirrors and glass look like open space. Keep the lidar as the robot's highest point and as low as practical.
- Mecanum slips more when strafing, struggles on carpet, and needs every wheel on the floor.
- A misconfigured EKF can be worse than raw odometry. Always compare against raw odometry.
- The two RBE 3002 teams found integration the hardest part, along with noise and position jumps from SLAM corrections. Team 15 broke their robot by running the simulator while the real robot was on. Use a separate `ROS_DOMAIN_ID` for each.
- **Windows can install a driver that is far too old.** For the S3's adapter (a Silicon Labs CP2102N chip, even though the case says Slamtec), Windows installed Silicon Labs driver 4.40.1.0 from 2007. It rejected the S3's 1,000,000 baud and froze any program that opened the port, RoboStudio included. When a USB-serial device freezes software, check the driver version and date first (`Get-PnpDeviceProperty ... DEVPKEY_Device_DriverVersion`). `tools/rplidar_info.ps1` now prints it.
- **The RPLIDAR S3 ran on laptop USB power alone** (10 Hz, 32K samples/s), despite a reseller's 1.2 A startup figure. The extra power cord turned out unnecessary on this laptop.
- **Mid-360 networking:** the lidar sends its data to `192.168.1.50` as soon as it's powered, so the laptop must have that address. If the home Wi-Fi is also `192.168.1.x`, Windows prefers Wi-Fi for that range. Selecting Adapter `192.168.1.50` in Viewer 2 was enough on 2026-12-17. ROS drivers will need their host IP set the same way.
- **The Mid-360 watches its own optical window.** Warning `0x1040002` means it's dirty. Clean it with air first, then lens tissue, and isopropyl alcohol only if needed. Never wipe it while dusty (Mid-360 User Manual, Maintenance).
- **Photos sent through WhatsApp have their metadata removed** (no EXIF or GPS), which the 2026-12-17 check confirmed. Screenshots can still show personal details, such as a logged-in email.
- **PowerShell helper names can collide with built-in commands.** A script function named `Format-Hex` silently ran PowerShell's own `Format-Hex` instead, on 2026-12-17. Use names that aren't taken.
- Drake is a toolbox (C++ with Python bindings), not a language. It doesn't run natively on Windows, has no SLAM or navigation, and its ROS 2 bridge doesn't list Jazzy. It suits model-based control and optimization, not this robot's mapping pipeline (RESEARCH.md, "Drake").
- Windows path length: deeply nested folders can exceed Windows' 260-character limit. The agent test suite hit this on 2026-10-29 and fixed it with short folder names and `core.longpaths`.
- **GitHub rejects files over 100 MB.** The Livox Viewer zip is 123.8 MB. Keep vendor installers, archives and manuals out of Git (`.gitignore`, 2026-12-16).
- **The Mid-360 needs its own 9–27 V supply.** Its Ethernet cable carries data only. Plugging it into a PoE (Power over Ethernet) port can damage it (User Manual). Its startup draw (18 W for ~8 s) means a 12 V supply needs 2 A or more.
- **RPLIDAR S3 on Windows:** Windows 11 installed a CP210x driver by itself, but it was the 2007 version that froze the port; replace it with the current Silicon Labs driver (lesson above, 2026-12-17). RoboStudio 2.x's USB connect dialog has no baud-rate field (the S3 uses 1,000,000 baud). The lidar doesn't spin until software starts a scan.

- **Shipping can cost more than the parts.** RobotShop wanted $30–34 and Hiwonder $25 on orders of $30–50 (user-reported, 2027-01-01). Compare totals at checkout, not item prices.
- **Agents can't read Amazon.** Page fetches are refused, and the Chrome tool isn't allowed to open the site. Ask the user for screenshots.
- **Delivery dates in Amazon screenshots may be for Prime members only.** Look for "Join Prime".
- **An L298N is fine for DC motors but poor for stepper motors,** because it doesn't limit current.
- **"TT motor" wheels and car kits don't suit this robot:** small shafts, weak motors, and usually no encoders.
- **Check photos before explaining cables.** The TalentCell battery has a socket, so a *male* end of its splitter goes into it. The assistant first said the opposite.

## 9. History before the first recorded session
The project started with a README written by the user before 2026-10-26: a 4-wheel mecanum SLAM robot with ROS 2, a parts list, a 10-step build order, and the odometry-vs-EKF deliverable. Its content is preserved in `docs/sessions/2026-10-26-planning-and-research.md`. Nothing earlier is known.

# Project status: Slam Robot

**Last updated:** 2027-01-01 (session `2027-01-01-parts-and-motor-test`)
**Last commit:** `bfc433f` "Save tentative working plan: 2D exploration robot with S3 (D-027); add Pico W kit" (2026-12-30), pushed by the user. `origin/main` points to it (`git_sync.sh`, 2027-01-01). Earlier: `63f7b06` (2026-12-30), `8b25d5c` (2026-12-17), `e39fbfa` (2026-12-16), `a891a04` (2026-11-11), `c02ca13` (2026-11-07), `9d58fb5` (2026-10-29).

This file describes the project **as it actually exists**. For the intended design, see `docs/ROADMAP.md` and `docs/guides/`. Status words follow `CLAUDE.md`.

## 1. Overview and current goals
A small mobile robot that maps the user's room with a 2D lidar (SLAM) and navigates it on its own using ROS 2. Portfolio and learning project. Planned headline result: measured localization error of wheel odometry vs. EKF sensor fusion vs. lidar SLAM, against tape marks on the floor.

**Working plan (D-027, with parts chosen on 2027-01-01):** 2D SLAM and frontier exploration with the RPLIDAR S3, on a two-wheel robot with a caster and a 3D-printed body, driven in the user's **garage** (hard floor). A Pico W and an L298N run the motors (D-029). A Raspberry Pi 4 on the robot passes data over Wi-Fi to the laptop, which does the heavy work (D-030). The Livox Mid-360 and 3D SLAM are a possible later upgrade.

**Target date:** January 15, 2027. The user, 2027-01-01: "its not really a hard deadline".

Current goals, in order:
1. Test the Pico W, an L298N and one old motor on the bench (`tools/pico_motor_test.py`).
2. Set up the Raspberry Pi (expected Sunday 2027-01-03) and the laptop's Ubuntu + ROS 2 (D-013, needs the user's go-ahead).
3. When the new motors arrive: read their encoders, then tune the wheel-speed PID.
4. Design and print the base, then drive, map and explore.

## 2. Current development stage
**Planning and design, with the first parts ordered.**
- No robot has been built. No robot software exists. One motor bench-test script exists, not yet run on hardware (section 8).
- **Parts for the first robot were bought on 2027-01-01** (user-reported, from screenshots; section 4). None have arrived yet.
- The user also has a 12 V DC adapter and a barrel-to-screw-terminal adapter from the Mid-360 bench test (user-reported, 2026-12-17; source and rating not reported).
- Two lidars, an RPLIDAR S3 (2D) and a Livox Mid-360 (3D), are the user's to keep (user, 2026-12-17: "i can keep both"). Both were bench-tested on the Windows laptop on 2026-12-17 and work (section 7). Neither has been used with ROS yet.
- The user owns a Raspberry Pi Pico W starter kit (user-reported, 2026-12-30). Nothing in it has been tested for this project.
- The repository holds project documents, research notes and guides (`docs/`), the agent handoff tooling (`/catchup`, `/wrap`, in `.claude/`), two bench-test scripts (`tools/`), and hardware photos and screenshots (`docs/images/`). It was reorganized on 2026-12-30 (D-026).

## 3. Architecture
None built. Planned architecture:
- **Pico W + one L298N** (D-029): the Pico reads both wheel encoders, runs a speed PID loop per wheel, and must stop the motors if commands stop arriving.
- **Raspberry Pi 4 (1 GB) on the robot** (D-030): reads the S3 and talks to the Pico over USB, and passes everything to the laptop over Wi-Fi.
- **Laptop (ROS 2):** slam_toolbox (mapping), Nav2 (navigation), and a self-written frontier exploration node (D-014, tentative).
- robot_localization (EKF) fuses wheel odometry and an IMU. Planned for after the first self-driving version.
- **Drive configuration:** two wheels plus a caster. The parts are ordered, but the user hasn't formally confirmed it (D-002, tentative).

**Planned power wiring (Tentative, nothing connected yet):**
```
Battery socket <- splitter cable (male end)
splitter (other male end) -> owned barrel-to-screw-terminal adapter
    +-- 5 A fuse -> L298N 12V            (motors)
    +-- 5 A fuse -> 12 V to 5 V converter -> Pi USB-C (power)
Pi USB -> Pico W (power + commands)      Pi USB -> S3 adapter (power + data)
Shared ground: Pico GND <-> L298N GND
```
Connect the adapter before switching the battery on, because the loose cable ends are live.

## 4. Hardware
**Owned** (user-reported; nothing measured or tested yet unless the Status column says so):

| Item | Qty | Known details | Status |
|---|---|---|---|
| 12 V DC gearmotor (old) | 4 | For bench tests now; replaced as drive motors by the kits below (D-028). 200 RPM, 1:24 gearbox, 0.5 A rated, 6 mm D-shaft (user-reported). Body size, mounting, encoder rear shaft: unknown | Not measured |
| Mecanum wheel | 4 | Diameter, width, hub/bore, roller type: unknown | Not measured; use not decided |
| L298N motor driver board | 4 | Dual H-bridge; each board drives 2 motors. About 2 A per channel and a drop of about 2 V (general knowledge, not measured). **One is the chosen motor driver** (D-029) | Not tested |
| IRF520 MOSFET driver module | 2 | Model user-reported (added 2026-11-08); board make and ratings unknown. From the IRF520 datasheet (general knowledge, not tested here): a single N-channel MOSFET switch, so it turns a load on/off or PWM-dims it in **one direction only** and can't reverse a motor. It isn't a logic-level MOSFET (rated at a 10 V gate), so 3.3–5 V logic may not switch it fully on | Not tested; use not decided |
| Arduino | 1 | Model unknown | Not tested |
| Breadboard | 1 | May be the one from the kit below | |
| Raspberry Pi Pico W starter kit | 1 | From the user's photo of the parts list (2026-12-30); probably made by Freenove (its name is on the pictured LCD). Useful here: **Pico W**, an **accelerometer module** (looks like a GY-521 / MPU-6050; the board's label hasn't been checked), 3 general boards and pin headers, breadboard and jumper wires, 3 potentiometers, resistors, 2× 0.1 µF capacitors, buttons, buzzers, LEDs, and an ultrasonic sensor (probably needs a voltage divider for the Pico's 3.3 V pins). Not for driving the robot: the small motor, stepper, servo, motor driver chip, 9 V cable and breadboard power module | User-reported; not tested. Not confirmed that every part is present |
| Bambu Lab P1S 3D printer | 1 | The printer for the robot's parts (2027-01-01). Bed about 256 × 256 mm (general knowledge, not measured). Filament on hand unknown | User-reported |
| Creality Ender 3 3D printer | 1 | Unused. Variant unknown. Its stepper motors and mainboard were considered for the robot and dropped (D-004) | User-reported |
| microSD card; M3 screws and nuts | — | Card size unknown | User-reported, 2027-01-01 |
| Development laptop | 1 | Lenovo 83LY, Intel i9-14900HX, 32 GB RAM, NVIDIA RTX 5070 Laptop GPU, 1 TB SSD (296 GB free), Windows 11 Home, UEFI + GPT. Fast Startup on. Encryption query returned "not encrypted" (not confirmed in Settings). Wired Ethernet: Realtek PCIe GbE | **Verified:** specs 2026-10-27 (PowerShell system query); Ethernet port 2026-12-16 (`Get-NetAdapter -Physical`) and used at 100 Mbps with the Mid-360 on 2026-12-17 |
| RPLIDAR S3 (2D lidar) with Slamtec USB adapter and Micro-USB cable | 1 | The user can keep it (2026-12-17). Label "S3M1-R2" (user-reported); RoboStudio names it S3M1. Model ID `0x81`, firmware 1.02, hardware revision 18, serial `8A65E1F7C2E399D7C2E592F17AB14110`. The adapter's chip reports itself as a Silicon Labs **CP2102N** (USB `VID_10C4&PID_EA60`). 5 V over USB; it ran on laptop USB power alone. The kit's extra USB-DC power cord isn't on hand (the adapter's DC socket is unused). Photos: `docs/images/rplidar-s3/` | **Verified (bench, Windows), 2026-12-17:** health "good" (error 0) from `tools/rplidar_info.ps1`; RoboStudio scanned at 10.12 Hz (607 rpm), 32K samples/s (screenshot); a clear living-room outline (user-reported). Not used with ROS yet |
| Livox Mid-360 (3D lidar) with 1-to-3 splitter cable | 1 | The user can keep it (2026-12-17). Previously used in an office and "not taken care of the best" (user-reported). Serial `47MCNB70032799`; IP `192.168.1.199`. Splitter: bare red (+) and black (−) power wires and an RJ45 Ethernet plug. Official specs: 360° × 59° field of view (−7° to +52°), 40 m at 10% reflectivity / 70 m at 80%, 0.1 m minimum range, 200,000 points/s, 265 g, 65 × 65 × 60 mm, 9–27 V DC (12 V recommended), 6.5 W working and 18 W for ~8 s at startup, 100BASE-TX Ethernet (UDP), built-in IMU (ICM40609, 200 Hz), IP67. **Firmware version: not read yet** | **Verified (bench, Windows), 2026-12-17:** Ethernet link up at 100 Mbps; about 2.9 MB/s of data received; Livox Viewer 2 showed "Sampling" and a 3D point cloud of the room, about 20,000 points per 100 ms frame (screenshots in `docs/images/livox-mid360/`). **Open warning** `0x1040002` "The window is dirty" (section 9). Not used with ROS yet |
| 12 V DC adapter + barrel-to-screw-terminal adapter | 1 each | For bench-testing the Mid-360. Rating and source not reported to the agent (user-reported) | Used successfully for the Mid-360 bench test on 2026-12-17 |

**Ordered 2027-01-01, not arrived** (from the user's screenshots; details are the sellers' claims):

| Item | Qty | Known details | Price |
|---|---|---|---|
| SatcOp 12 V encoder gear motor kit, **130 RPM** | 2 | Listing photo shows one motor, a 65 mm wheel, a brass hex coupling, a bracket, a 6-wire cable with bare ends, and screws. **Unknown:** gear ratio, encoder counts, torque, stall current, wire order, shaft size. Similar kits list a 4 mm D-shaft, a 25 mm body and a two-signal Hall encoder (`RESEARCH.md`) | $17.20 each |
| PlusRoc ball casters, 1 inch, steel ball | 4 | 24 mm tall, 44 mm base, four 4 mm holes 36 mm apart (M3 screws fit), 28 lb each. One is needed | $9.49 |
| TalentCell 12 V 6000 mAh battery | 1 | 12.6–9 V, 3 A max on the 12 V output, on/off switch, 12.6 V charger, splitter cable (one female, two male ends, 5.5 × 2.1 mm) | $33.99 |
| PlusRoc 12/24 V to 5 V 3 A converter, USB-C | 1 | Powers the Pi. Lowest input voltage not checked; the battery goes down to 9 V | $8.99 (Prime price) |
| KOLACEN 18 AWG inline fuse holders | 5 | Five 5 A (tan) and five 10 A (red) blade fuses. Use the **5 A** ones | $9.99 |
| Raspberry Pi 4 Model B, 1 GB | 1 | Arrives Sunday 2027-01-03 (user-reported) | $71.49 |

Total about **$168** before tax. Delivery dates other than the Pi's weren't confirmed. Some of the dates the user saw may apply only to Prime members.

**Still to find or buy** (not confirmed on hand):
- micro-USB **data** cable for the Pico
- soldering iron or lever connectors
- PLA or PETG filament
- USB-C charger, 5 V 3 A, to set up the Pi before the battery arrives
- a way to plug the microSD card into the laptop
- optional: a switch rated 5 A or more at 12 V DC on the motor wire
- IMU for the later EKF step, only if the kit's accelerometer module isn't an MPU-6050

Not needed: the RPLIDAR C1, a Pico 2, a separate motor driver board, a LiPo battery and charger.

See `docs/ROADMAP.md` for the staged buying plan.

**Pin assignments:** bench test only, one motor on L298N channel A: Pico GP16 → ENA, GP17 → IN1, GP18 → IN2. Nothing is assigned yet for the second motor or the encoders. **Dimensions and CAD:** none yet. The S3 adapter's pin labels (PWM, GND, TX, RX, 5V) are photographed in `docs/images/rplidar-s3/`.

## 5. Software, dependencies and configuration
- **Robot software:** none.
- **Bench-test helper:** `tools/rplidar_info.ps1`, a read-only RPLIDAR info and health check for Windows PowerShell (added 2026-12-17). It finds the CP210x COM port, prints the adapter's driver version (warning on the old 4.x driver), and sends only STOP, GET_INFO and GET_HEALTH. Usage is in its header.
- **Motor bench test:** `tools/pico_motor_test.py` (added 2027-01-01), MicroPython for the Pico W. Spins one motor through an L298N forward and in reverse, at 60% power at most, for about 14 seconds. Wiring is in its header.
- **Agent tooling** (in this repo):
  - `.claude/skills/catchup/`: the `/catchup` command
  - `.claude/skills/wrap/`: the `/wrap` command and its session-log template
  - `.claude/scripts/git_sync.sh`, `check_docs.sh`, `repo_audit.sh`: helper scripts
  - `.claude/scripts/tests/test_agent_scripts.sh`: tests for the scripts and hook
  - `.claude/hooks/guard_no_push.sh` + `guard_no_push.py`: blocks agent pushes
  - `.claude/settings.json`: permission deny/ask rules and the hook registration
- **Development tools on the laptop** (checked 2026-10-29):
  - Git 2.54.0.windows.1
  - GitHub CLI 2.97.0, logged in as `nuhshaheer`. `gh api user` confirmed it on 2026-11-05, while `gh auth status` still shows the old cached name `nuhshaheer-2007`.
  - Python 3.13.9 (`python`) and 3.14.3 (`python3`). Pillow 12.1.1 is installed (seen 2026-12-17). On 2027-01-01, `python` in Git Bash reported 3.11.0 (`python3` still 3.14.3), and `pyserial` 3.5 is installed for it, which is enough to talk to the Pico over USB.
  - Claude Code 2.1.201
  - Git Bash 5.3
  - Also available (2026-12-16): `pdftotext` in Git Bash (`/mingw64/bin`) and `pypdf` 6.19.0, for reading vendor PDFs.
  - Not installed: Linux, ROS 2, Gazebo, jq, Drake.
- **Lidar tools and settings on the laptop (Windows):**
  - **Slamtec RoboStudio:** installed by the user on 2026-12-16 (installer `install_robostudio_20241123`; installed version not checked). Logged in with a Slamtec account. Works with the S3 since the driver change below.
  - **Silicon Labs CP210x driver:** the user installed the "CP210x Universal Windows Driver" on 2026-12-17: driver 11.6.0.420, dated 2026-08-13, service `silabser`. The S3's adapter now shows as "Silicon Labs CP210x USB to UART Bridge (COM6)". It replaced driver 4.40.1.0 (2007; services `slabbus` and `slabser`) that Windows had installed by itself, which froze the port (section 9).
  - **Livox Viewer 2.3.0:** unzipped by the agent on 2026-12-17 to `C:\Users\nuhbm\LivoxViewer2\LivoxViewer_2.3.0_Win64\` (outside OneDrive); run `LivoxViewer2.exe`. It runs on this Windows 11 laptop. Windows Firewall has inbound "Allow" rules for it on the Public profile (the user allowed it at the prompt). In Viewer 2, "Adapter" must be set to `192.168.1.50`.
  - **Laptop Ethernet ("Ethernet", Realtek):** set by the user on 2026-12-17 to static IPv4 `192.168.1.50` / `255.255.255.0`, with no gateway and no DNS. Wi-Fi is unaffected. To use that port for internet through a router later, switch it back to "Obtain an IP address automatically".
- **Vendor downloads:** 7 files in `vendor/` (moved there from the project root on 2026-12-30: Livox Viewer zip, three Livox PDFs, the RoboStudio app note PDF, the RoboStudio installer zip and its unpacked `.exe`). They are kept locally and ignored by Git (`.gitignore`, 2026-12-16), because the Livox zip exceeds GitHub's 100 MB file limit and the manuals belong to the vendors.
- **Git:**
  - Local repo on `main`, tracking `origin/main`.
  - Remote `origin` = `https://github.com/nuhshaheer/slam-robot` (private). The account was renamed from `nuhshaheer-2007` before 2026-11-05; the old URL redirects.
  - `.gitattributes` keeps `*.sh` and `*.py` LF.

## 6. Implemented features
- Project documentation and handoff system (this file set, session logs, `/catchup`, `/wrap`).
- `tools/rplidar_info.ps1`: RPLIDAR info and health check (bench-test helper, not robot software).
- `tools/pico_motor_test.py`: one-motor bench test (not robot software; not run on hardware yet, section 8).
- No robot features.

## 7. Verified
- **GitHub repository** exists, is private, and has the requested description: `gh repo view`, 2026-10-29 (as `nuhshaheer-2007/slam-robot`) and 2026-11-05 (as `nuhshaheer/slam-robot`).
- **Local repository connected to it:** `git ls-remote origin` and `git fetch origin` succeed (an authenticated read of a private repo), 2026-10-29.
- **Commits pushed:** after each push, `git_sync.sh` reported `up-to-date` (0 ahead, 0 behind) against GitHub:
  - `9d58fb5`, checked 2026-11-05
  - `c02ca13`, checked 2026-11-08
  - `a891a04`, checked 2026-12-16
  - `e39fbfa`, checked 2026-12-17 (`git rev-parse origin/main HEAD` gave `e39fbfa` for both)
  - `63f7b06` (and with it `8b25d5c`), checked 2026-12-30 (`git rev-parse origin/main HEAD` gave `63f7b06` for both)
  - `bfc433f`, checked 2027-01-01
- **`/catchup` as a slash command:** run by the user on 2026-11-05, 2026-11-08, 2026-12-16, 2026-12-17, 2026-12-30 and 2027-01-01. Each run synced, read the docs and ran `check_docs.sh` with 0 failures.
- **`/wrap` as a slash command:** run by the user on 2026-11-07, 2026-11-11, 2026-12-16, 2026-12-17, 2026-12-30 and 2027-01-01. It ran `repo_audit.sh`, updated the docs, wrote that session's log and index row, and passed `check_docs.sh`.
- **Helper scripts and push-guard hook:** the test suite `bash .claude/scripts/tests/test_agent_scripts.sh` gave 79 passed, 0 failed on 2026-10-29, and again on 2026-12-30 after the folder reorganization (D-026). It covers:
  - sync safety cases: behind, ahead, diverged, overlapping local edits, untracked collisions, paths with spaces, offline, empty remote
  - the doc checks
  - the secret and CRLF audit
  - push-detection cases
- **Push-guard hook active in a live Claude Code session,** 2026-10-29. A disguised push (`git -C <missing dir> push`) was blocked before it ran.
- **`/catchup` works in a fresh Claude Code session,** 2026-10-29. It was run as `claude -p "/catchup"` with edits disabled, twice. It found and ran the command, read the docs in order, gave a correct handoff summary, flagged a real discrepancy, and changed nothing.
  - In headless mode, the skill's `allowed-tools` didn't pre-approve the helper scripts, so they waited for approval. The same permission pattern works as an explicit allow rule (verified), so the fix is on the user's side (section 9).
- **Laptop hardware specs and wired Ethernet port** (section 4).
- **RPLIDAR S3 bench test (Windows, 2026-12-17). Hardware verified:**
  - With Silicon Labs driver 11.6.0.420, COM6 opened at 1,000,000 baud. The lidar answered GET_INFO and GET_HEALTH: model ID `0x81`, firmware 1.02, hardware revision 18, serial `8A65E1F7C2E399D7C2E592F17AB14110`, health good (status 0, error code 0). Raw reply: `A5 5A 14 00 00 00 04 81 02 01 12 …`.
  - RoboStudio connected as "S3M1-COM6" (same serial) and scanned at **10.12 Hz (607 rpm)** and **32K samples/s**, on laptop USB power only. Screenshot: `docs/images/rplidar-s3/s3-robostudio-scanning.png`.
  - In the living room it produced "a nice outline" (user-reported; no screenshot of that).
- **Livox Mid-360 bench test (Windows, 2026-12-17). Hardware verified:**
  - Powered from the user's 12 V adapter through the splitter (red +, black −). The laptop's Ethernet link came up at 100 Mbps (`Get-NetAdapter`).
  - The lidar answered on the cable at `192.168.1.199` (`Get-NetNeighbor`: Reachable). The laptop received about 26 MB within the first minute, then a steady **2.89 MB/s, 2,317 packets/s** (5-second sample of `Get-NetAdapterStatistics`).
  - Livox Viewer 2.3.0 (Adapter `192.168.1.50`) connected automatically and showed the Mid-360, serial `47MCNB70032799`, "Sampling", **20,064 points per 100 ms frame** (about 200,000 points/s, the rated point rate). It drew a 3D point cloud of the room, and of the user standing in view. Screenshots: `docs/images/livox-mid360/`.
  - Later in the session Viewer 2 raised warning `0x1040002`, "The window is dirty" (section 9).
- **Photos checked for location data,** 2026-12-17: the 5 S3 photos hold only a JFIF header (no EXIF, XMP or IPTC) and nothing after the end-of-image marker (Python segment check).

## 8. Implemented, unverified
- `tools/pico_motor_test.py`: **never run on a real Pico, L298N or motor.** Its logic passed a check against a simulated Pico on 2027-01-01: power stays at or below 60%, the direction only changes at zero power, both directions run, and the motor ends off even when the test is interrupted at four different points.
- `tools/rplidar_info.ps1` as saved in the repo: it parses with 0 errors (PowerShell parser), and it reported `RESULT: no-port` correctly with the lidar unplugged. The full run against the S3 succeeded with the scratch version, whose protocol code is identical. The added driver-version line and the "parameter is incorrect" hint haven't run against the S3's adapter yet; the driver-version lookup was checked on the Ethernet adapter.
- The `permissions.deny` and `ask` rules on their own: not tested separately, since the hook blocks the same commands first.
- A real fast-forward pull from GitHub: fetching from the real remote works, but no incoming commits have needed pulling yet. The fast-forward logic is verified only against local stand-in repositories.

## 9. Bugs, limitations and blockers
- **Open warning: Mid-360 window dirty** (`0x1040002`, 2026-12-17 18:07:20 in Viewer 2). The lidar reports dirt on its optical window, which lowers point-cloud reliability. The unit was used in an office without much care (user-reported). Fix, from the Mid-360 User Manual's Maintenance section:
  1. Blow the window clean with compressed or canned air first. **Don't wipe a dusty window directly.**
  2. Then wipe gently with a clean, dry lens tissue.
  3. Only if it's still dirty, use a lens tissue with a little isopropyl alcohol.

  Not cleaned yet. If the warning stays after a proper clean, check for scratches.
- **Fixed: RoboStudio froze on connect** (2026-12-16; root cause found and fixed 2026-12-17). The cause was the 2007 Silicon Labs driver 4.40.1.0 that Windows installed for the S3's CP2102N adapter. With it, opening the port at 1,000,000 baud failed ("The parameter is incorrect") and opening at 256,000 baud hung. Installing the current CP210x Universal Windows Driver (11.6.0.420) fixed it. Details in the 2026-12-17 session log.
- **Limitation: address overlap.** The home Wi-Fi uses `192.168.1.x` (the laptop had `192.168.1.189` on 2026-12-17), the same range as the Mid-360 and the laptop's Ethernet address. Selecting Adapter `192.168.1.50` in Viewer 2 was enough, and internet kept working over Wi-Fi. Windows did try to reach a few home-network addresses (`.1`, `.155`, `.206`) over the lidar cable (unreachable there). On another Wi-Fi network, or with ROS drivers later, this may need attention (for example a phone hotspot, or Wi-Fi off during tests).
- **Open (user, optional):** the Mid-360 firmware version hasn't been read. Viewer 2's main view doesn't show it; the settings (gear) panel might. Needed only before a firmware update.
- **Not final:** drive configuration. Parts for two wheels plus a caster are ordered; the user's formal confirmation is still missing (D-002).
- **Blocked:** ROS 2 work on the laptop. Needs the user's go-ahead for installing Ubuntu next to Windows (D-013; asked on 2027-01-01, not answered).
- **Blocked:** base design. Needs the new motors, wheels and caster in hand to measure.
- **Risk: new motors' wire order.** The cable has six bare wires, and the order isn't known. The wrong order can damage the encoder or the Pico. The third picture in the motor listing looks like the wiring guide; the user was asked for it. Don't connect them without it.
- **Risk: motor current.** The new motors' stall current is unknown, and the L298N handles about 2 A per channel. The battery gives 3 A at most. The firmware must cut power quickly when a wheel is stuck.
- **Limit: speed.** Estimated top speed with the L298N's voltage drop is about 0.4 m/s on a full battery and 0.26 m/s on a nearly empty one (calculated from 130 RPM and 65 mm wheels). Mapping needs about 0.2–0.3 m/s.
- **Limit: the 1 GB Pi** is meant only to pass data along. It probably can't run SLAM and navigation by itself (not tested).
- **Only one Pico W.** A wiring mistake that kills it stops motor work until it's replaced. There are four L298Ns.
- **Gap:** the 2026-12-30 folder reorganization (commit `63f7b06`) has no session log. D-026 and the commit message describe it.
- **Pending (user):** the folder rename from `1 - Mecanum SLAM Robot` to `slam robot` (D-017). Not done as of 2026-12-30: `../slam robot` doesn't exist.
- **Privacy note for going public (D-020):** two S3 photos show the laptop's Lenovo service QR sticker, which may encode its serial number. Blur it before making the repository public. The RoboStudio screenshot's account email was painted over before adding it.
- **Limitation:** the project folder is inside OneDrive. OneDrive sync can occasionally lock Git files.
- **Limitation:** the push-guard hook can block harmless shell commands that contain `git push` as code (for example a heredoc). Use the Write tool for file content.
- **Limitation:** a new top-level `.claude/skills/` folder isn't picked up by a Claude Code session that was already running. Start a new session, or run `/reload-skills`.
- **Limitation:** agents can't give themselves permissions. The helper scripts may ask for approval the first time they run. The user can approve with "don't ask again", or add the allow rules listed in the 2026-10-29 session log.

## 10. Unresolved decisions
See `DECISIONS.md`:
- **D-013** development OS (the next one needed)
- **D-002** drive configuration (tentative: two wheels plus a caster; parts ordered)
- **D-027** the working plan as a whole (tentative)
- **D-024** which lidar to use (tentative: the S3, with the Mid-360 later)
- **D-009** lidar purchase (tentative: none needed)
- **D-012** ROS 2 bridge style
- **D-014** demo phases and frontier exploration (tentative)
- **D-016** chassis design approach (tentative: 3D-printed)
- **D-020** repository visibility
- **D-023** whether and how to use Drake (pydrake) for learning
- **D-026** repository folder layout (applied, waiting for the user to confirm)

## 11. Test results and measurements
- **RPLIDAR S3** (2026-12-17, Windows, laptop USB power only):
  - Info and health: model ID `0x81`, firmware 1.02, hardware revision 18, health good, error code 0 (`tools/rplidar_info.ps1`, scratch version).
  - Scan: 10.12 Hz (607 rpm), 32K samples/s in RoboStudio. Living-room outline (user-reported).
- **Livox Mid-360** (2026-12-17, Windows, 12 V adapter):
  - Ethernet link 100 Mbps. Lidar IP `192.168.1.199`. Data 2.89 MB/s, 2,317 packets/s (5 s sample).
  - Viewer 2: 20,064 points per 100 ms frame. Warning `0x1040002` (window dirty).
  - Firmware version: not read.
- No other hardware tests or measurements. Motors, wheels, garage and printer haven't been measured. No hardware was connected on 2027-01-01.
- Agent tooling test results: section 7.

## 12. Highest-priority next steps
1. **User + Agent: bench-test the Pico W, one L298N and one old motor.** Follow the header of `tools/pico_motor_test.py`. Stop before connecting the 12 V, and have the wiring photo checked first.
2. **User:** send the motor listing's wiring picture, and confirm the items under "Still to find or buy" (section 4).
3. **User:** decide on Ubuntu next to Windows (D-013). Then follow `docs/guides/01-laptop-setup.md`.
4. **User + Agent, when the Pi arrives (2027-01-03):** install Ubuntu Server 24.04 (no desktop) and ROS 2 Jazzy on it.
5. **User + Agent, when the motors arrive:** identify the six wires, check that the encoders count, then write and tune the wheel-speed PID.
6. **User + Agent:** measure the parts, then design and print the base on the P1S.
7. **User:** rename the project folder (with VS Code closed; steps in the 2026-10-29 session log).

The Mid-360's window cleaning (section 9) can wait until that lidar is used again.

## 13. Last update
2027-01-01, session `2027-01-01-parts-and-motor-test` (Claude session `a56f453c-96be-4605-bfd3-c523e9303dee`): parts chosen and ordered (D-028 to D-031), motor bench test written. Not committed yet. Previous: 2026-12-30, session `2026-12-30-working-plan` (committed as `bfc433f`); 2026-12-30, folder reorganization (committed as `63f7b06`); 2026-12-17, session `2026-12-17-lidar-bench-tests` (committed as `8b25d5c`).

# Project status: Slam Robot

**Last updated:** 2026-12-30 (session `2026-12-30-working-plan`)
**Last commit:** `63f7b06` "Reorganize repo: move documents into docs/, rewrite README (D-026)" (2026-12-30), pushed by the user. `origin/main` points to it (`git_sync.sh` and `git rev-parse origin/main HEAD`, 2026-12-30). Earlier: `8b25d5c` (2026-12-17), `e39fbfa` (2026-12-16), `a891a04` (2026-11-11), `c02ca13` (2026-11-07), `9d58fb5` (2026-10-29).

This file describes the project **as it actually exists**. For the intended design, see `docs/ROADMAP.md` and `docs/guides/`. Status words follow `CLAUDE.md`.

## 1. Overview and current goals
A small mobile robot that maps the user's room with a 2D lidar (SLAM) and navigates it on its own using ROS 2. Portfolio and learning project. Planned headline result: measured localization error of wheel odometry vs. EKF sensor fusion vs. lidar SLAM, against tape marks on the floor.

**Working plan (Tentative, D-027; the user said "nothing final"):** 2D SLAM and frontier exploration with the RPLIDAR S3, on a two-wheel robot with a caster and a 3D-printed shell, controlled by the Pico W the user owns. The Livox Mid-360 and 3D SLAM are a possible later upgrade.

Current goals, in order:
1. Check the back of one motor to settle the encoder approach (D-005).
2. Measure the motors that will be used, the room and the printer.
3. Design the robot (`docs/guides/00-robot-design.md`).
4. Set up the development computer (Linux + ROS 2) and simulate before buying more parts.

## 2. Current development stage
**Planning and design.**
- No robot has been built. No robot software exists.
- No parts have been bought for this project. The user got a 12 V DC adapter and a barrel-to-screw-terminal adapter for the Mid-360 bench test (user-reported, 2026-12-17; source and rating not reported).
- Two lidars, an RPLIDAR S3 (2D) and a Livox Mid-360 (3D), are the user's to keep (user, 2026-12-17: "i can keep both"). Both were bench-tested on the Windows laptop on 2026-12-17 and work (section 7). Neither has been used with ROS yet.
- The user owns a Raspberry Pi Pico W starter kit (user-reported, 2026-12-30). Nothing in it has been tested for this project.
- The repository holds project documents, research notes and guides (`docs/`), the agent handoff tooling (`/catchup`, `/wrap`, in `.claude/`), one bench-test helper script (`tools/`), and hardware photos and screenshots (`docs/images/`). It was reorganized on 2026-12-30 (D-026).

## 3. Architecture
None built. Proposed architecture (**Tentative**, see `docs/ROADMAP.md`):
- A laptop running ROS 2 connects over USB to the lidar and to a microcontroller (the owned Pico W). The microcontroller runs a speed PID loop per wheel and reads the encoders and an IMU.
- The RPLIDAR S3 feeds slam_toolbox (mapping) and Nav2 (navigation) (D-024, tentative).
- A self-written frontier exploration node picks where to drive next on the 2D map (D-014, tentative).
- robot_localization (EKF) fuses wheel odometry and the IMU.
- Later, an onboard computer could replace the laptop.
- Drive configuration: **not final.** The working plan uses two wheels plus a caster (D-002, tentative).

## 4. Hardware
**Owned** (user-reported; nothing measured or tested yet unless the Status column says so):

| Item | Qty | Known details | Status |
|---|---|---|---|
| 12 V DC gearmotor | 4 | 200 RPM, 1:24 gearbox, 0.5 A rated, 6 mm D-shaft (user-reported). Body size, mounting, encoder rear shaft: unknown | Not measured |
| Mecanum wheel | 4 | Diameter, width, hub/bore, roller type: unknown | Not measured; use not decided |
| L298N motor driver board | 4 | Dual H-bridge; each board drives 2 motors | Not tested |
| IRF520 MOSFET driver module | 2 | Model user-reported (added 2026-11-08); board make and ratings unknown. From the IRF520 datasheet (general knowledge, not tested here): a single N-channel MOSFET switch, so it turns a load on/off or PWM-dims it in **one direction only** and can't reverse a motor. It isn't a logic-level MOSFET (rated at a 10 V gate), so 3.3–5 V logic may not switch it fully on | Not tested; use not decided |
| Arduino | 1 | Model unknown | Not tested |
| Breadboard | 1 | May be the one from the kit below | |
| Raspberry Pi Pico W starter kit | 1 | From the user's photo of the parts list (2026-12-30); probably made by Freenove (its name is on the pictured LCD). Useful here: **Pico W**, an **accelerometer module** (looks like a GY-521 / MPU-6050; the board's label hasn't been checked), 3 general boards and pin headers, breadboard and jumper wires, 3 potentiometers, resistors, 2× 0.1 µF capacitors, buttons, buzzers, LEDs, and an ultrasonic sensor (probably needs a voltage divider for the Pico's 3.3 V pins). Not for driving the robot: the small motor, stepper, servo, motor driver chip, 9 V cable and breadboard power module | User-reported; not tested. Not confirmed that every part is present |
| Creality Ender 3 3D printer | 1 | Variant and bed size unknown (standard Ender 3 is 220 × 220 mm). Filament on hand unknown | User-reported |
| Development laptop | 1 | Lenovo 83LY, Intel i9-14900HX, 32 GB RAM, NVIDIA RTX 5070 Laptop GPU, 1 TB SSD (296 GB free), Windows 11 Home, UEFI + GPT. Fast Startup on. Encryption query returned "not encrypted" (not confirmed in Settings). Wired Ethernet: Realtek PCIe GbE | **Verified:** specs 2026-10-27 (PowerShell system query); Ethernet port 2026-12-16 (`Get-NetAdapter -Physical`) and used at 100 Mbps with the Mid-360 on 2026-12-17 |
| RPLIDAR S3 (2D lidar) with Slamtec USB adapter and Micro-USB cable | 1 | The user can keep it (2026-12-17). Label "S3M1-R2" (user-reported); RoboStudio names it S3M1. Model ID `0x81`, firmware 1.02, hardware revision 18, serial `8A65E1F7C2E399D7C2E592F17AB14110`. The adapter's chip reports itself as a Silicon Labs **CP2102N** (USB `VID_10C4&PID_EA60`). 5 V over USB; it ran on laptop USB power alone. The kit's extra USB-DC power cord isn't on hand (the adapter's DC socket is unused). Photos: `docs/images/rplidar-s3/` | **Verified (bench, Windows), 2026-12-17:** health "good" (error 0) from `tools/rplidar_info.ps1`; RoboStudio scanned at 10.12 Hz (607 rpm), 32K samples/s (screenshot); a clear living-room outline (user-reported). Not used with ROS yet |
| Livox Mid-360 (3D lidar) with 1-to-3 splitter cable | 1 | The user can keep it (2026-12-17). Previously used in an office and "not taken care of the best" (user-reported). Serial `47MCNB70032799`; IP `192.168.1.199`. Splitter: bare red (+) and black (−) power wires and an RJ45 Ethernet plug. Official specs: 360° × 59° field of view (−7° to +52°), 40 m at 10% reflectivity / 70 m at 80%, 0.1 m minimum range, 200,000 points/s, 265 g, 65 × 65 × 60 mm, 9–27 V DC (12 V recommended), 6.5 W working and 18 W for ~8 s at startup, 100BASE-TX Ethernet (UDP), built-in IMU (ICM40609, 200 Hz), IP67. **Firmware version: not read yet** | **Verified (bench, Windows), 2026-12-17:** Ethernet link up at 100 Mbps; about 2.9 MB/s of data received; Livox Viewer 2 showed "Sampling" and a 3D point cloud of the room, about 20,000 points per 100 ms frame (screenshots in `docs/images/livox-mid360/`). **Open warning** `0x1040002` "The window is dirty" (section 9). Not used with ROS yet |
| 12 V DC adapter + barrel-to-screw-terminal adapter | 1 each | For bench-testing the Mid-360. Rating and source not reported to the agent (user-reported) | Used successfully for the Mid-360 bench test on 2026-12-17 |

**Not owned** (candidates only, nothing bought):
- Wheel encoders, or two motors with encoders built in (D-005). The user believes the owned motors have none (not checked).
- Two regular wheels and a caster, if the two-wheel layout stays (or print the wheels).
- PETG filament, if there's none on hand (unknown).
- IMU: only if the kit's accelerometer module turns out not to be an MPU-6050.
- 3S LiPo battery, balance charger, 5 V buck converter, switch and fuse.
- Optional Raspberry Pi 5.
- Optional, cheap: canned air and a lens cloth, to clean the Mid-360's optical window (section 9).

No longer on the list in the working plan (D-027): the RPLIDAR C1 and a Pico 2.

See `docs/ROADMAP.md` for the staged buying plan.

**Pin assignments, wiring, dimensions, CAD:** none yet. The S3 adapter's pin labels (PWM, GND, TX, RX, 5V) are photographed in `docs/images/rplidar-s3/`.

## 5. Software, dependencies and configuration
- **Robot software:** none.
- **Bench-test helper:** `tools/rplidar_info.ps1`, a read-only RPLIDAR info and health check for Windows PowerShell (added 2026-12-17). It finds the CP210x COM port, prints the adapter's driver version (warning on the old 4.x driver), and sends only STOP, GET_INFO and GET_HEALTH. Usage is in its header.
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
  - Python 3.13.9 (`python`) and 3.14.3 (`python3`). Pillow 12.1.1 is installed (seen 2026-12-17).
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
- **`/catchup` as a slash command:** run by the user on 2026-11-05, 2026-11-08, 2026-12-16, 2026-12-17 and 2026-12-30. Each run synced, read the docs and ran `check_docs.sh` with 0 failures.
- **`/wrap` as a slash command:** run by the user on 2026-11-07, 2026-11-11, 2026-12-16, 2026-12-17 and 2026-12-30. It ran `repo_audit.sh`, updated the docs, wrote that session's log and index row, and passed `check_docs.sh`.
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
- **Not final:** drive configuration. Two wheels plus a caster is the working plan (D-027). Needs the measurements and the user's confirmation.
- **Blocked:** encoder purchase. Needs a look at the back of one motor (D-005).
- **Blocked:** shell design. Needs the final motors' measurements. The design guide's estimate (250–280 mm across) is wider than a 220 mm printer bed, so a one-piece shell may not fit (D-016).
- **Gap:** the 2026-12-30 folder reorganization (commit `63f7b06`) has no session log. D-026 and the commit message describe it.
- **Pending (user):** the folder rename from `1 - Mecanum SLAM Robot` to `slam robot` (D-017). Not done as of 2026-12-30: `../slam robot` doesn't exist.
- **Privacy note for going public (D-020):** two S3 photos show the laptop's Lenovo service QR sticker, which may encode its serial number. Blur it before making the repository public. The RoboStudio screenshot's account email was painted over before adding it.
- **Limitation:** the project folder is inside OneDrive. OneDrive sync can occasionally lock Git files.
- **Limitation:** the push-guard hook can block harmless shell commands that contain `git push` as code (for example a heredoc). Use the Write tool for file content.
- **Limitation:** a new top-level `.claude/skills/` folder isn't picked up by a Claude Code session that was already running. Start a new session, or run `/reload-skills`.
- **Limitation:** agents can't give themselves permissions. The helper scripts may ask for approval the first time they run. The user can approve with "don't ask again", or add the allow rules listed in the 2026-10-29 session log.

## 10. Unresolved decisions
See `DECISIONS.md`:
- **D-027** the working plan as a whole (tentative)
- **D-024** which lidar to use (tentative: the S3, with the Mid-360 later)
- **D-002** drive configuration (tentative: two wheels plus a caster)
- **D-005** encoder approach
- **D-009** lidar purchase (tentative: none needed)
- **D-010** microcontroller (tentative: the owned Pico W)
- **D-012** ROS 2 bridge style
- **D-013** development OS
- **D-014** demo phases and frontier exploration (tentative)
- **D-016** chassis design approach (tentative: 3D-printed shell)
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
- No other hardware tests or measurements. Motors, wheels, room and printer haven't been measured.
- Agent tooling test results: section 7.

## 12. Highest-priority next steps
1. **User: look at the back of one motor** (or send a photo) for an encoder board or a shaft stub. This settles D-005 and what to buy.
2. **User:** measure the motor's width and length, and note the printer's bed size, the filament on hand and the floor type (`docs/guides/00-robot-design.md`, section 1).
3. **User + Agent, optional now:** check the label on the kit's accelerometer module (GY-521 or MPU-6050), then read it with the Pico W and measure its drift while still. Works on Windows and needs no other decision.
4. **User + Agent:** design the shell once the motors are settled, and print one motor mount as a fit test first.
5. Decide the development OS approach (D-013) and follow `docs/guides/01-laptop-setup.md`.
6. **User:** rename the project folder (with VS Code closed; steps in the 2026-10-29 session log).
7. **Agent, next time the S3 is plugged in:** run `tools/rplidar_info.ps1` from the repo to confirm the saved copy end to end.

The Mid-360's window cleaning (section 9) can wait until that lidar is used again.

## 13. Last update
2026-12-30, session `2026-12-30-working-plan` (Claude session `ac49f0e4-9c42-43bc-9a6d-96aae19d51a8`): working plan saved (D-027). Not committed yet. Previous: 2026-12-30, folder reorganization (committed as `63f7b06`); 2026-12-17, session `2026-12-17-lidar-bench-tests` (committed as `8b25d5c`).

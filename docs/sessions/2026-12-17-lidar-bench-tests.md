# Session 2026-12-17: Lidar bench tests (RPLIDAR S3 and Livox Mid-360)

**Date:** 2026-12-17
**Session ID:** c06515a8-f826-4012-bfd9-c267aebf5a8a
**Agent:** Claude Code (Opus 5.5) in VS Code on Windows 11
**Log status:** final. Written by `/wrap` on 2026-12-17. If `/wrap` runs again in this session on the same date, it updates this file instead of creating a new one.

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
- **Repo:** four commits, latest `e39fbfa` (2026-12-16), already on GitHub. Clean working tree. Previous log: [2026-12-16-lidar-bench-setup.md](2026-12-16-lidar-bench-setup.md).
- **Hardware state at start:**
  - RPLIDAR S3: the USB adapter was detected (COM4), but RoboStudio froze on connect. No scan yet.
  - Livox Mid-360: never powered; blocked on a 12 V supply.
  - Ownership of both: unknown.
- **Objective:** the user ran `/catchup` (no focus given). Mid-way through it, the user reported the Mid-360's 12 V plug was wired, then chose to start with the S3. Goals: finish the S3 bench test, then the Mid-360 bench test. Later the user also asked to organize the photos, with location data removed, and to keep the check script and screenshots in the repo. The session ended with `/wrap`.

## Work completed
1. **`/catchup`.** `git_sync.sh`: `up-to-date`, `WORKTREE: clean`. `check_docs.sh`: 0 failures, 0 warnings.
   - Found stale docs: `PROJECT_STATUS.md` named `a891a04` as the last commit and said the 2026-12-16 session was "Not committed yet". In fact `e39fbfa` was committed and pushed. Fixed in this `/wrap`.
2. **Mid-360 wiring question answered:** red = +, black = − (Mid-360 User Manual v1.2), plus polarity and PoE safety checks.
3. **New finding:** the laptop's Wi-Fi was on `192.168.1.189/24`, the same address range as the Mid-360. Recorded as a limitation.
4. **RPLIDAR S3 bench test: Verified (hardware, Windows).**
   - The agent rebuilt the read-only GET_INFO/GET_HEALTH check described in the 2026-12-16 log, as a PowerShell script.
   - The first run hung right after finding COM4, using no CPU (the same symptom as RoboStudio). Step markers showed:
     - at 1,000,000 baud, opening the port failed with "The parameter is incorrect"
     - at 256,000 baud, opening the port hung
   - **Root cause:** the adapter's chip reports itself as a **Silicon Labs CP2102N**, but Windows had installed Silicon Labs driver **4.40.1.0 dated 2007** (services `slabbus` + `slabser`).
   - The user installed the current **CP210x Universal Windows Driver** from silabs.com: driver 11.6.0.420, dated 2026-08-13, service `silabser`. The port moved from COM4 to COM6.
   - The check then got answers at 1,000,000 baud: model ID `0x81`, firmware 1.02, hardware revision 18, serial `8A65E1F7C2E399D7C2E592F17AB14110`, health **good** (error 0). The S3's label reads "S3M1-R2" (user-reported).
   - **RoboStudio** then connected ("S3M1-COM6", same serial) without freezing, and scanned at **10.12 Hz (607 rpm), 32K samples/s** (user's screenshot). This was on laptop USB power only; the user doesn't have the kit's extra USB-DC power cord.
   - The user moved it to the living room and got "a nice outline" (user-reported, no screenshot).
5. **Lidar ownership answered:** user: "i can keep both". Recorded in D-024.
6. **Photos organized (user request):**
   - The user had put 5 WhatsApp photos of the S3 and its adapter in the project root.
   - **Checked:** each JPEG holds only a JFIF header (no EXIF, XMP or IPTC block, so no GPS) and has nothing after the end-of-image marker. There was no location data to remove.
   - Moved to `docs/images/rplidar-s3/` with descriptive names, plus an index `docs/images/README.md`.
   - Two photos show the laptop's Lenovo service QR sticker, noted for before going public (D-020).
7. **Check script saved to the repo (user approved):** `tools/rplidar_info.ps1`.
   - Added a header (usage, results, driver note), a driver-version printout with a warning for 4.x drivers, and a hint for "The parameter is incorrect".
   - Tested: parse check, plus the no-port path with the lidar unplugged. The full run is not yet repeated with the repo copy.
8. **Livox Mid-360 bench test: Verified (hardware, Windows).**
   - The agent verified the Viewer 2 zip (89 entries, no corrupt members, no unsafe paths) and unzipped it to `C:\Users\nuhbm\LivoxViewer2\` (outside OneDrive).
   - The user set the laptop's Ethernet to static `192.168.1.50/24` with no gateway or DNS (verified), opened Viewer 2 and allowed it through the firewall (verified: inbound Allow rules, Public profile).
   - The user powered the Mid-360 from their 12 V adapter. The Ethernet link came up at 100 Mbps.
   - The lidar answered at `192.168.1.199`. Data arrived at **2.89 MB/s, 2,317 packets/s**. Internet stayed on Wi-Fi (DNS and a github.com:443 test passed).
   - Once "Adapter" was set to `192.168.1.50`, Viewer 2 connected and started capturing by itself. It showed serial `47MCNB70032799`, "Sampling", **20,064 points per 100 ms frame**, and a 3D point cloud of the room and of the user.
   - Later Viewer 2 raised warning **`0x1040002`, "The window is dirty"**. Cleaning steps were taken from the Mid-360 manual. The user said the unit "was not taken care of the best in the office".
   - Firmware version: not read.
9. **Screenshots added (user approved):** four screenshots in `docs/images/`.
   - The RoboStudio one had the logged-in account's email painted over (checked by eye).
   - None of the PNGs carries text metadata.
10. **`/wrap`:** docs updated (below).

## Files created or modified
- `tools/rplidar_info.ps1` (new): read-only RPLIDAR info and health check for Windows.
- `docs/images/README.md` (new): index of photos and screenshots, privacy-check procedure, QR-sticker note.
- `docs/images/rplidar-s3/` (new):
  - `s3-lidar-on-desk.jpeg`, `s3-adapter-pin-labels.jpeg`, `s3-adapter-5pin-connector.jpeg`, `s3-adapter-usb-end.jpeg`, `s3-adapter-dc-power-socket.jpeg`: the user's photos, moved from the project root, where they were named `WhatsApp Image 2026-12-17 at 17.38.37.jpeg` … `17.39.59.jpeg`. Bytes unchanged.
  - `s3-robostudio-scanning.png`: screenshot, email masked.
- `docs/images/livox-mid360/` (new): `mid360-viewer2-sampling.png`, `mid360-viewer2-room.png`, `mid360-viewer2-person.png` (screenshots).
- `README.md`: lidars now owned and bench-tested; documentation-map rows for `docs/images/` and `tools/`.
- `PROJECT_STATUS.md`: full rewrite for the current state (last commit `e39fbfa`, both lidars verified, driver fix, Windows lidar setup, open warning, next steps).
- `TODO.md`:
  - D-024 moved to P0 and unblocked.
  - New tasks: clean the Mid-360 window, read its firmware, run the repo script end to end, first lidar test under ROS 2, image privacy check.
  - Done entries with evidence.
- `DECISIONS.md`: D-024 update (unblocked, test facts); D-009 update note; new D-025 (accepted).
- `PROJECT_BACKGROUND.md`: lidars owned, 12 V adapter, environment (driver, Viewer 2 location, Ethernet IP), six new lessons, corrected the older S3-driver lesson.
- `RESEARCH.md`: test-based corrections in "Lidars available" (CP2102N and driver, USB power, Mid-360 networking, Viewer 2 on Windows 11, firewall, maintenance, protocol reply).
- `docs/ROADMAP.md`: 12 V adapter row marked done; new optional cleaning-supplies row; RPLIDAR C1 row updated.
- `docs/sessions/2026-12-17-lidar-bench-tests.md`: this log (new). `docs/sessions/SESSION_LOG.md`: one new row.
- **Outside the repo** (not committed):
  - the agent's scratchpad: the scratch script versions, `jpeg_meta.py`, `add_screenshots.py`, manual text extracts
  - `C:\Users\nuhbm\LivoxViewer2\` (unzipped Viewer 2)

## Technical details
**RPLIDAR S3 and its adapter:**
- USB `VID_10C4&PID_EA60`. The bus-reported description is "CP2102N USB to UART Bridge Controller".
- Old driver: two devices, "CP210x USB Composite Device" (`slabbus`, `oem205.inf`) and "CP210x USB to UART Bridge Controller (COM4)" (`slabser`, `oem206.inf`), both 4.40.1.0 dated 2007-02-21.
- New driver: one device, "Silicon Labs CP210x USB to UART Bridge (COM6)", `silabser`, `oem172.inf`, 11.6.0.420, 2026-08-13.
- Protocol at 1,000,000 baud, 8N1, DTR and RTS off: send `A5 25` (STOP), wait 100 ms, clear input, send `A5 50` (GET_INFO), read 27 bytes; then `A5 52` (GET_HEALTH), read 10 bytes.
  - GET_INFO reply: `A5 5A 14 00 00 00 04 81 02 01 12 8A 65 E1 F7 C2 E3 99 D7 C2 E5 92 F1 7A B1 41 10`
    - descriptor: `A5 5A 14 00 00 00 04`
    - model: `0x81`
    - firmware: minor `02`, major `01` → 1.02
    - hardware revision: `0x12` = 18
    - serial: the 16 bytes after that
  - GET_HEALTH reply: `A5 5A 03 00 00 00 06 00 00 00` (status 0 = good, error 0).
- No reply at 256,000 or 115,200 baud, as expected for the S3.
- Model `0x81` decoding (series 8 → S3, sub-model 1 → M1) is from memory of Slamtec's SDK. It matches RoboStudio's "S3M1" and the label.
- Adapter pin labels (photo): PWM, GND, TX, RX, 5V on the lidar side. The other end has Micro-USB and a DC socket for the optional extra-power cord.

**Livox Mid-360:**
- Laptop "Ethernet" (Realtek): static `192.168.1.50`, mask `255.255.255.0`, no gateway, no DNS. Set by the user in `ncpa.cpl` → IPv4 properties.
  - The gateway was deliberately left blank. The Viewer 2 manual suggests `192.168.1.1`, but the home Wi-Fi's gateway is also `192.168.1.1`, so a second default route could break internet.
  - The Mid-360 manual's laptop IP `192.168.1.50` was used, not the generic Viewer 2 manual's `192.168.1.2`.
- Interface metrics: Wi-Fi 30, Ethernet 35 (automatic). So `Find-NetRoute` picks Wi-Fi for `192.168.1.x`, including the lidar's address. Viewer 2's "Adapter" setting makes it use `192.168.1.50`. The lidar pushes its data to `192.168.1.50` regardless.
- Neighbors seen on the Ethernet side: `192.168.1.199` reachable, MAC `0C-9A-E6-CE-F0-3C` (the lidar). `192.168.1.1`, `.155` and `.206` were unreachable: Windows trying home-network addresses over the cable.
- The network profile of the direct cable is "Unidentified network", category Public. Viewer 2 created inbound Allow rules for `...\LivoxViewer2\Binaries\Win64\LivoxViewer2.exe` on the Public profile.
- Data: 2.89 MB/s and 2,317 packets/s in a 5 s sample (`Get-NetAdapterStatistics`). Viewer 2: 20,064 points per 100 ms frame. The manual's spec table lists 200,000 points/s.
  - The assistant's estimate from memory of the Livox packet format (96 points per packet, plus 200 Hz IMU packets) matches about 2,300 packets/s. Not checked against the protocol document.
- Viewer 2.3.0 ships Unreal Engine prerequisites at `Engine\Extras\Redist\en-us\UE4PrereqSetup_x64.exe`. They weren't needed on this laptop.
- Warning `0x1040002` at 2026-12-17 18:07:20 (Viewer 2 tooltip): "The window is dirty, which will influence the reliability of point cloud, please clean the window".
- Maintenance (User Manual v1.2): air first, and don't wipe a dusty window directly. Then a dry lens tissue, then a lens tissue with isopropyl alcohol only if needed.

**Images:**
- JPEG check: list APPn/COM segments up to the start-of-scan marker, and check for bytes after the last `FF D9`.
- PNG check: list chunks. All four had only `IHDR`, `gAMA`, `pHYs`, `sRGB`, `IDAT` and `IEND`.
- Email mask: rectangle (2200, 46)–(2560, 86) of the 2560 × 1600 screenshot, filled with the menu bar's colour (45, 45, 45), saved with Pillow 12.1.1.

## Commands and configuration changes
Run from the project root unless noted (Git Bash unless marked PowerShell):
- `git rev-parse --show-toplevel`, `git remote -v`, `head -1 CLAUDE.md`
- `bash .claude/scripts/git_sync.sh` → `RESULT: up-to-date`
- `bash .claude/scripts/check_docs.sh`: at `/catchup`, after adding images and the script, and at the end of `/wrap`
- `git log`, `git show --stat e39fbfa`, `git rev-parse origin/main HEAD`, `git status --short --ignored`, `ls -d "../slam robot"`
- PowerShell:
  - Network: `Get-NetAdapter`, `Get-NetIPAddress`, `Get-NetIPConfiguration`, `Get-NetRoute`, `Get-NetNeighbor`, `Get-NetAdapterStatistics`, `Get-NetConnectionProfile`, `Find-NetRoute`, `Get-NetIPInterface`, `Get-DnsClientServerAddress`, `Resolve-DnsName github.com`, `Test-NetConnection github.com -Port 443`
  - Devices and drivers: `Get-PnpDevice`, `Get-CimInstance Win32_PnPEntity`, `Get-PnpDeviceProperty` (driver version, date, INF, service), `Get-CimInstance Win32_PnPSignedDriver`
  - Other: `Get-WinEvent` (System log, last 10 minutes: no USB or driver events), `Get-Process`, `Get-NetFirewallApplicationFilter` / `Get-NetFirewallRule`
- `powershell -NoProfile -ExecutionPolicy Bypass -File <scratchpad>\rplidar_info.ps1`: 4 runs (see "Tests and results"). Two hung runs were stopped by task ID; the process was confirmed gone.
- The repo copy: a PowerShell parser check, then `powershell ... -File tools\rplidar_info.ps1 -Bauds 1000000` (lidar unplugged)
- `python -I` scripts in the scratchpad:
  - the JPEG segment and trailing-bytes check
  - the zip test, path check and extraction (`zipfile`)
  - the PNG chunk listing
  - `add_screenshots.py` (Pillow)
- `pdftotext -layout` on the Viewer 2 and Mid-360 manuals (output in the scratchpad)
- `mkdir -p docs/images/rplidar-s3`, then `mv -n` of the 5 photos
- `bash .claude/scripts/repo_audit.sh` (start and end of `/wrap`)
- Web: the web-fetch agent on the silabs.com driver page returned HTTP 403 for both URLs.

Configuration changes on the laptop:
- By the user:
  - installed the Silicon Labs CP210x Universal Windows Driver (11.6.0.420)
  - set the "Ethernet" adapter to static `192.168.1.50/24` (no gateway, no DNS)
  - allowed Livox Viewer 2 through Windows Firewall (Public)
  - selected Adapter `192.168.1.50` in Viewer 2
- By the agent: unzipped Livox Viewer 2.3.0 to `C:\Users\nuhbm\LivoxViewer2\`.

## Tests and results
| Test | Result |
|---|---|
| `git_sync.sh` at `/catchup` | **Tested successfully:** `up-to-date`, 0 ahead, 0 behind, `WORKTREE: clean`; HEAD = `origin/main` = `e39fbfa` |
| `check_docs.sh` at `/catchup` | 0 failures, 0 warnings (5 logs, 24 decisions, links resolve in 19 files) |
| S3 check, run 1 (old driver) | **Tested unsuccessfully:** printed `PORT: COM4`, then hung with no CPU use; stopped after more than 30 s |
| S3 check, run 2 with step markers (old driver) | **Tested unsuccessfully:** `OPEN_FAILED: 1000000 baud: The parameter is incorrect`; then hung at "256000 baud: opening port"; stopped |
| Driver properties (old) | CP2102N chip; Silicon Labs 4.40.1.0, 2007-02-21 (`slabbus`/`slabser`) |
| Driver properties (after the user's install) | 11.6.0.420, 2026-08-13, `silabser`, COM6 |
| S3 check, run 3 (new driver) | Port opened at all three speeds with no hang. A valid GET_INFO header arrived at 1M, but the script failed on its own `Format-Hex` name clash (bug fixed). No reply at 256k and 115.2k (expected) |
| S3 check, run 4 (1M only) | **Hardware verified:** model `0x81`, FW 1.02, HW 18, serial `8A65E1F7C2E399D7C2E592F17AB14110`, health good (0x0000), `RESULT: ok` |
| RoboStudio connect + scan (user) | **Hardware verified:** "S3M1-COM6", 10.12 Hz (607 rpm), 32K, status "Scanning" (screenshot). Living-room outline (user-reported) |
| JPEG metadata check (5 photos) | No EXIF/XMP/IPTC; JFIF header only; 0 bytes after end-of-image |
| `tools/rplidar_info.ps1` (repo copy) | ASCII only; PowerShell parser: 0 errors; with the lidar unplugged: `RESULT: no-port`, exit 2 (correct). Driver-lookup commands checked on the Ethernet adapter. **Not tested** against the S3 itself |
| Viewer 2 zip | 89 entries, `testzip` found no corrupt member, no unsafe paths; extracted 223 MB |
| Ethernet static IP (user) | **Verified:** `192.168.1.50/24` Manual; no gateway or DNS; default route still on Wi-Fi |
| Mid-360 power-on (user) | **Hardware verified:** Ethernet Up at 100 Mbps; address state became "Preferred"; lidar Reachable at `192.168.1.199`; about 26 MB received in the first seconds |
| Internet during the test | DNS lookup OK; github.com:443 reachable via Wi-Fi |
| Mid-360 data rate | **Hardware verified:** 2.89 MB/s, 2,317 packets/s (5 s sample) |
| Viewer 2 capture (user) | **Hardware verified:** serial `47MCNB70032799`, "Sampling", 20,064 points/frame (100 ms), 3D point cloud of the room and the user (screenshots) |
| Mid-360 warning | Warning `0x1040002`, window dirty (open) |
| PNG metadata check (4 screenshots) | No text chunks; email mask checked by eye on a zoomed crop and the full image |
| `repo_audit.sh` at the start of `/wrap` | Exit 0, `SYNC: up-to-date`. 12 candidates, all from this session. No large files, no secrets, no CRLF scripts. 7 vendor downloads ignored |
| `check_docs.sh` at the end of `/wrap` | 0 failures, 0 warnings (6 logs, 25 decisions, links resolve in 21 files) |
| `repo_audit.sh` at the end of `/wrap` | Exit 0, `SYNC: up-to-date`. 20 candidates, all this session's: 8 modified docs and 12 new files (this log, `tools/rplidar_info.ps1`, `docs/images/README.md`, 5 photos, 4 screenshots). Nothing staged. No large files, no secrets, no CRLF scripts. 7 vendor downloads ignored. "LF will be replaced by CRLF" warnings for the Markdown files are expected with `core.autocrlf=true` |
| Private-data scan of the files to commit | No match for the user's email address or the Wi-Fi network name (`grep`) |
| `test_agent_scripts.sh` | **Not run:** nothing in `.claude/scripts/` or `.claude/hooks/` changed |

## Hardware experiments and measurements
- **RPLIDAR S3** (Windows, laptop USB power, no extra power cord):
  - info: model `0x81`, firmware 1.02, hardware revision 18, health good
  - scan rate 10.12 Hz (607 rpm), 32K samples/s
  - On the desk, only nearby objects showed (the scan plane at desk height). In the living room, a clear outline (user-reported).
- **Livox Mid-360** (Windows, user's 12 V adapter, direct Ethernet):
  - link 100 Mbps; lidar IP `192.168.1.199`
  - 2.89 MB/s, 2,317 packets/s
  - 20,064 points per 100 ms frame
  - warning `0x1040002` (window dirty)
  - The 12 V adapter's rating wasn't reported to the agent.
- Nothing measured with tools (no dimensions, no currents).

## Bugs and troubleshooting
- **RoboStudio and any program froze on the S3's port: fixed.**
  - Symptoms: RoboStudio "Not Responding" (2026-12-16), and the agent's script hung at port open with no CPU use. At 1M baud, opening failed with "The parameter is incorrect". No USB disconnect or driver events.
  - Cause: a 2007 Silicon Labs driver (4.40.1.0) for a CP2102N chip.
  - Fix: the user installed the CP210x Universal Windows Driver 11.6.0.420 from silabs.com. Verified by a successful GET_INFO/GET_HEALTH and RoboStudio scan.
- **Script bug: fixed.** The helper named `Format-Hex` ran PowerShell's built-in `Format-Hex` instead of the script's function (parameter-binding error). Renamed to `ConvertTo-HexText`.
- **Mid-360 "window dirty" warning `0x1040002`: open.** The user was given the manual's cleaning steps. Not cleaned yet.
- **Address overlap (limitation, handled):** home Wi-Fi and the Mid-360 both use `192.168.1.x`. Handled by Viewer 2's Adapter setting. No internet impact was observed.

## Failed approaches
- **Using the S3 with the Windows-installed CP210x driver 4.40.1.0 (2007).** Port open fails at 1M baud and hangs at 256k, and RoboStudio freezes. Install the current Silicon Labs driver instead.
- **The first diagnostic run without step markers** hung with no output after `PORT:`, so it showed nothing. Printing a line before each serial call located the hang.
- **Fetching the silabs.com driver page with the web-fetch agent:** HTTP 403 on both URLs. Don't retry; open it in a browser.
- **A PowerShell helper named `Format-Hex`:** the built-in command took over. Use a unique name.
- **Advice to connect the S3 kit's extra USB-DC power cord:** the user doesn't have it, and it wasn't needed on this laptop.

## Decisions
- **D-024 (update, still proposed):** ownership answered ("i can keep both") and both bench tests passed, so the decision is unblocked. The assistant still recommends option A (S3 main, Mid-360 later). The user hasn't chosen.
- **D-009 (update note):** the C1 purchase is likely unnecessary; status unchanged (tentative).
- **D-025 (new, accepted by the user):** keep bench-test evidence (photos and screenshots, privacy-checked) in `docs/images/` and helper scripts in `tools/`.

## Open questions and blockers
- **D-024:** which lidar goes on the robot (user's choice).
- **Mid-360:**
  - Clean the window and recheck the warning.
  - Inspect the window for scratches and the M12 connector and cable for damage.
  - Read the firmware version (not shown in Viewer 2's main view; maybe in the settings panel).
- **12 V adapter rating:** not reported (voltage, current, polarity marking).
- **Saved `tools/rplidar_info.ps1`:** not yet run against the S3.
- **Before going public (D-020):** blur the laptop's QR sticker in two photos.
- **Still open from earlier sessions:**
  - floor type and the motor rear-shaft check (D-002, D-005)
  - folder rename (D-017; `../slam robot` still doesn't exist)
  - RL project details (D-023)

## Remaining work
- The session's objectives (S3 and Mid-360 bench tests) are done.
- Left over: Mid-360 window cleaning, its firmware version, and a full run of the repo copy of the S3 script.

## Recommended next task
Ask the user to decide **D-024** (which lidar the robot uses). Give a short summary of the options in `DECISIONS.md` and today's facts: the S3 runs on one USB cable and is 2D, matching slam_toolbox and Nav2; the Mid-360 needs 12 V plus Ethernet and gives 3D. Then continue with the Step 0 measurements in `steps/00-robot-design.md`, which unblock D-002 and D-005.
- *Verify:* D-024 records the user's choice and reason, and `TODO.md` / `PROJECT_STATUS.md` reflect it (including whether the RPLIDAR C1 purchase is dropped).

## Commit
Not committed yet; changes left in the working tree for the user.

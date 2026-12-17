# Project photos and screenshots

Photos of the hardware and screenshots of bench tests, one folder per item. Test results and what they prove are recorded in `../../PROJECT_STATUS.md`; the images are supporting evidence.

**Privacy check before adding an image:**
- **Photos:** make sure there's no location data. Phone cameras often save GPS coordinates in EXIF metadata. The photos below were checked on 2026-12-17: each holds only a JFIF header (no EXIF, XMP or IPTC block), and nothing follows the end-of-image marker. They came through WhatsApp, which removes that metadata.
- **Screenshots:** look for personal details on screen, such as the email address of a logged-in account. The screenshots below were checked on 2026-12-17. Their PNG files hold no text metadata (only colour and resolution chunks).

## RPLIDAR S3 (`rplidar-s3/`)
Taken by the user on 2026-12-17, during the S3 bench test.

| Photo | Shows |
|---|---|
| [s3-lidar-on-desk.jpeg](rplidar-s3/s3-lidar-on-desk.jpeg) | The S3 (label on the bottom reads "S3M1-R2", user-reported) |
| [s3-adapter-pin-labels.jpeg](rplidar-s3/s3-adapter-pin-labels.jpeg) | The Slamtec USB adapter. Pin labels on the lidar side: PWM, GND, TX, RX, 5V. The other end is marked USB and 5V |
| [s3-adapter-5pin-connector.jpeg](rplidar-s3/s3-adapter-5pin-connector.jpeg) | The lidar's 5-wire cable in the adapter's white 5-pin connector |
| [s3-adapter-usb-end.jpeg](rplidar-s3/s3-adapter-usb-end.jpeg) | The adapter's other end: Micro-USB cable plugged in, next to the round DC power socket |
| [s3-adapter-dc-power-socket.jpeg](rplidar-s3/s3-adapter-dc-power-socket.jpeg) | The adapter's DC power socket for extra 5 V power, empty. The user has no cable for it; the S3 ran on laptop USB power alone |
| [s3-robostudio-scanning.png](rplidar-s3/s3-robostudio-scanning.png) | Screenshot: RoboStudio scanning with the S3 on COM6 at 10.12 Hz (607 rpm), 32K samples/s, serial `8A65E1F7C2E399D7C2E592F17AB14110`. Taken on the desk, so only nearby objects show. The logged-in account's email (top right) was painted over |

## Livox Mid-360 (`livox-mid360/`)
Screenshots from Livox Viewer 2.3.0 on 2026-12-17, during the Mid-360 bench test (lidar at `192.168.1.199`, laptop Ethernet at `192.168.1.50`).

| Image | Shows |
|---|---|
| [mid360-viewer2-sampling.png](livox-mid360/mid360-viewer2-sampling.png) | Full window: Lidar List shows serial `47MCNB70032799`, Mid-360, "Sampling"; adapter `192.168.1.50`; 20,064 points per 100 ms frame (about 200,000 points/s); colour by reflectivity |
| [mid360-viewer2-room.png](livox-mid360/mid360-viewer2-room.png) | 3D point cloud of the room: ceiling arcs from the scan pattern, a wall, nearby objects |
| [mid360-viewer2-person.png](livox-mid360/mid360-viewer2-person.png) | 3D point cloud with the user standing in view (user-identified). A 2D lidar would see only one horizontal slice of a person |

Note for making the repository public (D-020): `s3-adapter-pin-labels.jpeg` and `s3-adapter-5pin-connector.jpeg` also show the laptop's Lenovo service QR sticker, which may encode the laptop's serial number. Consider blurring it first.

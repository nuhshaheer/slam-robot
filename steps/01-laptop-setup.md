# Step 1: Set up the laptop

**Goal:** Ubuntu 24.04 next to Windows, ROS 2 Jazzy installed, and Nav2's TurtleBot3 simulation driving itself.
**Time:** about 2–3 hours. **Cost:** $0, plus a USB stick if you don't have one.

You'll be in Ubuntu for Parts C–F. To read this file there, open it at [onedrive.live.com](https://onedrive.live.com) (this folder syncs to OneDrive) or on your phone.

**Dual boot or Linux only?** This guide keeps Windows alongside Ubuntu. That's the safe default: you keep Windows apps and games, and there's room for both. Replacing Windows entirely also works for this project. If you choose that, back up everything first, because Windows and its files will be gone.

## Your laptop (checked from Windows)

| Model | CPU | RAM | GPU | Disk | Boot |
|---|---|---|---|---|---|
| Lenovo 83LY | i9-14900HX | 32 GB | RTX 5070 Laptop | 1 TB SSD, 296 GB free | UEFI + GPT |

Plenty of power for ROS 2, Gazebo and Nav2. Two things to handle first:
- **Fast Startup is on.** Turn it off (Part A, step 3).
- **Encryption appears off.** Confirm it (Part A, step 2).

## Part A: Prepare Windows (~20 min)

1. **Back up.** Your Desktop is on OneDrive. Copy anything important that isn't to the cloud or a drive.
2. **Check device encryption.** Settings → Privacy & security → Device encryption.
   - If it's **On**, save your recovery key from [account.microsoft.com/devices/recoverykey](https://account.microsoft.com/devices/recoverykey). Windows may ask for it after boot settings change. The Ubuntu installer may also ask you to turn encryption off first.
3. **Turn off Fast Startup.**
   - Control Panel → Hardware and Sound → Power Options → *Choose what the power buttons do* → *Change settings that are currently unavailable*.
   - Untick **Turn on fast startup**, then Save.
   - Why: with it on, Windows never fully shuts down, and Ubuntu can't safely use the Windows drive.
4. **Make room for Ubuntu.**
   - Right-click Start → Disk Management → right-click **C:** → *Shrink Volume*.
   - Enter **150000** MB (about 150 GB) and click Shrink. 100 GB is the minimum.
   - Leave the new space as **Unallocated**. Don't format it.
5. **Download Ubuntu.** Get the newest **Ubuntu 24.04 LTS desktop** ISO from [ubuntu.com/download/desktop](https://ubuntu.com/download/desktop). The newest point release has the newest kernel, which matters for new hardware like the RTX 5070.
6. **Make a boot USB.** Flash the ISO to a USB stick (8 GB or more; it gets erased) with [balenaEtcher](https://etcher.balena.io/) or [Rufus](https://rufus.ie/).

## Part B: Install Ubuntu (~30 min)

1. Plug in the USB and restart. Tap **F12** at the Lenovo logo for the boot menu, then pick the USB.
2. Choose **Try Ubuntu** first. Check that Wi-Fi, keyboard, trackpad and screen all work. If Wi-Fi doesn't, stop here (see "If something goes wrong").
3. Start the installer. At *installation type*, choose **Install Ubuntu alongside Windows**.
   - ⚠️ **Don't choose "Erase disk and install Ubuntu"** unless you've decided on Linux only and backed everything up. It deletes Windows and everything on it.
4. Tick **Install third-party software for graphics and Wi-Fi hardware**.
   - If it asks for a Secure Boot password, set one and write it down.
   - After the reboot, a blue *Perform MOK management* screen may appear. Choose *Enroll MOK* → *Continue*, then enter that password. This lets the NVIDIA driver load.
5. From now on, every boot shows a menu to pick Ubuntu or Windows.
6. **NVIDIA driver:** in Ubuntu, open a terminal (Ctrl+Alt+T):
   ```bash
   sudo ubuntu-drivers install
   sudo reboot
   ```
   After the reboot, `nvidia-smi` should show the RTX 5070.
7. **Fix the clock.** Dual boot makes Windows' clock jump by hours otherwise:
   ```bash
   timedatectl set-local-rtc 1 --adjust-system-clock
   ```

## Part C: Install ROS 2 Jazzy (~20 min)

These commands are from the official Jazzy install guide (checked October 2026). Paste them one block at a time.

**Locale:**
```bash
sudo apt update && sudo apt install locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
```

**Add the ROS 2 package source:**
```bash
sudo apt install software-properties-common
sudo add-apt-repository universe
sudo apt update && sudo apt install curl -y
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F'"' '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
```

**Install ROS 2:**
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y ros-jazzy-desktop ros-dev-tools
echo "source /opt/ros/jazzy/setup.bash" >> ~/.bashrc
source ~/.bashrc
```

## Part D: Install the project's packages (~10 min)

Everything later steps need: navigation, mapping, sensor fusion, motor control framework, Gazebo.
```bash
sudo apt install -y \
  ros-jazzy-navigation2 ros-jazzy-nav2-bringup 'ros-jazzy-nav2-minimal-tb*' \
  ros-jazzy-slam-toolbox ros-jazzy-robot-localization \
  ros-jazzy-ros2-control ros-jazzy-ros2-controllers ros-jazzy-gz-ros2-control \
  ros-jazzy-ros-gz ros-jazzy-xacro ros-jazzy-teleop-twist-keyboard \
  git gh
sudo snap install code --classic
```
The last line installs VS Code.

## Part E: Test it

1. **ROS 2 works.** Open two terminals.
   - Terminal 1: `ros2 run demo_nodes_cpp talker`
   - Terminal 2: `ros2 run demo_nodes_py listener`
   - The listener should print "I heard: Hello World…". Stop both with Ctrl+C.
2. **Navigation works.**
   ```bash
   ros2 launch nav2_bringup tb3_simulation_launch.py headless:=False
   ```
   - Gazebo opens with a TurtleBot3 (the robot from both RBE 3002 projects), and RViz opens with a map.
   - If the robot doesn't look placed on the map, click **2D Pose Estimate** in RViz. Click where the robot is and drag in the direction it faces.
   - Click **Nav2 Goal**, then click and drag somewhere on the map. The robot should plan a path and drive there by itself.
   - This demo sometimes hangs when closing. Press Ctrl+C and wait. If it's stuck, close the terminal.

## Part F: Get the project from GitHub (~10 min)

The GitHub repository already exists (`nuhshaheer/slam-robot`, created 2026-10-29 under the account's old name `nuhshaheer-2007`), and it's the main copy of the project. Make sure everything from Windows is committed and pushed **before** switching over. Then on Ubuntu:
```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"   # GitHub's noreply address keeps your email private
gh auth login                                       # pick GitHub.com, HTTPS, log in with browser
mkdir -p ~/ros2_ws/src && cd ~/ros2_ws/src
gh repo clone nuhshaheer/slam-robot
cd slam-robot
bash .claude/scripts/tests/test_agent_scripts.sh   # should end with "0 failed"
```
Open the folder in VS Code (`code .`) and start Claude Code there. Run `/catchup` first.

## If something goes wrong
- **Wi-Fi or graphics don't work in "Try Ubuntu":** the newer Ubuntu 26.04 with ROS 2 Lyrical is the fallback. linorobot2 and Automatic Addison both support Lyrical. Check in before switching.
- **No "alongside Windows" option in the installer:** encryption is probably on. See Part A, step 2.
- **Gazebo is very slow:** check that `nvidia-smi` shows the GPU. If not, redo Part B, step 6.
- **`apt` says a package isn't found:** make sure Part C finished without errors, then run `sudo apt update` again.

## Done checklist
- [ ] Fast Startup off, 150 GB unallocated
- [ ] Ubuntu boots, Wi-Fi works, `nvidia-smi` shows the GPU
- [ ] Talker/listener works
- [ ] TurtleBot3 simulation drives itself to a Nav2 Goal
- [ ] Repo cloned on Ubuntu, agent tests pass, `/catchup` works

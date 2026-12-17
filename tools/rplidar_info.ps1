# rplidar_info.ps1: read-only check of an RPLIDAR over its USB adapter (Windows).
#
# What it does
#   Finds the Silicon Labs CP210x USB adapter's COM port, prints the adapter's
#   driver version, then asks the lidar for its info (GET_INFO) and health
#   (GET_HEALTH). It tries 1,000,000 baud first (the RPLIDAR S3's speed), then
#   256,000 and 115,200.
#
# Safety
#   It sends only STOP (A5 25), GET_INFO (A5 50) and GET_HEALTH (A5 52).
#   None of these change a lidar setting or start the motor.
#
# How to run (PowerShell, from the repository root; close RoboStudio first,
# because only one program can use the COM port at a time):
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\rplidar_info.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\rplidar_info.ps1 -Port COM6
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\rplidar_info.ps1 -Bauds 1000000
# "-ExecutionPolicy Bypass" applies to that one run only; it changes no setting.
#
# Reading the result (last line, and the exit code)
#   RESULT: ok          (0)  The lidar answered. MODEL_ID, FIRMWARE, HARDWARE_REV,
#                            SERIAL and HEALTH are printed above it.
#   RESULT: no-reply    (1)  The port opened, but the lidar never answered:
#                            suspect the lidar-adapter cable or power.
#   RESULT: no-port     (2)  No CP210x adapter found: is the USB cable plugged in?
#   RESULT: port-busy   (3)  Another program (usually RoboStudio) has the port open.
#   Stuck after "STEP: ... opening port" (needs Ctrl+C): see the driver note below.
#
# Driver note (found 2026-12-17)
#   The S3's Slamtec adapter uses a Silicon Labs CP2102N chip. Windows had
#   installed Silicon Labs driver 4.40.1.0, dated 2007. With it, opening the port
#   at 1,000,000 baud failed with "The parameter is incorrect", opening at 256,000
#   baud froze, and RoboStudio froze on connect. Installing the current
#   "CP210x Universal Windows Driver" from silabs.com (11.6.0.420, 2026-08-13)
#   fixed all three. The port number changed from COM4 to COM6.
#
# Result on 2026-12-17 with the project's S3: MODEL_ID 0x81, firmware 1.02,
# hardware revision 18, health good (details in docs/sessions/).

param(
    [string]$Port = "",
    [int[]]$Bauds = @(1000000, 256000, 115200)
)

function Find-Cp210xPort {
    $dev = Get-CimInstance Win32_PnPEntity |
        Where-Object { $_.Name -match 'CP210x.*\((COM\d+)\)' } |
        Select-Object -First 1
    if ($dev -and ($dev.Name -match '\((COM\d+)\)')) { return $Matches[1] }
    return $null
}

function Show-PortDriver([string]$portName) {
    try {
        $dev = Get-CimInstance Win32_PnPEntity |
            Where-Object { $_.Name -like "*($portName)" } |
            Select-Object -First 1
        if (-not $dev) { Write-Output "DRIVER: unknown (no device named $portName)"; return }
        $props = Get-PnpDeviceProperty -InstanceId $dev.PNPDeviceID -KeyName DEVPKEY_Device_DriverVersion, DEVPKEY_Device_DriverDate -ErrorAction Stop
        $version = ($props | Where-Object { $_.KeyName -eq 'DEVPKEY_Device_DriverVersion' }).Data
        $date = ($props | Where-Object { $_.KeyName -eq 'DEVPKEY_Device_DriverDate' }).Data
        $dateText = if ($date) { ([datetime]$date).ToString('yyyy-MM-dd') } else { 'unknown' }
        Write-Output ("DRIVER: {0}, version {1}, dated {2}" -f $dev.Name, $version, $dateText)
        if ($version -and ([int]($version.Split('.')[0]) -le 4)) {
            Write-Output "WARNING: this is the old 4.x Silicon Labs driver that froze on 2026-12-17. Install the current CP210x Universal Windows Driver from silabs.com (see the driver note at the top of this script)."
        }
    } catch {
        Write-Output "DRIVER: could not read the driver version ($($_.Exception.Message))"
    }
}

function Read-Bytes($sp, [int]$count, [int]$timeoutMs) {
    $buf = New-Object byte[] $count
    $got = 0
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($got -lt $count -and $sw.ElapsedMilliseconds -lt $timeoutMs) {
        $avail = $sp.BytesToRead
        if ($avail -gt 0) {
            $got += $sp.Read($buf, $got, [Math]::Min($avail, $count - $got))
        } else {
            Start-Sleep -Milliseconds 5
        }
    }
    return @{ Count = $got; Bytes = $buf }
}

# Named to avoid PowerShell's built-in Format-Hex, which would run instead.
function ConvertTo-HexText([byte[]]$bytes, [int]$count) {
    if ($count -le 0) { return "(none)" }
    return (($bytes[0..($count - 1)] | ForEach-Object { $_.ToString('X2') }) -join ' ')
}

if (-not $Port) { $Port = Find-Cp210xPort }
if (-not $Port) {
    Write-Output "RESULT: no-port (no CP210x USB adapter found; is the lidar's USB adapter plugged in?)"
    exit 2
}
Write-Output "PORT: $Port"
Show-PortDriver $Port

foreach ($baud in $Bauds) {
    $sp = New-Object System.IO.Ports.SerialPort $Port, $baud, ([System.IO.Ports.Parity]::None), 8, ([System.IO.Ports.StopBits]::One)
    $sp.ReadTimeout = 500
    $sp.WriteTimeout = 500
    $sp.DtrEnable = $false
    $sp.RtsEnable = $false
    try {
        Write-Output "STEP: $baud baud: opening port"
        $sp.Open()
        Write-Output "STEP: $baud baud: port open"
    } catch {
        $msg = $_.Exception.Message
        if ($_.Exception.InnerException) { $msg = $_.Exception.InnerException.Message }
        Write-Output "OPEN_FAILED: $baud baud: $msg"
        if ($msg -match 'denied|in use') {
            Write-Output "RESULT: port-busy (another program, probably RoboStudio, has $Port open)"
            exit 3
        }
        if ($msg -match 'parameter is incorrect') {
            Write-Output "HINT: the driver refused this baud rate. On 2026-12-17 that meant an outdated CP210x driver (see the driver note at the top of this script)."
        }
        continue
    }
    try {
        Write-Output "STEP: writing STOP"
        $sp.Write([byte[]](0xA5, 0x25), 0, 2)          # STOP (no reply expected)
        Start-Sleep -Milliseconds 100
        Write-Output "STEP: clearing input buffer"
        $sp.DiscardInBuffer()

        Write-Output "STEP: writing GET_INFO"
        $sp.Write([byte[]](0xA5, 0x50), 0, 2)          # GET_INFO
        Write-Output "STEP: waiting for GET_INFO reply"
        $info = Read-Bytes $sp 27 1500
        $b = $info.Bytes
        # Reply: 7-byte descriptor (A5 5A 14 00 00 00 04), then model, firmware
        # minor, firmware major, hardware revision, 16-byte serial number.
        if ($info.Count -lt 27 -or $b[0] -ne 0xA5 -or $b[1] -ne 0x5A) {
            Write-Output ("NO_REPLY: {0} baud (got {1} bytes: {2})" -f $baud, $info.Count, (ConvertTo-HexText $b $info.Count))
            continue
        }
        Write-Output ("INFO_RAW: {0}" -f (ConvertTo-HexText $b 27))
        Write-Output ("INFO_DESCRIPTOR: {0} (expected A5 5A 14 00 00 00 04)" -f (ConvertTo-HexText $b 7))
        $serial = (($b[11..26] | ForEach-Object { $_.ToString('X2') }) -join '')
        Write-Output ("BAUD: {0}" -f $baud)
        Write-Output ("MODEL_ID: 0x{0}" -f $b[7].ToString('X2'))
        Write-Output ("FIRMWARE: {0}.{1}" -f $b[9], $b[8].ToString('00'))
        Write-Output ("HARDWARE_REV: {0}" -f $b[10])
        Write-Output ("SERIAL: {0}" -f $serial)

        # Reply: 7-byte descriptor (A5 5A 03 00 00 00 06), then status
        # (0 good, 1 warning, 2 error) and a 2-byte error code.
        $sp.DiscardInBuffer()
        $sp.Write([byte[]](0xA5, 0x52), 0, 2)          # GET_HEALTH
        $health = Read-Bytes $sp 10 1500
        $h = $health.Bytes
        if ($health.Count -lt 10 -or $h[0] -ne 0xA5 -or $h[1] -ne 0x5A) {
            Write-Output ("HEALTH: no valid reply (got {0} bytes: {1})" -f $health.Count, (ConvertTo-HexText $h $health.Count))
        } else {
            $status = @{ 0 = 'good'; 1 = 'warning'; 2 = 'error' }[[int]$h[7]]
            if (-not $status) { $status = 'unknown' }
            $err = [int]$h[8] + 256 * [int]$h[9]
            Write-Output ("HEALTH_RAW: {0}" -f (ConvertTo-HexText $h 10))
            Write-Output ("HEALTH: {0} (status byte {1}), error code 0x{2}" -f $status, $h[7], $err.ToString('X4'))
        }
        Write-Output "RESULT: ok"
        exit 0
    } finally {
        Write-Output "STEP: closing port"
        if ($sp.IsOpen) { $sp.Close() }
        Write-Output "STEP: port closed"
        $sp.Dispose()
    }
}
Write-Output "RESULT: no-reply (the adapter is there, but the lidar did not answer at any baud rate)"
exit 1

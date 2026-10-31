# Wireless milestone

Goal: the same live Google Maps screen on Windows, with the phone panel off and the USB cable unplugged. Uses Android 11+ Wireless debugging pairing; the current test phone is Android 13. No new APK, cloud service, USB-to-TCP port switch, or map provider is required.

## First run

1. Close the USB mirror. Connect the phone and laptop to the same Wi-Fi network. Start with ordinary home Wi-Fi; hotspot behavior and guest/corporate network isolation need separate testing.
2. On the phone, open **Developer options > Wireless debugging**, enable it, and choose **Pair device with pairing code**. Keep that dialog open.
3. Open PowerShell in this project folder and run:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Start-Navicast-Wireless.ps1 -Pair
   ```

4. Enter the **pairing IP address:port** from that dialog. Enter the six-digit code at ADB's local prompt. Do not send the code in chat. The script does not save it or put it in command arguments.
5. Return to the main Wireless debugging page. Enter its **connection IP address:port** when the script asks. The connection port is generally different from the pairing port.
6. After the connection check succeeds, unplug USB. Start Google Maps navigation on the phone, then press Enter in the launcher.
7. The laptop should show the live map and the phone panel should turn off. Alt+o / Alt+Shift+o control the phone panel; Alt+f controls fullscreen.

Pairing and enabling Wireless debugging are manual phone actions. Android/ADB retain the computer's pairing authorization; Navicast does not store pairing codes, endpoints, maps or screenshots.

## Later runs and recovery

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Start-Navicast-Wireless.ps1
```

Press Enter at the pairing question if already paired, then enter the current connection address. Alternatively pass `-Endpoint 192.168.1.20:37841` (example only; use the phone's actual address). IP addresses and connection ports may change after a reboot, network change or Wireless debugging toggle. Rerun with the new address; pair again only if authorization is missing.

- `-CheckOnly -Endpoint <IP:port>` checks network authorization without starting video or switching off the panel.
- `-KeepScreenOn` provides a screen-on baseline.
- `-Pair` performs first-time pairing or renews missing authorization.
- `-Disconnect -Endpoint <IP:port>` disconnects only that ADB network endpoint; close its mirror first. It does not forget the pairing or turn off Wireless debugging.
- Turn off Wireless debugging on the phone after testing. To revoke this computer, use the phone's paired-device list.

The launcher selects `--serial=<IP:port>` explicitly, including if USB is still plugged in. It will fail if that network endpoint is unavailable, rather than fall back to USB. Native connection commands time out after 20 seconds. If Wi-Fi drops during mirroring, restart the launcher; automatic reconnection is not implemented. No firewall changes are made.

## Keeping the panel off on battery

The USB version uses `--stay-awake`, which only works while plugged into power. The wireless version uses `--keep-active` to periodically signal activity and `--turn-screen-off` to darken the physical panel. Android keeps working and consumes battery. This combination is supported by the installed scrcpy options but still needs verification on this phone, including after its usual sleep timeout. It does not establish normal lock-screen support. Pressing the phone power button is a separate action.

## Acceptance record

| Check | Status |
| --- | --- |
| USB screen-off map and heading updates | User confirmed; saved on USB branch |
| Endpoint validation, explicit network selection, native command timeout/error handling | 26 offline checks passed on 2026-11-01; installed ADB also ran through the process wrapper |
| Pairing and wireless connection on the actual phone | Pending |
| Live map continues after USB is physically unplugged | Pending |
| Panel stays dark and map updates beyond the phone sleep timeout | Pending |
| 30-minute wireless session, heat and battery observations | Pending |
| Recovery after Wi-Fi disconnect/reconnect | Pending |
| Outdoor GPS/rerouting and mobile-data/hotspot operation | Pending |

Offline checks:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Wireless.ps1
```

They exercise validation and the native-process wrapper without connecting to a phone. They are not proof of live wireless mirroring.

## Return to USB for the outdoor test

Close the mirror, then run:

```powershell
git switch akshay/usb-milestone
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Start-Navicast.ps1
```

Return to wireless with `git switch akshay/wireless-milestone`. Portable tools in `tools/` survive either branch switch. Save any local edits before switching.

References: [Android wireless pairing](https://developer.android.com/tools/adb#connect-to-a-device-over-wi-fi), [scrcpy connections](https://github.com/Genymobile/scrcpy/blob/master/doc/connection.md), [screen power and keep-active](https://github.com/Genymobile/scrcpy/blob/master/doc/device.md).

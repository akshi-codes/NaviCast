# Navicast: USB and wireless prototypes

Current development branch: `akshay/wireless-milestone`. The saved USB checkpoint is `akshay/usb-milestone` at `67a053f`. The USB launcher below is retained; wireless has a separate entry point and instructions in [WIRELESS.md](WIRELESS.md).

Mirror live Google Maps navigation from an Android phone to Windows over USB while the physical phone display is off. The phone supplies GPS, maps, routing and internet. The laptop displays the phone's live screen.

## Run the demo

1. If tools are not installed, run `powershell -NoProfile -ExecutionPolicy Bypass -File .\Setup-Tools.ps1` from this directory. This downloads the official Windows x64 scrcpy 5.0.1 release and verifies its pinned SHA-256 before extraction. No global installation is needed.
2. On the phone, enable Developer options and USB debugging. Connect a USB **data** cable. Unlock the phone and authorize this computer when prompted. Some phones require their manufacturer USB driver on Windows.
3. Double-click `Start-Navicast.cmd`. It checks for exactly one authorized USB phone.
4. Open Google Maps on the phone, choose a destination and start navigation. Return to the launcher and press Enter.
5. The mirror opens and the physical phone panel turns off. Google Maps should remain visible on Windows; device-specific behavior must be checked.
6. With the mirror focused: **Alt+o** switches the panel off, **Alt+Shift+o** switches it on, and **Alt+f** toggles fullscreen. Close the mirror to stop. If the phone panel stays dark, use its power button to wake it.

For a screen-on baseline run `powershell -NoProfile -ExecutionPolicy Bypass -File .\Start-Navicast.ps1 -KeepScreenOn`. For a connection-only check use `-CheckOnly`.

If Windows refuses to open the `.cmd` file, open PowerShell in this folder and run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Start-Navicast.ps1
```

This direct PowerShell launch was confirmed working by the user. Remote launches did not reliably expose the mirror on the visible desktop; start the demo from your own desktop session.

## What to verify on the phone

- The laptop shows the actual Google Maps map, route, position and ETA.
- Switching the physical panel off does not freeze or blank the laptop map.
- Position changes and rerouting remain visible during movement. Have a passenger operate the laptop, or perform a walking navigation test first.
- The session continues for 30 minutes with the panel off. Record phone model, Android version, interruptions and heat/battery observations.
- Test normal phone locking separately. Physical panel-off does not establish secure lock-screen compatibility.
- After closing scrcpy, confirm normal phone operation and that its usual sleep behavior returns.

The prototype mirrors the whole active phone screen. Other apps or notifications can therefore appear. Audio remains on the phone. It does not extract delivery orders or create a separate navigation session.

## Architecture and boundaries

`Google Maps on Android -> scrcpy over authorized USB/ADB -> Windows mirror`

Scrcpy is the reference technology for these milestones. REA is not needed for this documented mirroring path. Wireless is implemented on this branch but awaits live phone verification. Zomato/Swiggy handoff, custom UI and handlebar hardware are later milestones. Debugging authorization is a prototype prerequisite, not a resolved consumer onboarding design.

Sources: [scrcpy](https://github.com/Genymobile/scrcpy), [screen-off behavior](https://github.com/Genymobile/scrcpy/blob/master/doc/device.md), [pinned release](https://github.com/Genymobile/scrcpy/releases/tag/v5.0.1).

## Validation status

Checkpoint: 2026-11-01, iQOO I2011, Android 13, USB connection.

- Verified by tools: authorized USB device and scrcpy startup.
- Confirmed by user: Google Maps visible in the mirror; Alt+o turns the physical panel off and Alt+Shift+o turns it back on.
- Confirmed by user: frames and the blue marker's heading continued updating during indoor movement with the physical panel dark.
- Pending: outdoor GPS position progression, route deviation/rerouting, a 30-minute screen-off session, battery/heat observations, normal lock-screen behavior, and restoration of usual sleep behavior after exit.

Indoor heading updates establish a live screen-off mirror, not outdoor route accuracy or endurance.

## Saved USB milestone

The USB checkpoint is saved on branch `akshay/usb-milestone`. Return to it for the outdoor test:

```powershell
git switch akshay/usb-milestone
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Start-Navicast.ps1
```

Close any active mirror before switching branches. Portable tools remain in the ignored `tools/` directory and are shared by branches in this checkout.

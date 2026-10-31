param(
    [switch]$CheckOnly,
    [switch]$KeepScreenOn
)
$ErrorActionPreference = 'Stop'
$toolDirectory = Join-Path $PSScriptRoot 'tools\scrcpy-win64-v5.0.1'
$adb = Join-Path $toolDirectory 'adb.exe'
$scrcpy = Join-Path $toolDirectory 'scrcpy.exe'
try {
    if (!(Test-Path -LiteralPath $adb) -or !(Test-Path -LiteralPath $scrcpy)) {
        throw 'Portable tools are missing. Run: powershell -NoProfile -ExecutionPolicy Bypass -File .\Setup-Tools.ps1'
    }
    Write-Host "`nNAVICAST - USB navigation demo" -ForegroundColor Cyan
    Write-Host 'Connect one Android phone by USB. Unlock it and allow USB debugging.'
    & $adb devices -l
    if ($LASTEXITCODE -ne 0) { throw 'ADB could not list devices.' }
    # -d explicitly selects a USB device; wireless devices and emulators are not selected.
    $ErrorActionPreference = 'Continue'
    $state = & $adb -d get-state 2>&1
    $stateExitCode = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($stateExitCode -ne 0 -or ($state -join '').Trim() -ne 'device') {
        throw "USB phone is not ready: $($state -join ' '). Check the data cable, USB debugging authorization, and connect only one USB phone."
    }
    Write-Host 'USB phone is authorized.' -ForegroundColor Green
    & $adb -d shell getprop ro.product.model
    & $adb -d shell getprop ro.build.version.release
    if ($CheckOnly) { exit 0 }
    Write-Host ''
    Write-Host 'Open Google Maps on the phone and START navigation to your destination.'
    Write-Host 'Keep the phone unlocked. Press Enter here when navigation is running.'
    Read-Host | Out-Null
    Write-Host 'The mirror will open in a separate window.'
    Write-Host 'In that window: Alt+o = phone panel off; Alt+Shift+o = panel on; Alt+f = full screen.'
    Write-Host 'Close the mirror window to end this session. Use the phone power button to wake its panel afterward.'
    Write-Host 'Screen-off is controlled by scrcpy; pressing the phone power button is a separate lock/wake action.'
    $scrcpyArguments = @(
        '--select-usb', '--window-title=Navicast - Google Maps',
        '--window-x=100', '--window-y=100', '--window-width=450', '--window-height=800',
        '--always-on-top',
        '--max-size=1280', '--max-fps=30', '--video-bit-rate=4M',
        '--stay-awake', '--disable-screensaver', '--no-audio'
    )
    if (!$KeepScreenOn) { $scrcpyArguments += '--turn-screen-off' }
    & $scrcpy @scrcpyArguments
    if ($LASTEXITCODE -ne 0) { throw 'Mirroring ended with an error. Review the scrcpy output above.' }
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

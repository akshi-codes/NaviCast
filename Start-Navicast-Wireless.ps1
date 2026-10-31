param(
    [string]$Endpoint,
    [switch]$Pair,
    [string]$PairEndpoint,
    [switch]$CheckOnly,
    [switch]$KeepScreenOn,
    [switch]$Disconnect
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Wireless-Helpers.ps1')
$toolDirectory = Join-Path $PSScriptRoot 'tools\scrcpy-win64-v5.0.1'
$adb = Join-Path $toolDirectory 'adb.exe'
$scrcpy = Join-Path $toolDirectory 'scrcpy.exe'
try {
    if (!(Test-Path -LiteralPath $adb) -or !(Test-Path -LiteralPath $scrcpy)) {
        throw 'Portable tools are missing. Run Setup-Tools.ps1 first.'
    }
    if ($Endpoint) { $Endpoint = ConvertTo-NavicastEndpoint $Endpoint }
    if ($PairEndpoint) { $PairEndpoint = ConvertTo-NavicastEndpoint $PairEndpoint }
    if ($Disconnect -and ($Pair -or $PairEndpoint -or $CheckOnly)) {
        throw 'Use -Disconnect with only -Endpoint.'
    }
    Write-Host "`nNAVICAST - Wireless navigation demo" -ForegroundColor Cyan
    if ($Disconnect) {
        if (!$Endpoint) { $Endpoint = ConvertTo-NavicastEndpoint (Read-Host 'Phone connection IP:port to disconnect') }
        Write-Host (Invoke-NavicastAdb $adb @('disconnect', $Endpoint))
        Write-Host 'Pairing is retained. Turn off Wireless debugging on the phone when finished.'
        exit 0
    }
    Write-Host 'Connect phone and laptop to the same Wi-Fi network.'
    Write-Host 'On your phone, open Developer options > Wireless debugging and enable it.'
    if (!$Pair -and !$PairEndpoint -and !$Endpoint) {
        $answer = Read-Host 'First connection to this phone? Enter P to pair, or Enter if already paired'
        if ($answer.Trim() -ieq 'P') { $Pair = $true }
    }
    if ($Pair -or $PairEndpoint) {
        Write-Host 'On the phone choose Pair device with pairing code. Keep that dialog open.'
        if (!$PairEndpoint) { $PairEndpoint = ConvertTo-NavicastEndpoint (Read-Host 'PAIRING IP address:port from that dialog') }
        Write-Host 'Enter the six-digit code only at the local ADB prompt below. Navicast does not save it.'
        # ADB reads the code interactively; it is never a script parameter or saved setting.
        & $adb pair $PairEndpoint
        if ($LASTEXITCODE -ne 0) { throw 'Pairing failed. Open a fresh pairing dialog and try again.' }
        Write-Host 'Return to the main Wireless debugging page for the CONNECTION IP address:port.'
        Write-Host 'The connection port is usually different from the pairing port.'
    }
    if (!$Endpoint) {
        $Endpoint = ConvertTo-NavicastEndpoint (Read-Host 'CONNECTION IP address:port from the main Wireless debugging page')
    }
    Write-Host "Connecting to $Endpoint ..."
    Write-Host (Invoke-NavicastAdb $adb @('connect', $Endpoint))
    # ADB connect can return exit code 0 even when it prints a connection failure.
    # Verify the exact selected transport before allowing scrcpy to start.
    $state = Invoke-NavicastAdb $adb @('-s', $Endpoint, 'get-state')
    if ($state.Trim() -ne 'device') { throw "Wireless device is not ready: $state" }
    Write-Host 'Wireless phone is connected and authorized.' -ForegroundColor Green
    Write-Host ('Model: ' + (Invoke-NavicastAdb $adb @('-s', $Endpoint, 'shell', 'getprop', 'ro.product.model')))
    Write-Host ('Android: ' + (Invoke-NavicastAdb $adb @('-s', $Endpoint, 'shell', 'getprop', 'ro.build.version.release')))
    if ($CheckOnly) {
        Write-Host 'Connection check only. Video and screen-off navigation have not been tested.'
        exit 0
    }
    Write-Host ''
    Write-Host 'Close any USB mirror. Unplug the USB cable to prove wireless operation.'
    Write-Host 'Start Google Maps navigation on the phone. Keep it unlocked, then press Enter here.'
    Read-Host | Out-Null
    # Recheck after the cable is removed and before launching the selected network transport.
    $state = Invoke-NavicastAdb $adb @('-s', $Endpoint, 'get-state')
    if ($state.Trim() -ne 'device') { throw 'Wireless connection was lost before starting the mirror.' }
    Write-Host 'Alt+o: panel off | Alt+Shift+o: panel on | Alt+f: full screen'
    Write-Host 'The phone stays active on battery during mirroring. Normal phone locking is a separate test.'
    Write-Host 'If Wi-Fi drops, rerun this launcher with the current connection address shown on the phone.'
    $scrcpyArguments = Get-NavicastWirelessArguments -Endpoint $Endpoint -KeepScreenOn:$KeepScreenOn
    & $scrcpy @scrcpyArguments
    if ($LASTEXITCODE -ne 0) { throw 'Wireless mirror stopped with an error. Check Wi-Fi and retry with the current phone connection port.' }
    Write-Host 'Mirror closed. Use the phone power button if its panel is still dark.'
    Write-Host 'Wireless debugging remains enabled until you turn it off on the phone.'
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host 'Check that both devices share a network and the CONNECTION port is current.'
    Write-Host 'Use -Pair if this computer is not paired. Guest/corporate Wi-Fi may prevent device-to-device connections.'
    exit 1
}

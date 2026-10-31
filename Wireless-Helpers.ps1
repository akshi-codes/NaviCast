# Shared by the wireless entry point and its offline checks. No side effects on import.
function ConvertTo-NavicastEndpoint {
    param([string]$Value)
    $valueToCheck = $Value.Trim()
    if ($valueToCheck -notmatch '^(\d{1,3}(?:\.\d{1,3}){3}):(\d{1,5})$') {
        throw 'Enter the phone IPv4 address and port, for example 192.168.1.20:37841.'
    }
    $octets = $Matches[1].Split('.')
    $portNumber = [int]$Matches[2]
    foreach ($octet in $octets) {
        if ([int]$octet -gt 255 -or ($octet.Length -gt 1 -and $octet.StartsWith('0'))) {
            throw 'Invalid IPv4 address. Copy the address shown on the phone.'
        }
    }
    if ($portNumber -lt 1 -or $portNumber -gt 65535) { throw 'Port must be between 1 and 65535.' }
    if ([int]$octets[0] -eq 0 -or [int]$octets[0] -eq 127 -or [int]$octets[0] -ge 224) {
        throw 'Use the phone network address, not a loopback or multicast address.'
    }
    return "$(($octets -join '.')):$portNumber"
}

function Invoke-NavicastAdb {
    param(
        [string]$AdbPath,
        [string[]]$Arguments,
        [int]$TimeoutSeconds = 20
    )
    # All arguments here are fixed tokens or validated endpoints. Never invoke a shell.
    foreach ($argument in $Arguments) {
        if ($argument -notmatch '^[A-Za-z0-9_.:-]+$') { throw 'Unexpected ADB argument.' }
    }
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo.FileName = $AdbPath
    $process.StartInfo.Arguments = $Arguments -join ' '
    $process.StartInfo.UseShellExecute = $false
    $process.StartInfo.CreateNoWindow = $true
    $process.StartInfo.RedirectStandardOutput = $true
    $process.StartInfo.RedirectStandardError = $true
    try {
        [void]$process.Start()
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        if (!$process.WaitForExit($TimeoutSeconds * 1000)) {
            $process.Kill()
            throw "ADB timed out after $TimeoutSeconds seconds. Check Wi-Fi and the phone's current connection port."
        }
        # Bound output collection too: a child ADB server can inherit pipe handles.
        if (!$stdout.Wait(2000) -or !$stderr.Wait(2000)) { throw 'ADB output did not close. Retry the connection.' }
        $output = ($stdout.Result + $stderr.Result).Trim()
        if ($process.ExitCode -ne 0) { throw "ADB failed: $output" }
        return $output
    } finally {
        $process.Dispose()
    }
}

function Get-NavicastWirelessArguments {
    param([string]$Endpoint, [switch]$KeepScreenOn)
    $validatedEndpoint = ConvertTo-NavicastEndpoint $Endpoint
    $result = @(
        "--serial=$validatedEndpoint", '--window-title=Navicast - Wireless Google Maps',
        '--window-x=100', '--window-y=100', '--window-width=450', '--window-height=800',
        '--always-on-top', '--max-size=1280', '--max-fps=30', '--video-bit-rate=4M',
        '--keep-active', '--disable-screensaver', '--no-audio'
    )
    if (!$KeepScreenOn) { $result += '--turn-screen-off' }
    return $result
}

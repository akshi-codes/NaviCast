$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'Wireless-Helpers.ps1')
$script:passed = 0
function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (!$Condition) { throw $Message }
    $script:passed++
}
function Assert-Throws {
    param([scriptblock]$Action, [string]$Pattern)
    $caught = $null
    try { & $Action | Out-Null } catch { $caught = $_.Exception.Message }
    Assert-True ($null -ne $caught -and $caught -match $Pattern) "Expected error matching '$Pattern'; received '$caught'."
}
foreach ($file in Get-ChildItem -LiteralPath $root -Filter *.ps1) {
    $parseErrors = $null
    $tokens = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$parseErrors)
    Assert-True (!$parseErrors) "PowerShell syntax errors in $($file.Name): $parseErrors"
}
Assert-True ((ConvertTo-NavicastEndpoint ' 192.168.1.20:37841 ') -eq '192.168.1.20:37841') 'Endpoint normalization failed.'
foreach ($invalid in @('', '192.168.1.20', '192.168.1.256:1234', '127.0.0.1:1234',
    '0.0.0.0:1234', '224.0.0.1:1234', '192.168.01.20:1234', '192.168.1.20:0',
    '192.168.1.20:65536', '192.168.1.20:1234;whoami', '192.168.1.20:1234 --select-usb')) {
    Assert-Throws { ConvertTo-NavicastEndpoint $invalid } '.'
}
$arguments = @(Get-NavicastWirelessArguments '192.168.1.20:37841')
Assert-True ($arguments -contains '--serial=192.168.1.20:37841') 'Must target the exact wireless transport.'
Assert-True ($arguments -contains '--turn-screen-off') 'Physical panel-off must be the default.'
Assert-True ($arguments -contains '--keep-active') 'Battery operation must use keep-active.'
Assert-True ($arguments -notcontains '--stay-awake') 'Do not depend on charging for wakefulness.'
Assert-True ($arguments -notcontains '--select-usb') 'Wireless must never select USB.'
$screenOn = @(Get-NavicastWirelessArguments '192.168.1.20:37841' -KeepScreenOn)
Assert-True ($screenOn -notcontains '--turn-screen-off') 'Screen-on baseline must preserve the phone display.'

# Exercise the real native-process wrapper without a phone, network, or pairing secrets.
$shellPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$output = Invoke-NavicastAdb $shellPath @('-NoProfile', '-NonInteractive', '-Command', 'Write-Output', 'device')
Assert-True ($output -eq 'device') 'Native stdout was not captured correctly.'
Assert-Throws { Invoke-NavicastAdb $shellPath @('-NoProfile', '-NonInteractive', '-Command', 'exit', '7') } 'ADB failed'
Assert-Throws { Invoke-NavicastAdb $shellPath @('-NoProfile', '-NonInteractive', '-Command', 'Start-Sleep', '-Seconds', '10') -TimeoutSeconds 1 } 'timed out'
Assert-Throws { Invoke-NavicastAdb $shellPath @('unsafe;argument') } 'Unexpected ADB argument'
Write-Host "$script:passed checks passed. These offline checks do not establish live wireless mirroring."

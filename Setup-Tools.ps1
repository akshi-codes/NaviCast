$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$version = '5.0.1'
$name = "scrcpy-win64-v$version"
$expectedHash = 'b12a2c4ee8be317422451fc7dcf8ee20a71b5ea7ef9ad73ddd825a25316227a5'
$toolsDirectory = Join-Path $PSScriptRoot 'tools'
$archive = Join-Path $toolsDirectory "$name.zip"
$destination = Join-Path $toolsDirectory $name
if (Test-Path -LiteralPath $destination) {
    throw "Tools directory already exists: $destination. Installation stopped to preserve it."
}
New-Item -ItemType Directory -Path $toolsDirectory -Force | Out-Null
Write-Host "Downloading official scrcpy v$version (Windows x64)..."
Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/Genymobile/scrcpy/releases/download/v$version/$name.zip" -OutFile $archive -TimeoutSec 180
if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $expectedHash) {
    throw 'Download checksum mismatch. Archive was not extracted or executed.'
}
Expand-Archive -LiteralPath $archive -DestinationPath $toolsDirectory
foreach ($file in @('scrcpy.exe', 'adb.exe', 'scrcpy-server')) {
    if (!(Test-Path -LiteralPath (Join-Path $destination $file))) { throw "Missing release file: $file" }
}
Write-Host 'Portable tools installed. Run Start-Navicast.cmd.' -ForegroundColor Green

param([string]$FfprobePath)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
if (!$FfprobePath) {
    Push-Location -LiteralPath $root
    try {
        & wsl.exe --exec bash apps/desktop/build-ffprobe.sh
        if ($LASTEXITCODE -ne 0) { throw 'Building ffprobe failed. The WSL distribution needs make, curl, xz and x86_64-w64-mingw32-gcc.' }
    } finally { Pop-Location }
    return
}
$destination = Join-Path $root 'apps\desktop\resources'
$version = & $FfprobePath -version | Select-Object -First 1
if ($version -notmatch 'ffprobe version (\d+)' -or [int]$Matches[1] -lt 8) { throw 'ffprobe 8 or newer is required.' }
Copy-Item -LiteralPath $FfprobePath -Destination (Join-Path $destination 'ffprobe.exe')
$license = Join-Path (Split-Path (Split-Path $FfprobePath)) 'LICENSE'
if (!(Test-Path $license)) {throw 'FFmpeg license file was not found.'}
Copy-Item -LiteralPath $license -Destination (Join-Path $destination 'FFmpeg-LICENSE.txt')
$readme = Join-Path (Split-Path (Split-Path $FfprobePath)) 'README.txt'
if (!(Test-Path $readme)) {throw 'FFmpeg source/build notice was not found.'}
Copy-Item -LiteralPath $readme -Destination (Join-Path $destination 'FFmpeg-README.txt')
Write-Output $version

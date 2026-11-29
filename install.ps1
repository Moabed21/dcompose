# Install dcompose on Windows (PowerShell):
#
#   irm https://raw.githubusercontent.com/Moabed21/dcompose/main/install.ps1 | iex
#
# Options (environment variables):
#   DCOMPOSE_VERSION      version to install, e.g. v1.0.0 (default: latest release)
#   DCOMPOSE_INSTALL_DIR  where to put dcompose.exe
#                         (default: %LOCALAPPDATA%\Programs\dcompose)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$repo = 'Moabed21/dcompose'

$arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    'AMD64' { 'amd64' }
    'ARM64' { 'arm64' }
    default { throw "dcompose install: unsupported CPU '$env:PROCESSOR_ARCHITECTURE'" }
}

$version = $env:DCOMPOSE_VERSION
if (-not $version) {
    $release = Invoke-RestMethod -UseBasicParsing -Headers @{ 'User-Agent' = 'dcompose-installer' } `
        -Uri "https://api.github.com/repos/$repo/releases/latest"
    $version = $release.tag_name
}
if (-not $version) { throw 'dcompose install: could not find the latest release (is there one yet?)' }

$name = "dcompose_${version}_windows_$arch"
$base = "https://github.com/$repo/releases/download/$version"
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("dcompose-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    Write-Host "Downloading dcompose $version for windows/$arch..."
    $zip = Join-Path $tmp "$name.zip"
    Invoke-WebRequest -UseBasicParsing -Uri "$base/$name.zip" -OutFile $zip
    $sums = Join-Path $tmp 'checksums.txt'
    Invoke-WebRequest -UseBasicParsing -Uri "$base/checksums.txt" -OutFile $sums

    $line = Get-Content $sums | Where-Object { ($_ -split '\s+')[1] -eq "$name.zip" } | Select-Object -First 1
    if (-not $line) { throw "dcompose install: $name.zip is not listed in checksums.txt" }
    $expected = ($line -split '\s+')[0]
    $actual = (Get-FileHash -Algorithm SHA256 -Path $zip).Hash
    if ($expected -ne $actual.ToLower()) { throw 'dcompose install: checksum mismatch; the download may be corrupted, please try again' }

    Expand-Archive -Path $zip -DestinationPath $tmp -Force

    $dir = $env:DCOMPOSE_INSTALL_DIR
    if (-not $dir) { $dir = Join-Path $env:LOCALAPPDATA 'Programs\dcompose' }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $exe = Join-Path $dir 'dcompose.exe'
    Copy-Item -Force -Path (Join-Path $tmp "$name\dcompose.exe") -Destination $exe
}
finally {
    Remove-Item -Recurse -Force -Path $tmp -ErrorAction SilentlyContinue
}

$installed = & $exe --version
Write-Host "Installed $installed to $exe"

# Add the folder to the user's PATH (no admin rights needed).
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$parts = @()
if ($userPath) { $parts = $userPath -split ';' | Where-Object { $_ } }
if ($parts -notcontains $dir) {
    [Environment]::SetEnvironmentVariable('Path', (($parts + $dir) -join ';'), 'User')
    $env:Path = "$env:Path;$dir"
    Write-Host "Added $dir to your PATH. Open a new terminal, then run: dcompose"
} else {
    Write-Host 'Run it with: dcompose'
}

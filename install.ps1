# ============================================================================
# nammy-cli universal installer — Windows 7/8/10/11 (PowerShell 5.1 & 7+)
#
#   irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
#
# Zero E404 (not yet on npmjs.org), zero Admin required, TLS 1.2 enabled for
# older Windows. Installs into %USERPROFILE%\.local\share\nammy-cli with shims
# in %USERPROFILE%\.local\bin (added to User PATH automatically).
# ============================================================================
$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }

$RepoUrl           = if ($env:NAMMY_REPO_URL)           { $env:NAMMY_REPO_URL }           else { '' }
$ReleaseTarballUrl = if ($env:NAMMY_RELEASE_TARBALL_URL) { $env:NAMMY_RELEASE_TARBALL_URL } else { '' }
$ReleasesRepo      = if ($env:NAMMY_RELEASES_REPO)      { $env:NAMMY_RELEASES_REPO }      else { 'namanharshwal/nammy-cli-releases' }
$InstallDir        = if ($env:NAMMY_INSTALL_DIR)        { $env:NAMMY_INSTALL_DIR }        else { Join-Path $HOME '.local\share\nammy-cli' }
$BinDir     = if ($env:NAMMY_BIN_DIR)     { $env:NAMMY_BIN_DIR }     else { Join-Path $HOME '.local\bin' }

function Info($m) { Write-Host "  [>] $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "  [v] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  [!] $m" -ForegroundColor Yellow }
function Fail($m) { Write-Host "  [x] $m" -ForegroundColor Red; exit 1 }

Write-Host ""
Write-Host "  ====================================================" -ForegroundColor DarkCyan
Write-Host "   nammy-cli - universal Windows installer"             -ForegroundColor DarkCyan
Write-Host "  ====================================================" -ForegroundColor DarkCyan
Write-Host ""

Info "System: Windows $([Environment]::OSVersion.Version.ToString(3)) · $env:PROCESSOR_ARCHITECTURE"

function Test-Node {
  try {
    $v = (node -p 'process.versions.node.split(".")[0]' 2>$null)
    return ($null -ne $v) -and ([int]$v -ge 18)
  } catch { return $false }
}

if (Test-Node) {
  Ok "Node.js $(node --version) - OK"
} else {
  Warn "Node.js 18+ not found - installing..."
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget install --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements --silent
  } elseif (Get-Command choco -ErrorAction SilentlyContinue) {
    choco install nodejs-lts -y
  } else {
    $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } elseif ([Environment]::Is64BitOperatingSystem) { 'x64' } else { 'x86' }
    $msi = Join-Path $env:TEMP 'node-lts.msi'
    Invoke-WebRequest -Uri "https://nodejs.org/dist/v22.14.0/node-v22.14.0-$arch.msi" -OutFile $msi -UseBasicParsing
    Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn" -Wait
  }
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
  if (Test-Node) { Ok "Node.js $(node --version) installed" }
  else { Fail "Node.js 18+ required. Install from https://nodejs.org and re-run." }
}

# ---- Install from npm if published, else clone/update directly from GitHub --
$NpmPublished = $false
if ($env:NAMMY_FORCE_GITHUB -ne '1' -and (Get-Command npm -ErrorAction SilentlyContinue)) {
  try {
    $null = npm view nammy-cli version 2>$null
    if ($LASTEXITCODE -eq 0) { $NpmPublished = $true }
  } catch { }
}

New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

function Write-Shims {
  $Entry = Join-Path $InstallDir 'bin\nammy'
  $CmdShim = "@echo off`r`nnode `"$Entry`" %*`r`n"
  $Ps1Shim = "& node `"$Entry`" @args`r`nexit `$LASTEXITCODE`r`n"
  Set-Content -Path (Join-Path $BinDir 'nammy.cmd') -Value $CmdShim -Encoding ASCII
  Set-Content -Path (Join-Path $BinDir 'nammy-cli.cmd') -Value $CmdShim -Encoding ASCII
  Set-Content -Path (Join-Path $BinDir 'nammy.ps1') -Value $Ps1Shim -Encoding UTF8
  Set-Content -Path (Join-Path $BinDir 'nammy-cli.ps1') -Value $Ps1Shim -Encoding UTF8
  Ok "Created shims in $BinDir (zero Admin, zero E404)"
}

function Install-FromReleaseZip($Url) {
  Info "Downloading prebuilt release archive ($Url)..."
  $zip = Join-Path $env:TEMP 'nammy-cli-dist.zip'
  Invoke-WebRequest -Uri $Url -OutFile $zip -UseBasicParsing
  if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
  New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
  Expand-Archive -Path $zip -DestinationPath $InstallDir -Force
  if (-not (Test-Path (Join-Path $InstallDir 'bin\nammy')) -and (Test-Path (Join-Path $InstallDir 'dist\bin\nammy'))) {
    Get-ChildItem (Join-Path $InstallDir 'dist') | Move-Item -Destination $InstallDir -Force
    Remove-Item -Force -Recurse (Join-Path $InstallDir 'dist')
  }
  Write-Shims
}

function Install-FromGitHub {
  New-Item -ItemType Directory -Force -Path (Split-Path $InstallDir -Parent) | Out-Null
  if (Get-Command git -ErrorAction SilentlyContinue) {
    if (Test-Path (Join-Path $InstallDir '.git')) {
      Info "Updating existing install in $InstallDir..."
      git -C $InstallDir pull --ff-only
    } else {
      Info "Cloning nammy-cli into $InstallDir..."
      if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
      git clone --depth 1 $RepoUrl $InstallDir
    }
  } else {
    Info "git not found - downloading ZIP archive from GitHub..."
    $zip = Join-Path $env:TEMP 'nammy-cli-main.zip'
    Fail "Failed to download prebuilt release archive from https://github.com/namanharshwal/nammy-cli-releases/releases"
    $extract = Join-Path $env:TEMP 'nammy-cli-extract'
    if (Test-Path $extract) { Remove-Item -Recurse -Force $extract }
    Expand-Archive -Path $zip -DestinationPath $extract -Force
    if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
    Move-Item -Path (Join-Path $extract 'nammy-cli-main') -Destination $InstallDir
  }

  Write-Shims
}

if ($ReleaseTarballUrl) {
  Install-FromReleaseZip $ReleaseTarballUrl
} elseif ($ReleasesRepo) {
  Install-FromReleaseZip "https://github.com/$ReleasesRepo/releases/latest/download/nammy-cli-dist.zip"
} elseif ($NpmPublished) {
  Info "Installing published nammy-cli from npm..."
  npm install -g nammy-cli --no-fund --no-audit
  if ($LASTEXITCODE -ne 0) { Install-FromGitHub }
} else {
  Info "Installing directly from GitHub ($RepoUrl)..."
  Install-FromGitHub
}

# ---- Ensure User PATH contains $BinDir --------------------------------------
$UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $UserPath) { $UserPath = '' }
if ($UserPath.Split(';') -notcontains $BinDir) {
  [Environment]::SetEnvironmentVariable('Path', ($UserPath.TrimEnd(';') + ';' + $BinDir).TrimStart(';'), 'User')
  Warn "Added $BinDir to User PATH. Open a new terminal if 'nammy' is not recognized yet."
}
$env:Path = $BinDir + ';' + $env:Path

if (Get-Command nammy -ErrorAction SilentlyContinue) {
  Ok "nammy-cli ready!"
} else {
  Fail "Open a NEW terminal and run: nammy --version"
}

Write-Host ""
Write-Host "  Installation complete!" -ForegroundColor Green
Write-Host ""
Write-Host "  Quick start (NVIDIA Build - free tier & live model catalog):"
Write-Host "    1. Get your free key at https://build.nvidia.com"
Write-Host "    2. Save it securely:   nammy login nvidia"
Write-Host "    3. Sync live models:   nammy nvidia sync"
Write-Host "    4. Launch workbench:   nammy chat --stream"
Write-Host ""

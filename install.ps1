# ============================================================================
# nammy-cli universal installer - Windows 7/8/10/11 (PowerShell 5.1 & 7+)
#
#   irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
#
# Zero E404, zero Admin required (uses existing Node 18+ or installs LTS),
# pure ASCII / no UTF-8 BOM so Windows PowerShell 5.1 `irm ... | iex` never
# throws "# : The term '#' is not recognized".
# Installs into %USERPROFILE%\.local\share\nammy-cli with shims in
# %USERPROFILE%\.local\bin (added to User PATH automatically).
# ============================================================================
& {
  $ErrorActionPreference = 'Stop'
  try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }

  $RepoUrl           = if ($env:NAMMY_REPO_URL)           { $env:NAMMY_REPO_URL }           else { '' }
  $ReleaseTarballUrl = if ($env:NAMMY_RELEASE_TARBALL_URL) { $env:NAMMY_RELEASE_TARBALL_URL } else { '' }
  $ReleasesRepo      = if ($env:NAMMY_RELEASES_REPO)      { $env:NAMMY_RELEASES_REPO }      else { 'namanharshwal/nammy-cli-releases' }
  $InstallDir        = if ($env:NAMMY_INSTALL_DIR)        { $env:NAMMY_INSTALL_DIR }        else { Join-Path $HOME '.local\share\nammy-cli' }
  $BinDir            = if ($env:NAMMY_BIN_DIR)            { $env:NAMMY_BIN_DIR }            else { Join-Path $HOME '.local\bin' }

  function Info($m) { Write-Host "  [>] $m" -ForegroundColor Cyan }
  function Ok($m)   { Write-Host "  [v] $m" -ForegroundColor Green }
  function Warn($m) { Write-Host "  [!] $m" -ForegroundColor Yellow }
  function Fail($m) { Write-Host "  [x] $m" -ForegroundColor Red; throw $m }

  Write-Host ""
  Write-Host "  ====================================================" -ForegroundColor DarkCyan
  Write-Host "   nammy-cli - universal Windows installer"             -ForegroundColor DarkCyan
  Write-Host "   (c) 2026 Naman Harshwal, Developer & Manager"       -ForegroundColor DarkGray
  Write-Host "  ====================================================" -ForegroundColor DarkCyan
  Write-Host ""

  Info "System: Windows $([Environment]::OSVersion.Version.ToString(3)) | $env:PROCESSOR_ARCHITECTURE"

  function Update-ProcessPath {
    $parts = @()
    foreach ($scope in @('Machine', 'User')) {
      try {
        $raw = [Environment]::GetEnvironmentVariable('Path', $scope)
        if ($raw) { $parts += [Environment]::ExpandEnvironmentVariables($raw) }
      } catch { }
    }
    if ($env:Path) { $parts += $env:Path }
    $seen = @{}
    $merged = New-Object System.Collections.Generic.List[string]
    foreach ($chunk in $parts) {
      foreach ($p in ($chunk -split ';')) {
        $t = $p.Trim()
        if ($t -and -not $seen.ContainsKey($t.ToLowerInvariant())) {
          $seen[$t.ToLowerInvariant()] = $true
          $merged.Add($t)
        }
      }
    }
    $env:Path = ($merged -join ';')
  }

  function Find-NodeExe {
    $cmd = Get-Command node.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd -and $cmd.Source -and (Test-Path $cmd.Source)) { return $cmd.Source }

    $candidates = @()
    if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles 'nodejs\node.exe') }
    if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'nodejs\node.exe') }
    if ($env:LOCALAPPDATA) {
      $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\nodejs\node.exe')
      $candidates += (Join-Path $env:LOCALAPPDATA 'Volta\bin\node.exe')
    }
    if ($env:NVM_SYMLINK) { $candidates += (Join-Path $env:NVM_SYMLINK 'node.exe') }
    if ($env:USERPROFILE) { $candidates += (Join-Path $env:USERPROFILE 'scoop\apps\nodejs-lts\current\node.exe') }
    if ($env:Path) {
      foreach ($p in ($env:Path -split ';')) {
        $t = $p.Trim().Trim('"')
        if ($t) { $candidates += (Join-Path $t 'node.exe') }
      }
    }
    foreach ($cand in $candidates) {
      if ($cand -and (Test-Path $cand)) { return $cand }
    }
    return $null
  }

  function Get-NodeMajor($exePath) {
    if (-not $exePath -or -not (Test-Path $exePath)) { return 0 }
    try {
      $v = (& $exePath -p "process.versions.node.split('.')[0]" 2>$null | Select-Object -First 1)
      $n = 0
      if ([int]::TryParse([string]$v, [ref]$n)) { return $n }
    } catch { }
    return 0
  }

  function Ensure-NodeDirOnPath($exePath) {
    if (-not $exePath) { return }
    $dir = Split-Path $exePath -Parent
    if ($dir -and (($env:Path -split ';') -notcontains $dir)) {
      $env:Path = "$dir;$env:Path"
    }
  }

  Update-ProcessPath
  $script:NodeExe = Find-NodeExe
  $nodeMajor = Get-NodeMajor $script:NodeExe

  if ($nodeMajor -ge 18) {
    Ensure-NodeDirOnPath $script:NodeExe
    $ver = (& $script:NodeExe --version 2>$null | Select-Object -First 1)
    Ok "Node.js $ver - OK ($script:NodeExe)"
  } else {
    Warn "Node.js 18+ not found - installing Node.js LTS..."
    $installedVia = $null
    if (Get-Command winget -ErrorAction SilentlyContinue) {
      try {
        & winget install --id OpenJS.NodeJS.LTS --exact --accept-source-agreements --accept-package-agreements --silent
        if ($LASTEXITCODE -eq 0) { $installedVia = 'winget' }
      } catch { }
      Update-ProcessPath
      $script:NodeExe = Find-NodeExe
      $nodeMajor = Get-NodeMajor $script:NodeExe
    }
    if ($nodeMajor -lt 18 -and (Get-Command choco -ErrorAction SilentlyContinue)) {
      try {
        & choco install nodejs-lts -y
        if ($LASTEXITCODE -eq 0) { $installedVia = 'choco' }
      } catch { }
      Update-ProcessPath
      $script:NodeExe = Find-NodeExe
      $nodeMajor = Get-NodeMajor $script:NodeExe
    }
    if ($nodeMajor -lt 18) {
      try {
        $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } elseif ([Environment]::Is64BitOperatingSystem) { 'x64' } else { 'x86' }
        $msi = Join-Path $env:TEMP 'node-lts.msi'
        Info "Downloading official Node.js LTS MSI ($arch)..."
        Invoke-WebRequest -Uri "https://nodejs.org/dist/v22.14.0/node-v22.14.0-$arch.msi" -OutFile $msi -UseBasicParsing
        $proc = Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait -PassThru
        if ($proc.ExitCode -eq 0) { $installedVia = 'msi' }
      } catch { }
      Update-ProcessPath
      $script:NodeExe = Find-NodeExe
      $nodeMajor = Get-NodeMajor $script:NodeExe
    }
    if ($nodeMajor -ge 18) {
      Ensure-NodeDirOnPath $script:NodeExe
      $ver = (& $script:NodeExe --version 2>$null | Select-Object -First 1)
      Ok "Node.js $ver installed ($script:NodeExe)"
    } else {
      Fail "Node.js 18+ was installed but not detected yet. Open a NEW PowerShell window and re-run this exact command."
    }
  }

  # ---- Install from npm if published, else release zip / GitHub ------------
  $NpmPublished = $false
  if ($env:NAMMY_FORCE_GITHUB -ne '1' -and -not $ReleaseTarballUrl -and -not $ReleasesRepo -and (Get-Command npm -ErrorAction SilentlyContinue)) {
    try {
      $null = & npm view nammy-cli version 2>$null
      if ($LASTEXITCODE -eq 0) { $NpmPublished = $true }
    } catch { }
  }

  New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

  function Write-Utf8NoBom($path, $text) {
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
  }

  function Write-Shims {
    $Entry = Join-Path $InstallDir 'bin\nammy'
    $FallbackNode = if ($script:NodeExe) { $script:NodeExe } else { 'node' }
    $CmdShim = "@echo off`r`nwhere node >nul 2>nul && (node `"$Entry`" %*) || (`"$FallbackNode`" `"$Entry`" %*)`r`n"
    $Ps1Shim = "`$n = (Get-Command node.exe -ErrorAction SilentlyContinue | Select-Object -First 1).Source`r`nif (-not `$n) { `$n = '$FallbackNode' }`r`n& `$n '$Entry' @args`r`nexit `$LASTEXITCODE`r`n"
    Write-Utf8NoBom (Join-Path $BinDir 'nammy.cmd') $CmdShim
    Write-Utf8NoBom (Join-Path $BinDir 'nammy-cli.cmd') $CmdShim
    Write-Utf8NoBom (Join-Path $BinDir 'nammy.ps1') $Ps1Shim
    Write-Utf8NoBom (Join-Path $BinDir 'nammy-cli.ps1') $Ps1Shim
    Ok "Created shims in $BinDir (nammy-cli and nammy ready immediately)"
  }

  function Install-FromReleaseZip($Url) {
    Info "Downloading prebuilt release archive ($Url)..."
    $zip = Join-Path $env:TEMP 'nammy-cli-dist.zip'
    try {
      Invoke-WebRequest -Uri $Url -OutFile $zip -UseBasicParsing
    } catch {
      $msg = $_.Exception.Message
      if ($msg -match '404') {
        Fail "Release archive not found (404) at $Url. Publish GitHub Release v2.1.0 with nammy-cli-dist.zip and SHA256SUMS.txt, then re-run."
      }
      Fail "Failed to download release archive from $Url : $msg"
    }
    if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    Expand-Archive -Path $zip -DestinationPath $InstallDir -Force
    Remove-Item -Force -ErrorAction SilentlyContinue $zip
    if (-not (Test-Path (Join-Path $InstallDir 'bin\nammy')) -and (Test-Path (Join-Path $InstallDir 'dist\bin\nammy'))) {
      Get-ChildItem (Join-Path $InstallDir 'dist') | Move-Item -Destination $InstallDir -Force
      Remove-Item -Force -Recurse (Join-Path $InstallDir 'dist')
    }
    if (-not (Test-Path (Join-Path $InstallDir 'bin\nammy'))) {
      Fail "Archive extracted cleanly but bin\nammy is missing inside $InstallDir."
    }
    Write-Shims
  }

  function Install-FromGitHub {
    New-Item -ItemType Directory -Force -Path (Split-Path $InstallDir -Parent) | Out-Null
    if (Get-Command git -ErrorAction SilentlyContinue) {
      if (Test-Path (Join-Path $InstallDir '.git')) {
        Info "Updating existing install in $InstallDir..."
        & git -C $InstallDir pull --ff-only
      } else {
        Info "Cloning nammy-cli into $InstallDir..."
        if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
        & git clone --depth 1 $RepoUrl $InstallDir
      }
    } else {
      Info "git not found - downloading ZIP archive from GitHub..."
      $zip = Join-Path $env:TEMP 'nammy-cli-main.zip'
      Fail "Failed to download prebuilt release archive from https://github.com/namanharshwal/nammy-cli-releases/releases"
      $extract = Join-Path $env:TEMP 'nammy-cli-extract'
      if (Test-Path $extract) { Remove-Item -Recurse -Force $extract }
      Expand-Archive -Path $zip -DestinationPath $extract -Force
      Remove-Item -Force -ErrorAction SilentlyContinue $zip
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
    & npm install -g nammy-cli --no-fund --no-audit
    if ($LASTEXITCODE -ne 0) { Install-FromGitHub }
  } else {
    Info "Installing directly from GitHub ($RepoUrl)..."
    Install-FromGitHub
  }

  # ---- Ensure User PATH contains $BinDir ------------------------------------
  $UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (-not $UserPath) { $UserPath = '' }
  if (($UserPath -split ';') -notcontains $BinDir) {
    [Environment]::SetEnvironmentVariable('Path', ($UserPath.TrimEnd(';') + ';' + $BinDir).TrimStart(';'), 'User')
    Warn "Added $BinDir to User PATH (applies permanently to all new terminals)."
  }
  if (($env:Path -split ';') -notcontains $BinDir) {
    $env:Path = "$BinDir;$env:Path"
  }

  # ---- Detect real Python 3 (skip WindowsApps Store stub) for CAD/Mesh ------
  function Find-RealPython {
    $cands = @()
    $pyRoots = @((Join-Path $env:LOCALAPPDATA 'Programs\Python'), 'C:\', 'C:\Program Files')
    foreach ($root in $pyRoots) {
      if ($root -and (Test-Path $root)) {
        Get-ChildItem -Path $root -Directory -Filter 'Python3*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending | ForEach-Object {
          $exe = Join-Path $_.FullName 'python.exe'
          if (Test-Path $exe) { $cands += $exe }
        }
      }
    }
    foreach ($cmd in @('py', 'python3', 'python')) {
      $g = Get-Command $cmd -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($g -and $g.Source -and ($g.Source -notmatch 'WindowsApps')) { $cands += $g.Source }
    }
    foreach ($exe in $cands) {
      try {
        $argsList = if ($exe -match 'py\.exe$') { @('-3', '-c', 'import sys; print(sys.executable)') } else { @('-c', 'import sys; print(sys.executable)') }
        $real = (& $exe @argsList 2>$null | Select-Object -Last 1)
        if ($real -and ($real -notmatch 'WindowsApps') -and (Test-Path $real)) { return $real.Trim() }
      } catch {}
    }
    return $null
  }

  $RealPy = Find-RealPython
  if (-not $RealPy -and (Get-Command winget -ErrorAction SilentlyContinue)) {
    Warn "Real Python 3 not found (needed for SolidWorks/CAD/Mesh) - installing Python 3.12..."
    & winget install --id Python.Python.3.12 -e --source winget --silent --accept-package-agreements --accept-source-agreements 2>$null | Out-Null
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    $RealPy = Find-RealPython
  }
  if ($RealPy) {
    Ok "Python 3 ready ($RealPy)"
    & $RealPy -c "import win32com" 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
      Info "Installing pywin32 for SolidWorks/CAD automation..."
      & $RealPy -m pip install --quiet --disable-pip-version-check pywin32 pillow numpy 2>$null | Out-Null
    }
  } else {
    Warn "Optional: install Python 3.12 for SolidWorks/CAD/Mesh: winget install --id Python.Python.3.12 -e --source winget"
  }

  $verOut = (& (Join-Path $BinDir 'nammy-cli.ps1') --version 2>$null | Select-Object -Last 2)
  if ($verOut) {
    Ok "nammy-cli ready right now!"
  } else {
    Warn "Open a NEW terminal and run: nammy-cli --version"
  }

  Write-Host ""
  Write-Host "  Installation complete!" -ForegroundColor Green
  Write-Host ""
  Write-Host "  Quick start (NVIDIA Build - free tier & live model catalog):"
  Write-Host "    1. Get your free key at https://build.nvidia.com"
  Write-Host "    2. Save it securely:   nammy-cli login nvidia"
  Write-Host "    3. Sync live models:   nammy-cli nvidia sync"
  Write-Host "    4. Start chatting:     nammy-cli"
  Write-Host ""
}

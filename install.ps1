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

  function Invoke-NativeQuiet([scriptblock]$Block) {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $script:NativeExit = 0
    try {
      $out = & $Block 2>$null
      $script:NativeExit = $LASTEXITCODE
      return $out
    } catch {
      $script:NativeExit = if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { $LASTEXITCODE } else { 1 }
      return $null
    } finally {
      $ErrorActionPreference = $prevEap
    }
  }

  function Get-NodeMajor($exePath) {
    if (-not $exePath -or -not (Test-Path $exePath)) { return 0 }
    try {
      $v = (Invoke-NativeQuiet { & $exePath -p "process.versions.node.split('.')[0]" } | Select-Object -First 1)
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
    $ver = (Invoke-NativeQuiet { & $script:NodeExe --version } | Select-Object -First 1)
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
    $null = Invoke-NativeQuiet { & npm view nammy-cli version }
    if ($script:NativeExit -eq 0) { $NpmPublished = $true }
  }

  New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

  function Write-Utf8NoBom($path, $text) {
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
  }

  function Write-Shims {
    $Entry = Join-Path $InstallDir 'bin\nammy'
    $FallbackNode = if ($script:NodeExe) { $script:NodeExe } else { 'node' }
    $RepairCmd = "irm https://raw.githubusercontent.com/$ReleasesRepo/main/install.ps1 ^| iex"
    $CmdShim = "@echo off`r`nset `"NAMMY_ENTRY=$Entry`"`r`nset `"NAMMY_FALLBACK_NODE=$FallbackNode`"`r`nif not exist `"%NAMMY_ENTRY%`" (`r`n  echo [nammy-cli] ERROR: Installation file missing: `"%NAMMY_ENTRY%`"`r`n  echo [nammy-cli] Repair in one command: $RepairCmd`r`n  exit /b 1`r`n)`r`nwhere node >nul 2>nul`r`nif %ERRORLEVEL% EQU 0 (`r`n  node `"%NAMMY_ENTRY%`" %*`r`n) else (`r`n  `"%NAMMY_FALLBACK_NODE%`" `"%NAMMY_ENTRY%`" %*`r`n)`r`n"
    Write-Utf8NoBom (Join-Path $BinDir 'nammy.cmd') $CmdShim
    Write-Utf8NoBom (Join-Path $BinDir 'nammy-cli.cmd') $CmdShim
    # Remove any legacy .ps1 shims so Windows PowerShell's default Restricted
    # ExecutionPolicy never blocks `nammy` or `nammy-cli` with PSSecurityException.
    Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $BinDir 'nammy.ps1'), (Join-Path $BinDir 'nammy-cli.ps1')
    Ok "Created shims in $BinDir (nammy-cli and nammy ready immediately)"
  }

  function Copy-FileAtomicRetry($src, $dst) {
    $dstParent = Split-Path $dst -Parent
    if ($dstParent -and -not (Test-Path $dstParent)) {
      New-Item -ItemType Directory -Force -Path $dstParent | Out-Null
    }
    $tmp = "$dst.nammy-tmp-$PID"
    for ($attempt = 0; $attempt -lt 6; $attempt++) {
      try {
        [System.IO.File]::Copy($src, $tmp, $true)
        if (Test-Path $dst) {
          try {
            [System.IO.File]::Replace($tmp, $dst, $null)
          } catch {
            [System.IO.File]::Copy($src, $dst, $true)
            Remove-Item -Force -ErrorAction SilentlyContinue $tmp
          }
        } else {
          [System.IO.File]::Move($tmp, $dst)
        }
        return
      } catch {
        Remove-Item -Force -ErrorAction SilentlyContinue $tmp
        if ($attempt -eq 5) { throw }
        Start-Sleep -Milliseconds (100 * ($attempt + 1))
      }
    }
  }

  function Install-FromReleaseZip($Url) {
    if ($Url -notmatch '^https://') {
      Fail "Refusing insecure (non-HTTPS) release URL: $Url"
    }
    $cb = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    $dlHeaders = @{ 'Cache-Control' = 'no-cache, no-store, max-age=0'; 'Pragma' = 'no-cache' }
    $dlUrl = if ($Url -match '\?') { "$Url&cb=$cb" } else { "$Url?cb=$cb" }
    Info "Downloading prebuilt release archive ($Url)..."
    $tempRoot = Join-Path $env:TEMP ("nammy-cli-inst-" + $PID + "-" + $cb)
    New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null
    $zip = Join-Path $tempRoot 'nammy-cli-dist.zip'
    $sumsFile = Join-Path $tempRoot 'SHA256SUMS.txt'
    $stageDir = Join-Path $tempRoot 'stage'
    try {
      try {
        Invoke-WebRequest -Uri $dlUrl -OutFile $zip -Headers $dlHeaders -UseBasicParsing
      } catch {
        $msg = $_.Exception.Message
        if ($msg -match '404') {
          Fail "Release archive not found (404) at $Url. Publish the latest GitHub Release with nammy-cli-dist.zip and SHA256SUMS.txt, then re-run."
        }
        Fail "Failed to download release archive from $Url : $msg"
      }

      # Strict SHA-256 verification BEFORE extraction (never wipe existing install first!)
      $zipSha = (Get-FileHash -Path $zip -Algorithm SHA256).Hash.ToLowerInvariant()
      $archiveName = ([Uri]$Url).Segments[-1]
      if (-not $archiveName) { $archiveName = 'nammy-cli-dist.zip' }
      $sumsBaseUrl = ($Url -replace '/[^/?#]+(\?.*)?$', '/SHA256SUMS.txt')
      $sumsUrl = if ($sumsBaseUrl -match '\?') { "$sumsBaseUrl&cb=$cb" } else { "$sumsBaseUrl?cb=$cb" }
      $expectedSha = ''
      try {
        Invoke-WebRequest -Uri $sumsUrl -OutFile $sumsFile -Headers $dlHeaders -UseBasicParsing
        foreach ($line in (Get-Content -Path $sumsFile)) {
          if ($line -match '^([a-fA-F0-9]{64})\s+\*?(.+)$') {
            $entryName = $Matches[2].Trim()
            if ($entryName -eq $archiveName -or $entryName -eq 'nammy-cli-dist.zip') {
              $expectedSha = $Matches[1].ToLowerInvariant()
              break
            }
          }
        }
      } catch {
        if ($Url -match '^https://github\.com/') {
          Fail "Could not download SHA256SUMS.txt from $sumsBaseUrl. Refusing unverified installation."
        }
      }
      if (-not $expectedSha -and $Url -match '^https://github\.com/') {
        Fail "SHA256SUMS.txt did not contain a valid checksum for $archiveName. Refusing unverified installation."
      }
      if ($expectedSha -and ($zipSha -ne $expectedSha)) {
        Fail "SHA-256 mismatch for $archiveName (expected $expectedSha, got $zipSha). Installation aborted."
      }
      if ($expectedSha) {
        Ok ("Verified SHA-256 (" + $zipSha.Substring(0, 12) + "...)")
      }

      # Pre-extraction Zip Slip validation + fast direct ZipFile extraction
      Add-Type -AssemblyName System.IO.Compression.FileSystem
      New-Item -ItemType Directory -Force -Path $stageDir | Out-Null
      $fullStage = [System.IO.Path]::GetFullPath($stageDir)
      $zObj = [System.IO.Compression.ZipFile]::OpenRead($zip)
      try {
        foreach ($entry in $zObj.Entries) {
          $norm = $entry.FullName -replace '\\', '/'
          if ($norm -match '^/' -or $norm -match '^[A-Za-z]:' -or (($norm -split '/') -contains '..')) {
            Fail "Refusing archive with unsafe entry path: $($entry.FullName)"
          }
        }
        foreach ($entry in $zObj.Entries) {
          $fp = [System.IO.Path]::GetFullPath((Join-Path $fullStage $entry.FullName))
          if (-not $fp.StartsWith($fullStage, [System.StringComparison]::OrdinalIgnoreCase)) {
            Fail "Refusing unsafe zip entry path: $($entry.FullName)"
          }
          if ([string]::IsNullOrEmpty($entry.Name)) {
            [void][System.IO.Directory]::CreateDirectory($fp)
          } else {
            [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($fp))
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $fp, $true)
          }
        }
      } finally {
        $zObj.Dispose()
      }

      if (-not (Test-Path (Join-Path $stageDir 'bin\nammy')) -and (Test-Path (Join-Path $stageDir 'dist\bin\nammy'))) {
        Get-ChildItem (Join-Path $stageDir 'dist') | Move-Item -Destination $stageDir -Force
        Remove-Item -Force -Recurse (Join-Path $stageDir 'dist')
      }
      if (-not (Test-Path (Join-Path $stageDir 'bin\nammy')) -or -not (Test-Path (Join-Path $stageDir 'package.json'))) {
        Fail "Archive extracted cleanly but bin\nammy or package.json is missing inside staged install."
      }
      Write-Utf8NoBom (Join-Path $stageDir '.release-sha256') "$zipSha`n"

      # Safe in-place atomic file overlay (NEVER Move-Item $InstallDir away on Windows,
      # so Defender/open handles can never leave %USERPROFILE%\.local\share\nammy-cli deleted!).
      New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
      $stagePrefix = ([System.IO.Path]::GetFullPath($stageDir)).TrimEnd('\') + '\'
      $allFiles = Get-ChildItem -Path $stageDir -Recurse -File -Force
      $criticalRel = @('package.json', 'bin\nammy', '.release-sha256')
      $validRel = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

      foreach ($f in $allFiles) {
        $rel = $f.FullName.Substring($stagePrefix.Length)
        [void]$validRel.Add($rel)
        if ($criticalRel -contains $rel) { continue }
        Copy-FileAtomicRetry $f.FullName (Join-Path $InstallDir $rel)
      }
      foreach ($rel in $criticalRel) {
        $s = Join-Path $stageDir $rel
        if (Test-Path $s) {
          Copy-FileAtomicRetry $s (Join-Path $InstallDir $rel)
        }
      }

      if (-not (Test-Path (Join-Path $InstallDir 'bin\nammy')) -or -not (Test-Path (Join-Path $InstallDir 'package.json'))) {
        Fail "Post-install verification failed: bin\nammy or package.json missing in $InstallDir."
      }

      # Clean up stale files removed in newer versions + any orphaned .bak-* folders from old installers
      $instPrefix = ([System.IO.Path]::GetFullPath($InstallDir)).TrimEnd('\') + '\'
      Get-ChildItem -Path $InstallDir -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
        $rel = $_.FullName.Substring($instPrefix.Length)
        if ($rel -notmatch '^(\.git|node_modules)\\' -and -not $validRel.Contains($rel) -and $_.Name -notmatch '\.nammy-tmp-') {
          Remove-Item -Force -ErrorAction SilentlyContinue $_.FullName
        }
      }
      $parentDir = Split-Path $InstallDir -Parent
      $baseName = Split-Path $InstallDir -Leaf
      if ($parentDir -and (Test-Path $parentDir)) {
        Get-ChildItem -Path $parentDir -Directory -Force -ErrorAction SilentlyContinue | Where-Object {
          $_.Name -like "$baseName.bak-*" -or $_.Name -like "$baseName.stage-*" -or $_.Name -like '.nammy-cli-update-*'
        } | ForEach-Object {
          Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $_.FullName
        }
      }

      Write-Shims
    } finally {
      Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $tempRoot
    }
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
      Fail "git not found and no public release archive available."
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
        # Prefer Python 3.12/3.11/3.10 for reliable faster-whisper/ctranslate2 & pywin32 wheels
        foreach ($preferred in @('Python312', 'Python311', 'Python310', 'Python313', 'Python314')) {
          $prefExe = Join-Path (Join-Path $root $preferred) 'python.exe'
          if (Test-Path $prefExe) { $cands += $prefExe }
        }
        Get-ChildItem -Path $root -Directory -Filter 'Python3*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending | ForEach-Object {
          $exe = Join-Path $_.FullName 'python.exe'
          if ((Test-Path $exe) -and ($cands -notcontains $exe)) { $cands += $exe }
        }
      }
    }
    foreach ($cmd in @('py', 'python3', 'python')) {
      $g = Get-Command $cmd -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($g -and $g.Source -and ($g.Source -notmatch 'WindowsApps')) { $cands += $g.Source }
    }
    foreach ($exe in $cands) {
      $argsList = if ($exe -match 'py\.exe$') { @('-3', '-c', 'import sys; print(sys.executable)') } else { @('-c', 'import sys; print(sys.executable)') }
      $real = (Invoke-NativeQuiet { & $exe @argsList } | Select-Object -Last 1)
      if ($script:NativeExit -eq 0 -and $real -and ($real -notmatch 'WindowsApps') -and (Test-Path ([string]$real).Trim())) { return ([string]$real).Trim() }
    }
    return $null
  }

  $RealPy = Find-RealPython
  if (-not $RealPy -and (Get-Command winget -ErrorAction SilentlyContinue)) {
    Warn "Real Python 3 not found (needed for SolidWorks/CAD/Mesh) - installing Python 3.12..."
    $null = Invoke-NativeQuiet { & winget install --id Python.Python.3.12 -e --source winget --silent --accept-package-agreements --accept-source-agreements }
    Update-ProcessPath
    $RealPy = Find-RealPython
  }
  if ($RealPy) {
    Ok "Python 3 ready ($RealPy)"
    $null = Invoke-NativeQuiet { & $RealPy -c "import win32com" }
    if ($script:NativeExit -ne 0) {
      Info "Installing pywin32, pillow, and numpy for SolidWorks/CAD/Mesh automation..."
      $null = Invoke-NativeQuiet { & $RealPy -m pip install --quiet --disable-pip-version-check pywin32 pillow numpy }
      if ($script:NativeExit -ne 0) {
        Warn "Optional CAD Python packages could not be installed on this Python version (pywin32/pillow/numpy may need Python 3.12). Core nammy-cli works normally."
      }
    }
    if ($env:NAMMY_SKIP_VOICE -ne '1') {
      $null = Invoke-NativeQuiet { & $RealPy -c "import faster_whisper, edge_tts" }
      if ($script:NativeExit -ne 0) {
        Info "Installing mandatory /nammy voice engine (faster-whisper + edge-tts, ~268 MB)..."
        $null = Invoke-NativeQuiet { & $RealPy -m pip install --upgrade --disable-pip-version-check faster-whisper edge-tts }
        if ($script:NativeExit -eq 0) {
          Ok "/nammy neural voice packages installed (faster-whisper + edge-tts)"
        } else {
          Warn "Voice packages install incomplete (Python 3.12 recommended). Running /nammy will retry automatically."
        }
      } else {
        Ok "/nammy neural voice packages ready (faster-whisper + edge-tts)"
      }
    }
  } else {
    Warn "Optional: install Python 3.12 for SolidWorks/CAD/Mesh and /nammy voice: winget install --id Python.Python.3.12 -e --source winget"
  }

  if ($env:NAMMY_SKIP_VOICE -ne '1') {
    $hasFfmpeg = [bool](Get-Command ffmpeg -ErrorAction SilentlyContinue)
    $hasFfplay = [bool](Get-Command ffplay -ErrorAction SilentlyContinue)
    if ((-not $hasFfmpeg -or -not $hasFfplay) -and (Get-Command winget -ErrorAction SilentlyContinue)) {
      Info "Installing FFmpeg + FFprobe + FFplay via winget for /nammy voice..."
      $null = Invoke-NativeQuiet { & winget install --id Gyan.FFmpeg -e --source winget --silent --accept-package-agreements --accept-source-agreements }
      Update-ProcessPath
      if ((Get-Command ffmpeg -ErrorAction SilentlyContinue) -and (Get-Command ffplay -ErrorAction SilentlyContinue)) {
        Ok "FFmpeg + FFplay ready for /nammy neural voice"
      } else {
        Warn "Restart your terminal so ffmpeg/ffplay appear on PATH (needed for /nammy voice)."
      }
    }
  }

  $verOut = (Invoke-NativeQuiet { & (Join-Path $BinDir 'nammy-cli.cmd') --version } | Select-Object -Last 2)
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

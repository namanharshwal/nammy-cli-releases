# ============================================================================
# nammy-cli universal installer - Windows 7/8/10/11 (PowerShell 5.1 & 7+)
#
#   irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
#
# Lightweight core-only (~1.1 MB dl / ~4 MB disk):
#   $env:NAMMY_SKIP_VOICE='1'; irm https://raw.githubusercontent.com/namanharshwal/nammy-cli-releases/main/install.ps1 | iex
#
# Optional env flags:
#   NAMMY_SKIP_VOICE=1   Skip /nammy voice engine (~128 MB dl / ~450 MB disk)
#   NAMMY_SKIP_CAD=1     Skip optional pywin32/pillow/numpy CAD deps (~90 MB disk)
#   NAMMY_DRY_RUN=1      Show exact storage breakdown without modifying disk
#   NAMMY_VERBOSE=1      Stream full winget/pip output instead of logging
#   NAMMY_UNINSTALL=1    Remove nammy-cli + shims (add NAMMY_PURGE=1 for all data)
#
# Pure ASCII / zero UTF-8 BOM / CRLF for Windows PowerShell 5.1 compatibility.
# Safe in-place atomic file overlay (never Move-Item deletes live install).
# ============================================================================
& {
  $ErrorActionPreference = 'Stop'
  try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }

  $RepoUrl           = if ($env:NAMMY_REPO_URL)           { $env:NAMMY_REPO_URL }           else { '' }
  $ReleaseTarballUrl = if ($env:NAMMY_RELEASE_TARBALL_URL) { $env:NAMMY_RELEASE_TARBALL_URL } else { '' }
  $ReleasesRepo      = if ($env:NAMMY_RELEASES_REPO)      { $env:NAMMY_RELEASES_REPO }      else { 'namanharshwal/nammy-cli-releases' }
  $InstallDir        = if ($env:NAMMY_INSTALL_DIR)        { $env:NAMMY_INSTALL_DIR }        else { Join-Path $HOME '.local\share\nammy-cli' }
  $BinDir            = if ($env:NAMMY_BIN_DIR)            { $env:NAMMY_BIN_DIR }            else { Join-Path $HOME '.local\bin' }
  $DataDir           = if ($env:NAMMY_DATA_DIR)           { $env:NAMMY_DATA_DIR }           else { Join-Path $HOME '.nammy-cli' }
  $SkipVoice         = ($env:NAMMY_SKIP_VOICE -eq '1')
  $SkipCad           = ($env:NAMMY_SKIP_CAD -eq '1')
  $DryRun            = ($env:NAMMY_DRY_RUN -eq '1')
  $VerboseMode       = ($env:NAMMY_VERBOSE -eq '1')
  $DoUninstall       = ($env:NAMMY_UNINSTALL -eq '1')
  $DoPurge           = ($env:NAMMY_PURGE -eq '1')
  $InstallLog        = Join-Path $DataDir 'install.log'

  function Info($m) { Write-Host "  [>] $m" -ForegroundColor Cyan }
  function Ok($m)   { Write-Host "  [v] $m" -ForegroundColor Green }
  function Warn($m) { Write-Host "  [!] $m" -ForegroundColor Yellow }
  function Fail($m) { Write-Host "  [x] $m" -ForegroundColor Red; throw $m }

  if ($DoUninstall) {
    Info "Uninstalling nammy-cli from user space..."
    Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $BinDir 'nammy.cmd'), (Join-Path $BinDir 'nammy-cli.cmd'), (Join-Path $BinDir 'nammy.ps1'), (Join-Path $BinDir 'nammy-cli.ps1')
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $InstallDir
    if ($DoPurge) {
      Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $DataDir
      Ok "Removed nammy-cli, shims, and $DataDir."
    } else {
      Ok "Removed nammy-cli and shims (kept $DataDir; set NAMMY_PURGE=1 to delete data)."
    }
    return
  }

  New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
  [System.IO.File]::WriteAllText($InstallLog, '', (New-Object System.Text.UTF8Encoding($false)))

  Write-Host ""
  Write-Host "  ====================================================" -ForegroundColor DarkCyan
  Write-Host "   nammy-cli - universal Windows installer"             -ForegroundColor DarkCyan
  Write-Host "   (c) 2026 Naman Harshwal, Developer & Manager"       -ForegroundColor DarkGray
  Write-Host "  ====================================================" -ForegroundColor DarkCyan
  Write-Host ""

  Info "System : Windows $([Environment]::OSVersion.Version.ToString(3)) | $env:PROCESSOR_ARCHITECTURE"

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

  function Invoke-NativeQuiet([scriptblock]$Block) {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $script:NativeExit = 0
    try {
      $out = & $Block 2>&1
      $script:NativeExit = $LASTEXITCODE
      return $out
    } catch {
      $script:NativeExit = if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { $LASTEXITCODE } else { 1 }
      return $null
    } finally {
      $ErrorActionPreference = $prevEap
    }
  }

  function Invoke-Logged($Label, [scriptblock]$Block) {
    if ($VerboseMode) {
      & $Block
      return ($LASTEXITCODE -eq 0)
    }
    $out = Invoke-NativeQuiet $Block
    if ($out) {
      $txt = ($out | Out-String)
      [System.IO.File]::AppendAllText($InstallLog, "=== $Label ===`r`n$txt`r`n", (New-Object System.Text.UTF8Encoding($false)))
    }
    if ($script:NativeExit -ne 0) {
      Warn "$Label incomplete (see $InstallLog)."
      return $false
    }
    return $true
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
    foreach ($cand in $candidates) {
      if ($cand -and (Test-Path $cand)) { return $cand }
    }
    return $null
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

  function Find-RealPython {
    $cands = @()
    $pyRoots = @((Join-Path $env:LOCALAPPDATA 'Programs\Python'), 'C:\', 'C:\Program Files')
    foreach ($root in $pyRoots) {
      if ($root -and (Test-Path $root)) {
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

  # ---- PREFLIGHT STORAGE BREAKDOWN & FREE-DISK CHECK -----------------------
  Update-ProcessPath
  $script:NodeExe = Find-NodeExe
  $nodeMajor = Get-NodeMajor $script:NodeExe
  $RealPy = Find-RealPython
  $needNode = ($nodeMajor -lt 18)
  $needPy = (-not $RealPy) -and ((-not $SkipCad) -or (-not $SkipVoice))
  $needCad = $false
  $needVoicePy = $false
  $needFfmpeg = $false
  if (-not $SkipCad -and $RealPy) {
    $null = Invoke-NativeQuiet { & $RealPy -c "import win32com, PIL, numpy" }
    if ($script:NativeExit -ne 0) { $needCad = $true }
  } elseif (-not $SkipCad -and -not $RealPy) {
    $needCad = $true
  }
  if (-not $SkipVoice) {
    if ($RealPy) {
      $null = Invoke-NativeQuiet { & $RealPy -c "import faster_whisper, edge_tts" }
      if ($script:NativeExit -ne 0) { $needVoicePy = $true }
    } else {
      $needVoicePy = $true
    }
    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue) -or -not (Get-Command ffplay -ErrorAction SilentlyContinue)) {
      $needFfmpeg = $true
    }
  }

  $estDlMb = 1
  $estDiskMb = 4
  $nodeNote = 'already installed (0 MB)'
  if ($needNode) { $estDlMb += 30; $estDiskMb += 95; $nodeNote = '~30 MB dl / ~95 MB disk' }
  $pyNote = if ($RealPy) { 'already installed (0 MB)' } else { 'skipped' }
  if ($needPy) { $estDlMb += 26; $estDiskMb += 110; $pyNote = '~26 MB dl / ~110 MB disk (Python 3.12)' }
  $cadNote = 'skipped (NAMMY_SKIP_CAD=1)'
  if (-not $SkipCad) {
    if ($needCad) { $estDlMb += 25; $estDiskMb += 90; $cadNote = '~25 MB dl / ~90 MB disk (pywin32/pillow/numpy)' }
    else { $cadNote = 'already installed (0 MB)' }
  }
  $voiceNote = 'skipped (NAMMY_SKIP_VOICE=1)'
  $ffNote = 'skipped (NAMMY_SKIP_VOICE=1)'
  if (-not $SkipVoice) {
    if ($needVoicePy) { $estDlMb += 128; $estDiskMb += 450; $voiceNote = '~128 MB dl / ~450 MB disk (faster-whisper + edge-tts)' }
    else { $voiceNote = 'already installed (0 MB)' }
    if ($needFfmpeg) { $estDlMb += 90; $estDiskMb += 280; $ffNote = '~90 MB dl / ~280 MB disk (FFmpeg + FFplay)' }
    else { $ffNote = 'already installed (0 MB)' }
  }

  $freeMb = 0
  try {
    $drvName = ([System.IO.Path]::GetPathRoot($HOME)).TrimEnd('\').TrimEnd(':')
    $drv = Get-PSDrive -Name $drvName -ErrorAction SilentlyContinue
    if ($drv -and $drv.Free) { $freeMb = [int][Math]::Floor($drv.Free / 1MB) }
  } catch { }

  Write-Host ""
  Write-Host "  Storage & Installation Plan" -ForegroundColor White
  Write-Host "    - nammy-cli core   : ~1.1 MB dl / ~3.6 MB disk  -> $InstallDir"
  Write-Host "    - Node.js 22 LTS   : $nodeNote"
  Write-Host "    - Python 3.12      : $pyNote"
  Write-Host "    - CAD Python deps  : $cadNote"
  Write-Host "    - FFmpeg / FFplay  : $ffNote"
  Write-Host "    - /nammy voice env : $voiceNote"
  Write-Host "    - On-demand later  : Whisper STT model (~75-150 MB on first /nammy listen)" -ForegroundColor DarkGray
  Write-Host "    - Optional video   : Local AI video env (~5 GB, NOT installed here)" -ForegroundColor DarkGray
  $freeTxt = if ($freeMb -gt 0) { " (Free: $freeMb MB)" } else { '' }
  Write-Host "    Estimated total    : ~$estDlMb MB download | ~$estDiskMb MB disk space$freeTxt" -ForegroundColor White
  if (-not $SkipVoice -and $needVoicePy) {
    Write-Host "    Tip for tiny ~4 MB core-only install: set `$env:NAMMY_SKIP_VOICE='1' before running." -ForegroundColor DarkGray
  }
  Write-Host "    Full install log   : $InstallLog (set `$env:NAMMY_VERBOSE='1' to stream live)" -ForegroundColor DarkGray
  Write-Host ""

  if ($freeMb -gt 0 -and $freeMb -lt ($estDiskMb + 50)) {
    Fail "Insufficient disk space ($freeMb MB free, need ~$($estDiskMb + 50) MB). Free space or set NAMMY_SKIP_VOICE=1."
  }
  if ($DryRun) {
    Ok "Dry run complete - no changes made."
    return
  }

  # ---- 1. Ensure Node.js 18+ -----------------------------------------------
  if ($nodeMajor -ge 18) {
    Ensure-NodeDirOnPath $script:NodeExe
    $ver = (Invoke-NativeQuiet { & $script:NodeExe --version } | Select-Object -First 1)
    Ok "Node.js $ver ready"
  } else {
    Warn "Node.js 18+ not found - installing Node.js LTS..."
    if (Get-Command winget -ErrorAction SilentlyContinue) {
      $null = Invoke-Logged 'winget nodejs' { & winget install --id OpenJS.NodeJS.LTS --exact --accept-source-agreements --accept-package-agreements --silent }
      Update-ProcessPath; $script:NodeExe = Find-NodeExe; $nodeMajor = Get-NodeMajor $script:NodeExe
    }
    if ($nodeMajor -lt 18 -and (Get-Command choco -ErrorAction SilentlyContinue)) {
      $null = Invoke-Logged 'choco nodejs' { & choco install nodejs-lts -y }
      Update-ProcessPath; $script:NodeExe = Find-NodeExe; $nodeMajor = Get-NodeMajor $script:NodeExe
    }
    if ($nodeMajor -lt 18) {
      try {
        $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } elseif ([Environment]::Is64BitOperatingSystem) { 'x64' } else { 'x86' }
        $msi = Join-Path $env:TEMP 'node-lts.msi'
        Info "Downloading official Node.js LTS MSI ($arch)..."
        Invoke-WebRequest -Uri "https://nodejs.org/dist/v22.14.0/node-v22.14.0-$arch.msi" -OutFile $msi -UseBasicParsing
        Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait | Out-Null
      } catch { }
      Update-ProcessPath; $script:NodeExe = Find-NodeExe; $nodeMajor = Get-NodeMajor $script:NodeExe
    }
    if ($nodeMajor -ge 18) {
      Ensure-NodeDirOnPath $script:NodeExe
      $ver = (& $script:NodeExe --version 2>$null | Select-Object -First 1)
      Ok "Node.js $ver installed"
    } else {
      Fail "Node.js 18+ was installed but not detected yet. Open a NEW PowerShell window and re-run."
    }
  }

  # ---- 2. Download, SHA-256 verify & safe in-place atomic install ----------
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
    Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $BinDir 'nammy.ps1'), (Join-Path $BinDir 'nammy-cli.ps1')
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
    if ($Url -notmatch '^https://') { Fail "Refusing non-HTTPS release URL: $Url" }
    $cb = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    $dlHeaders = @{ 'Cache-Control' = 'no-cache, no-store, max-age=0'; 'Pragma' = 'no-cache' }
    $dlUrl = if ($Url -match '\?') { "$Url&cb=$cb" } else { "$Url?cb=$cb" }
    Info "Downloading nammy-cli release (~1.1 MB)..."
    $tempRoot = Join-Path $env:TEMP ("nammy-cli-inst-" + $PID + "-" + $cb)
    New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null
    $zip = Join-Path $tempRoot 'nammy-cli-dist.zip'
    $sumsFile = Join-Path $tempRoot 'SHA256SUMS.txt'
    $stageDir = Join-Path $tempRoot 'stage'
    try {
      Invoke-WebRequest -Uri $dlUrl -OutFile $zip -Headers $dlHeaders -UseBasicParsing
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
        if ($Url -match '^https://github\.com/') { Fail "Could not download SHA256SUMS.txt. Refusing unverified install." }
      }
      if (-not $expectedSha -and $Url -match '^https://github\.com/') { Fail "Missing checksum for $archiveName in SHA256SUMS.txt." }
      if ($expectedSha -and ($zipSha -ne $expectedSha)) { Fail "SHA-256 mismatch (expected $expectedSha, got $zipSha). Aborted." }
      if ($expectedSha) { Ok ("Verified SHA-256 (" + $zipSha.Substring(0, 12) + "...)") }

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
        Fail "Archive missing bin\nammy or package.json."
      }
      Write-Utf8NoBom (Join-Path $stageDir '.release-sha256') "$zipSha`n"

      if (Test-Path (Join-Path $InstallDir '.git')) {
        Warn "Migrating legacy git checkout at $InstallDir to public release build."
      }

      # Safe in-place atomic file overlay (NEVER moves live $InstallDir away!)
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
        if (Test-Path $s) { Copy-FileAtomicRetry $s (Join-Path $InstallDir $rel) }
      }
      if (-not (Test-Path (Join-Path $InstallDir 'bin\nammy')) -or -not (Test-Path (Join-Path $InstallDir 'package.json'))) {
        Fail "Post-install verification failed in $InstallDir."
      }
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
      Ok "Installed nammy-cli -> $InstallDir"
    } finally {
      Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $tempRoot
    }
  }

  if ($ReleaseTarballUrl) {
    Install-FromReleaseZip $ReleaseTarballUrl
  } else {
    Install-FromReleaseZip "https://github.com/$ReleasesRepo/releases/latest/download/nammy-cli-dist.zip"
  }

  # Ensure User PATH contains $BinDir
  $UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (-not $UserPath) { $UserPath = '' }
  if (($UserPath -split ';') -notcontains $BinDir) {
    [Environment]::SetEnvironmentVariable('Path', ($UserPath.TrimEnd(';') + ';' + $BinDir).TrimStart(';'), 'User')
  }
  if (($env:Path -split ';') -notcontains $BinDir) {
    $env:Path = "$BinDir;$env:Path"
  }

  # ---- 3. Python / CAD deps / Voice engine (quiet, logged) -----------------
  $voiceStatusLine = 'skipped (NAMMY_SKIP_VOICE=1)'
  if (-not $RealPy -and ((-not $SkipCad) -or (-not $SkipVoice)) -and (Get-Command winget -ErrorAction SilentlyContinue)) {
    Info "Installing Python 3.12 (quietly; log -> $InstallLog)..."
    $null = Invoke-Logged 'winget python3.12' { & winget install --id Python.Python.3.12 -e --source winget --silent --accept-package-agreements --accept-source-agreements }
    Update-ProcessPath
    $RealPy = Find-RealPython
  }
  if ($RealPy) {
    Ok "Python 3 ready ($RealPy)"
    if (-not $SkipCad -and $needCad) {
      Info "Installing CAD Python packages (pywin32, pillow, numpy; --no-cache-dir)..."
      $null = Invoke-Logged 'pip cad deps' { & $RealPy -m pip install --no-cache-dir --no-input -q --disable-pip-version-check pywin32 pillow numpy }
    }
    if (-not $SkipVoice) {
      if ($needVoicePy) {
        Info "Installing /nammy voice packages (faster-whisper + edge-tts; --no-cache-dir)..."
        $okV = Invoke-Logged 'pip voice deps' { & $RealPy -m pip install --no-cache-dir --no-input -q --disable-pip-version-check --upgrade faster-whisper edge-tts }
        if ($okV) { Ok "/nammy neural voice packages installed" }
      }
      if ($needFfmpeg -and (Get-Command winget -ErrorAction SilentlyContinue)) {
        Info "Installing FFmpeg + FFplay via winget (quietly; log -> $InstallLog)..."
        $null = Invoke-Logged 'winget ffmpeg' { & winget install --id Gyan.FFmpeg -e --source winget --silent --accept-package-agreements --accept-source-agreements }
        Update-ProcessPath
      }
      $null = Invoke-NativeQuiet { & $RealPy -c "import faster_whisper, edge_tts" }
      $vpOk = ($script:NativeExit -eq 0)
      $ffOk = [bool](Get-Command ffmpeg -ErrorAction SilentlyContinue) -and [bool](Get-Command ffplay -ErrorAction SilentlyContinue)
      if ($vpOk -and $ffOk) { $voiceStatusLine = 'READY (faster-whisper + edge-tts + ffmpeg/ffplay)' }
      else { $voiceStatusLine = "incomplete (see $InstallLog; open new terminal or run nammy-cli update)" }
    }
  } elseif (-not $SkipVoice) {
    $voiceStatusLine = 'needs Python 3.12 (winget install --id Python.Python.3.12 -e)'
  }

  # ---- 4. Final Quick Start ALWAYS at the very end -------------------------
  $verLine = (Invoke-NativeQuiet { & (Join-Path $BinDir 'nammy-cli.cmd') --version } | Select-String '^version ' | Select-Object -Last 1)
  $actualCoreMb = 0
  try { $actualCoreMb = [Math]::Round(((Get-ChildItem -Path $InstallDir -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum) / 1MB, 1) } catch { }

  Write-Host ""
  Write-Host "  ====================================================" -ForegroundColor Green
  Write-Host "   nammy-cli installation complete!"                   -ForegroundColor Green
  Write-Host "  ====================================================" -ForegroundColor Green
  Write-Host ""
  Write-Host "  Installed : $InstallDir ($verLine)"
  Write-Host "  Core size : ~$actualCoreMb MB (full log: $InstallLog)"
  Write-Host "  Voice     : $voiceStatusLine"
  Write-Host ""
  Write-Host "  Quick Start:" -ForegroundColor White
  Write-Host "    1. Free NVIDIA key : https://build.nvidia.com"
  Write-Host "    2. Save key        : nammy login nvidia"
  Write-Host "    3. Sync models     : nammy nvidia sync"
  Write-Host "    4. Start chatting  : nammy"
  Write-Host ""
  Write-Host "  Update: nammy-cli update  |  Diagnostics: nammy doctor  |  Uninstall: nammy-cli uninstall" -ForegroundColor DarkGray
  Write-Host ""
}

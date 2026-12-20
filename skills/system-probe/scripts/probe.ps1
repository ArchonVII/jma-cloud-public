<#
.SYNOPSIS
  Resolve live local-machine facts so agents stop guessing them.

.DESCRIPTION
  A read-only preflight probe. Every fact is RESOLVED at run time (never
  hardcoded) or WRAPPED from an existing authoritative tool (never duplicated),
  so output cannot rot the way a static cheat sheet would. Designed to replace
  the 5-15 ad hoc discovery calls an agent otherwise makes before launching a
  subprocess, hardcoding a path, or assuming tool/shell/host facts.

  Safe by construction: no environment-variable dump, no full process list, no
  secret/token values. Credential-bearing tools are reported by presence only.

.PARAMETER Mode
  One or more of: cli, tools, paths, shell, repo, instructions, network, host,
  permissions, capabilities, all.
  Default (no -Mode): cli, tools, paths, shell, capabilities  (fast, conservative).
  'repo', 'network', 'host' are heavier and only run when asked (or via 'all').

.PARAMETER Commands
  Command names to resolve in 'cli' mode. Defaults to the common local toolchain.

.PARAMETER Json
  Emit compact single-line JSON (token-thrifty, for agent consumption).
  Default output is indented JSON (human-readable). Output is always JSON.

.EXAMPLE
  pwsh -NoProfile -File probe.ps1
.EXAMPLE
  pwsh -NoProfile -File probe.ps1 -Mode cli -Commands claude,codex,gemini -Json
.EXAMPLE
  pwsh -NoProfile -File probe.ps1 -Mode all -Json
#>
[CmdletBinding()]
param(
  [string[]]$Mode,
  [string[]]$Commands,
  [switch]$Json
)

# A probe must never hard-fail; degrade per-fact instead. (design decision: a
# probe that throws is useless to the caller it was meant to unblock.)
$ErrorActionPreference = 'SilentlyContinue'

# Default mode set — conservative/fast buckets only. Source: page-gm system-probe
# design decision, 2026-06-14 (heavier repo/network/host are opt-in).
$DefaultModes = @('cli', 'tools', 'paths', 'shell', 'capabilities')
$AllModes     = @('cli', 'tools', 'paths', 'shell', 'repo', 'instructions', 'network', 'host', 'permissions', 'capabilities')

# Normalize list params. Accept both in-process array form (-Mode cli,tools) and
# the single comma-string that arrives when invoked as `pwsh -File ... -Mode cli,tools`
# (native arg parsing passes the comma list as one token). Split defensively.
function Split-List { param([string[]]$Value) @($Value | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

if ($Mode) { $Mode = Split-List $Mode }
if (-not $Mode -or $Mode.Count -eq 0) { $Mode = $DefaultModes }
if ($Mode -contains 'all') { $Mode = $AllModes }
$Mode = @($Mode | ForEach-Object { $_.ToLowerInvariant() } | Sort-Object -Unique)

# Default command set probed in 'cli'/'tools' modes. Sources: the three CLIs
# (page-gm trigger task); node/npm/npx/git/gh/pwsh (user CLAUDE.md toolchain);
# python/py/uv (Python stack per pigafetta + comfyui-companion repos);
# pnpm/yarn/docker (commonly assumed). Override with -Commands.
$DefaultCommands = @('claude', 'codex', 'gemini', 'node', 'npm', 'npx', 'git', 'gh', 'pwsh', 'python', 'py', 'uv', 'pnpm', 'yarn', 'docker')
if ($Commands) { $Commands = Split-List $Commands }
if (-not $Commands -or $Commands.Count -eq 0) { $Commands = $DefaultCommands }

# Resolve the running pwsh once for .ps1 launch recipes.
$PwshPath = (Get-Command pwsh).Source
if (-not $PwshPath) { $PwshPath = Join-Path $PSHOME 'pwsh.exe' }

function Resolve-CommandFact {
  param([string]$Name)

  $all = @(Get-Command $Name -ErrorAction SilentlyContinue)
  if ($all.Count -eq 0) {
    return [ordered]@{ name = $Name; found = $false; source = 'Get-Command'; confidence = 'absent' }
  }

  $cmd  = $all[0]                                   # PATH-precedence winner
  $type = [string]$cmd.CommandType
  $path = [string]$cmd.Source
  $ext  = if ($path) { [System.IO.Path]::GetExtension($path).ToLowerInvariant() } else { '' }

  # Launch recipe per Windows process-creation semantics:
  #  - .exe/.com  : CreateProcess-able directly.
  #  - .ps1       : NOT CreateProcess-able; must run via pwsh -File (pwsh hosting model).
  #  - .cmd/.bat  : must run via cmd /c (batch interpreter); /d skips AutoRun, /s normalizes quotes.
  # This is exactly the distinction that breaks a suspended/explicit subprocess
  # launch when assumed wrong (page-gm trigger, 2026-06-14).
  $kind = $type
  $launch = $null
  if ($type -eq 'Alias') {
    $kind = 'alias'
  }
  elseif ($type -eq 'Function') {
    $kind = 'function'
  }
  elseif ($ext -eq '.ps1') {
    $kind = 'ps1-shim';  $launch = @($PwshPath, '-NoProfile', '-File', $path)
  }
  elseif ($ext -in @('.cmd', '.bat')) {
    $kind = 'cmd-shim';  $launch = @('cmd', '/d', '/s', '/c', $path)
  }
  elseif ($ext -in @('.exe', '.com')) {
    $kind = 'exe';       $launch = @($path)
  }
  elseif ($path) {
    $kind = 'application'; $launch = @($path)
  }

  $fact = [ordered]@{
    name        = $Name
    found       = $true
    commandType = $type
    resolvedPath = $path
    kind        = $kind
    launch      = $launch
    source      = 'Get-Command'
    confidence  = 'resolved-live'
  }
  if ($type -in @('Alias', 'Function')) { $fact['definition'] = [string]$cmd.Definition }
  if ($all.Count -gt 1) {
    $fact['shadowed'] = $true                       # more than one match on PATH
    $fact['allSources'] = @($all | ForEach-Object { [string]$_.Source } | Where-Object { $_ })
  }
  return $fact
}

function Get-ToolVersion {
  param([string]$Name)
  # --version is the version flag for every command in $DefaultCommands.
  try {
    $out = & $Name --version 2>$null
    if ($out) { return (($out | Select-Object -First 1) -as [string]).Trim() }
  } catch { }
  return $null
}

function Test-Writable {
  param([string]$Dir)
  if (-not $Dir -or -not (Test-Path -LiteralPath $Dir)) { return $false }
  $probe = Join-Path $Dir (".probe-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
  try {
    [System.IO.File]::WriteAllText($probe, 'x')
    Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
    return $true
  } catch { return $false }
}

function Get-ApplicationPath {
  param([string]$Name)
  $command = @(Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue)[0]
  if ($command) { return [string]$command.Source }
  return $null
}

function Resolve-GitBashPath {
  $gitPath = Get-ApplicationPath -Name 'git.exe'
  if (-not $gitPath) { return $null }

  # Git may resolve from <root>\cmd, <root>\bin, or a MinGit subdirectory.
  # Walk only its ancestors and require Git for Windows' launcher as the root
  # marker; an unrelated bash.exe elsewhere on PATH is not Git Bash.
  $dir = Get-Item -LiteralPath (Split-Path $gitPath -Parent)
  for ($depth = 0; $dir -and $depth -lt 5; $depth++) {
    $launcher = Join-Path $dir.FullName 'git-bash.exe'
    $candidate = Join-Path $dir.FullName 'bin\bash.exe'
    if ((Test-Path -LiteralPath $launcher -PathType Leaf) -and
        (Test-Path -LiteralPath $candidate -PathType Leaf)) {
      return (Get-Item -LiteralPath $candidate).FullName
    }
    $dir = $dir.Parent
  }
  return $null
}

function Resolve-RepoFact {
  param([string]$Path)

  $root = (& git -C $Path rev-parse --show-toplevel 2>$null | Select-Object -First 1)
  if (-not $root) { return $null }
  $root = [System.IO.Path]::GetFullPath([string]$root)

  $gitDir = (& git -C $root rev-parse --absolute-git-dir 2>$null | Select-Object -First 1)
  $commonDir = (& git -C $root rev-parse --git-common-dir 2>$null | Select-Object -First 1)
  if ($commonDir -and -not [System.IO.Path]::IsPathRooted([string]$commonDir)) {
    $commonDir = Join-Path $root ([string]$commonDir)
  }
  if ($gitDir) { $gitDir = [System.IO.Path]::GetFullPath([string]$gitDir) }
  if ($commonDir) { $commonDir = [System.IO.Path]::GetFullPath([string]$commonDir) }

  $branch = (& git -C $root rev-parse --abbrev-ref HEAD 2>$null | Select-Object -First 1)
  $origin = (& git -C $root remote get-url origin 2>$null | Select-Object -First 1)
  $porcelain = @(& git -C $root status --porcelain 2>$null)
  return [ordered]@{
    name        = Split-Path $root -Leaf
    path        = $root
    isWorktree  = [bool]($gitDir -and $commonDir -and $gitDir -ne $commonDir)
    branch      = ($branch -as [string])
    origin      = ($origin -as [string])
    dirty       = ($porcelain.Count -gt 0)
    changeCount = $porcelain.Count
  }
}

$facts = [ordered]@{}

# ---------------------------------------------------------------- cli
if ($Mode -contains 'cli') {
  $facts['cli'] = [ordered]@{}
  foreach ($c in $Commands) { $facts['cli'][$c] = Resolve-CommandFact -Name $c }
}

# ---------------------------------------------------------------- tools
if ($Mode -contains 'tools') {
  $tools = [ordered]@{}
  foreach ($c in $Commands) {
    $f = Resolve-CommandFact -Name $c
    if ($f.found) {
      $tools[$c] = [ordered]@{ resolvedPath = $f.resolvedPath; version = (Get-ToolVersion -Name $c); source = "$c --version"; confidence = 'resolved-live' }
    } else {
      $tools[$c] = [ordered]@{ found = $false; confidence = 'absent' }
    }
  }
  # Package-manager roots (each spawns node/npm; tools mode is opt-in-ish).
  $tools['npmPrefix']     = (& npm config get prefix 2>$null | Select-Object -First 1)
  $tools['npmGlobalRoot'] = (& npm root -g 2>$null | Select-Object -First 1)
  $facts['tools'] = $tools
}

# ---------------------------------------------------------------- paths
if ($Mode -contains 'paths') {
  $paths = [ordered]@{}
  foreach ($v in 'USERPROFILE', 'HOME', 'TEMP', 'TMP', 'APPDATA', 'LOCALAPPDATA', 'ProgramFiles', 'ProgramFiles(x86)') {
    $paths[$v] = [System.Environment]::GetEnvironmentVariable($v)
  }
  $paths['currentDirectory'] = (Get-Location).Path
  # Live junction resolution for the three CLI skill roots. Policy requires
  # verifying with Get-Item, not assuming from path text (skills-policy.md).
  $skillRoots = [ordered]@{}
  foreach ($p in 'C:\Users\josep\.claude\skills', 'C:\Users\josep\.codex\skills', 'C:\Users\josep\.gemini\skills') {
    $i = Get-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue
    if ($i) {
      $skillRoots[$p] = [ordered]@{ exists = $true; linkType = [string]$i.LinkType; target = ($i.Target -join ';') }
    } else {
      $skillRoots[$p] = [ordered]@{ exists = $false }
    }
  }
  # Source checkout for shared skills (source: user CLAUDE.md / jma-skills-data).
  $skillRoots['sharedSourceCheckout'] = [ordered]@{ path = 'C:\Users\josep\skills-data\shared'; exists = (Test-Path 'C:\Users\josep\skills-data\shared'); role = 'source checkout' }
  $paths['skillRoots'] = $skillRoots
  $paths['confidence'] = 'resolved-live'
  $facts['paths'] = $paths
}

# ---------------------------------------------------------------- shell
if ($Mode -contains 'shell') {
  # Windows PowerShell 5.1 desktop host (source: fixed Windows install location).
  $winPs = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
  $bashOnPath = Get-ApplicationPath -Name 'bash.exe'
  $facts['shell'] = [ordered]@{
    psVersion              = $PSVersionTable.PSVersion.ToString()
    psEdition              = [string]$PSVersionTable.PSEdition
    pwshPath               = $PwshPath
    windowsPowerShell51    = [ordered]@{ present = (Test-Path $winPs); path = $winPs }
    executionPolicy        = (Get-ExecutionPolicy).ToString()
    bashOnPath             = $bashOnPath
    gitBash                = Resolve-GitBashPath
    profileCurrentUser     = [ordered]@{ path = $PROFILE.CurrentUserCurrentHost; exists = (Test-Path $PROFILE.CurrentUserCurrentHost) }
    # User targets pwsh, not Git Bash or cmd (source: user CLAUDE.md). Recipe for
    # running a .ps1 reliably and non-interactively.
    recommendedLaunchPrefix = @($PwshPath, '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File')
    confidence             = 'resolved-live'
  }
}

# ---------------------------------------------------------------- host
if ($Mode -contains 'host') {
  $host_ = [ordered]@{}
  $os  = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
  $cs  = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
  $cpu = @(Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue)[0]
  if ($os) { $host_['os'] = [ordered]@{ caption = $os.Caption; version = $os.Version; build = $os.BuildNumber } }
  $host_['architecture'] = $env:PROCESSOR_ARCHITECTURE
  if ($cpu) { $host_['cpu'] = [ordered]@{ name = ($cpu.Name -as [string]).Trim(); cores = $cpu.NumberOfCores; logical = $cpu.NumberOfLogicalProcessors } }
  if ($cs)  { $host_['ramGB'] = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1) }   # 1GB = 1073741824 bytes (PowerShell literal)
  $host_['gpu'] = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | ForEach-Object { ($_.Name -as [string]).Trim() })
  # Prefer nvidia-smi for accurate VRAM (Win32_VideoController.AdapterRAM caps at 4GB).
  if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    $host_['nvidia'] = @(& nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader 2>$null)
  }
  $host_['disks'] = @(Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue | Where-Object { $_.Used -ne $null -or $_.Free -ne $null } | ForEach-Object {
      [ordered]@{ name = $_.Name; freeGB = [math]::Round(($_.Free / 1GB), 1); usedGB = [math]::Round(($_.Used / 1GB), 1) }
    })
  $host_['confidence'] = 'resolved-live'
  $facts['host'] = $host_
}

# ---------------------------------------------------------------- permissions
if ($Mode -contains 'permissions') {
  $isAdmin = $false
  try {
    $id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $pr = New-Object System.Security.Principal.WindowsPrincipal($id)
    $isAdmin = $pr.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
  } catch { }
  # Developer Mode allows symlink creation without elevation. Registry source:
  # HKLM AppModelUnlock\AllowDevelopmentWithoutDevLicense (Windows documented key).
  $devMode = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' -Name AllowDevelopmentWithoutDevLicense -ErrorAction SilentlyContinue).AllowDevelopmentWithoutDevLicense -eq 1
  # Long-path support. Registry source: HKLM FileSystem\LongPathsEnabled (Windows documented key).
  $longPaths = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name LongPathsEnabled -ErrorAction SilentlyContinue).LongPathsEnabled -eq 1
  $facts['permissions'] = [ordered]@{
    user            = "$env:USERDOMAIN\$env:USERNAME"
    isAdmin         = $isAdmin
    executionPolicy = (Get-ExecutionPolicy).ToString()
    developerMode   = [bool]$devMode
    canSymlink      = ($isAdmin -or [bool]$devMode)     # symlink needs elevation OR dev mode
    longPathsEnabled = [bool]$longPaths
    tempWritable    = (Test-Writable -Dir $env:TEMP)
    cwdWritable     = (Test-Writable -Dir (Get-Location).Path)
    confidence      = 'resolved-live'
  }
}

# ---------------------------------------------------------------- repo
if ($Mode -contains 'repo') {
  # Bounded scan of known parents only — never crawl the whole drive. Sources:
  # C:\GitHub (user CLAUDE.md primary working dir); C:\jill\hudson-bend,
  # C:\PythonProjects\pigafetta, C:\jma\* (reference memories); skills repos.
  $parents = @('C:\GitHub', 'C:\jill', 'C:\PythonProjects', 'C:\jma', 'C:\Users\josep\skills', 'C:\Users\josep\skills-data')
  $current = Resolve-RepoFact -Path (Get-Location).Path
  $repos = @()
  foreach ($parent in $parents) {
    if (-not (Test-Path -LiteralPath $parent)) { continue }
    foreach ($dir in @(Get-ChildItem -LiteralPath $parent -Directory -Force -ErrorAction SilentlyContinue)) {
      $gitMarker = Join-Path $dir.FullName '.git'
      if (-not (Test-Path -LiteralPath $gitMarker)) { continue }
      $repo = Resolve-RepoFact -Path $dir.FullName
      if ($repo) { $repos += $repo }
    }
  }
  $facts['repo'] = [ordered]@{ current = $current; scannedParents = $parents; repos = $repos; confidence = 'resolved-live' }
}

# ---------------------------------------------------------------- instructions
if ($Mode -contains 'instructions') {
  # Identify binding instruction files from cwd upward (do not summarize).
  $names = @('AGENTS.md', 'AGENT.md', 'CLAUDE.md', 'GEMINI.md', 'CODEX.md', 'README.md')
  $found = @()
  $dir = Get-Item -LiteralPath (Get-Location).Path
  $isStart = $true
  while ($dir) {
    foreach ($n in $names) {
      $fp = Join-Path $dir.FullName $n
      if (Test-Path -LiteralPath $fp -PathType Leaf) {
        $scope = if ($isStart) { 'cwd' } else { 'ancestor' }
        $found += [ordered]@{ path = $fp; scope = $scope }
      }
    }
    $isStart = $false
    $dir = $dir.Parent
  }
  $facts['instructions'] = [ordered]@{ files = $found; confidence = 'resolved-live' }
}

# ---------------------------------------------------------------- network (wrap)
if ($Mode -contains 'network') {
  # Wrap the authoritative port tool — do NOT reimplement port scanning.
  # scan-ports.ps1 already feeds the SessionStart PORT REGISTRY.
  $scanPorts = 'C:\Users\josep\.claude\scripts\scan-ports.ps1'
  $sessionReg = 'C:\Users\josep\.claude\scripts\session-registry.mjs'
  $net = [ordered]@{ source = $scanPorts; confidence = 'wrapped' }
  if (Test-Path -LiteralPath $scanPorts) {
    $raw = (& $PwshPath -NoProfile -File $scanPorts 2>$null) -join "`n"
    try { $net['ports'] = ($raw | ConvertFrom-Json) } catch { $net['portsRaw'] = $raw }
  } else {
    $net['ports'] = $null; $net['note'] = 'scan-ports.ps1 not found'
  }
  # Pointer only (registry query can be large/slow): invoke on demand.
  $net['sessionRegistry'] = [ordered]@{ path = $sessionReg; exists = (Test-Path $sessionReg); invoke = @('node', $sessionReg, 'ls') }
  $facts['network'] = $net
}

# ---------------------------------------------------------------- capabilities
if ($Mode -contains 'capabilities') {
  # Index existing local helper scripts so agents reuse instead of reinventing
  # (the exact drift page-gm exists to prevent). Source: ~/.claude/scripts.
  $scriptsDir = 'C:\Users\josep\.claude\scripts'
  $known = @{
    'scan-ports.ps1'      = 'List listening dev-range TCP ports (3000-9999) with owning/launcher process; emits JSON.'
    'port-registry.mjs'   = 'Port registry (wraps scan-ports); feeds the SessionStart PORT REGISTRY.'
    'session-registry.mjs' = 'Map session_id -> repo/branch/topic/transcript; subcommands ls|find|open-id.'
    'session-dashboard.mjs' = 'Dashboard view over the session registry.'
    'kill-port.mjs'       = 'Kill the process holding a given port.'
    'launch-dev.cmd'      = 'Launch a project dev server.'
    'scan-ports.ps1.bak'  = 'Backup; not canonical.'
    'focus-window.ps1'    = 'Bring a window to the foreground by handle.'
    'foreground-window.ps1' = 'Foreground-window helper.'
    'find-launcher.ps1'   = 'Find the launcher/terminal window for a process.'
    'launcher-details.ps1' = 'Details for a launcher window.'
    'list-launchers.ps1'  = 'List known launcher windows.'
  }
  $caps = @()
  if (Test-Path -LiteralPath $scriptsDir) {
    foreach ($f in @(Get-ChildItem -LiteralPath $scriptsDir -File -ErrorAction SilentlyContinue)) {
      $ext = $f.Extension.ToLowerInvariant()
      $invoke = switch ($ext) {
        '.ps1'  { @($PwshPath, '-NoProfile', '-File', $f.FullName) }
        '.mjs'  { @('node', $f.FullName) }
        '.js'   { @('node', $f.FullName) }
        '.cmd'  { @('cmd', '/d', '/s', '/c', $f.FullName) }
        default { @($f.FullName) }
      }
      $caps += [ordered]@{ name = $f.Name; path = $f.FullName; purpose = ($known[$f.Name]); invoke = $invoke }
    }
  }
  # page-gm incident logger (source: page-gm skill).
  $gmLog = 'C:\Users\josep\.claude\skills\page-gm\scripts\log-page-gm.ps1'
  $facts['capabilities'] = [ordered]@{
    scriptsDir   = $scriptsDir
    scripts      = $caps
    pageGmLogger = [ordered]@{ path = $gmLog; exists = (Test-Path $gmLog) }
    sharedSkills = [ordered]@{ root = 'C:\Users\josep\skills-data\shared'; count = @(Get-ChildItem 'C:\Users\josep\skills-data\shared' -Directory -ErrorAction SilentlyContinue).Count }
    confidence   = 'resolved-live'
  }
}

# ---------------------------------------------------------------- envelope
$result = [ordered]@{
  probe    = 'system-probe'
  version  = '1.0.2'
  probedAt = (Get-Date).ToString('o')
  host     = $env:COMPUTERNAME
  user     = $env:USERNAME
  modes    = $Mode
  facts    = $facts
}

if ($Json) {
  $result | ConvertTo-Json -Depth 8 -Compress
} else {
  $result | ConvertTo-Json -Depth 8
}

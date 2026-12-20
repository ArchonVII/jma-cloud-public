[CmdletBinding()]
param(
  [ValidateSet('all', 'shell', 'instructions', 'repo')]
  [string]$Case = 'all'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-True {
  param([bool]$Condition, [string]$Message)
  if (-not $Condition) { throw $Message }
}

function Test-Case {
  param([string]$Name)
  return $Case -eq 'all' -or $Case -eq $Name
}

function Invoke-ProbeJson {
  param([string]$Mode, [string]$WorkingDirectory)

  Push-Location -LiteralPath $WorkingDirectory
  try {
    $raw = & pwsh -NoProfile -File $probePath -Mode $Mode -Json
    Assert-True ($LASTEXITCODE -eq 0) "probe.ps1 exited $LASTEXITCODE in $Mode mode"
    return (($raw -join "`n") | ConvertFrom-Json)
  }
  finally {
    Pop-Location
  }
}

$probePath = Join-Path $PSScriptRoot 'probe.ps1'
$fixtureDir = Join-Path ([System.IO.Path]::GetTempPath()) ("system-probe-test-" + [guid]::NewGuid().ToString('N'))
$fixtureBash = Join-Path $fixtureDir 'bash.exe'
$originalPath = $env:PATH

try {
  [System.IO.Directory]::CreateDirectory($fixtureDir) | Out-Null

  if (Test-Case -Name 'shell') {
    [System.IO.File]::WriteAllText($fixtureBash, 'not executed')
    $env:PATH = "$fixtureDir;$originalPath"

    $result = Invoke-ProbeJson -Mode 'shell' -WorkingDirectory $fixtureDir
    $shell = $result.facts.shell

    Assert-True (
      $shell.PSObject.Properties.Name -contains 'bashOnPath'
    ) 'shell output does not report bashOnPath separately'
    Assert-True (
      [string]$shell.bashOnPath -eq $fixtureBash
    ) 'bashOnPath does not match command precedence'

    if ($shell.gitBash) {
      $gitBash = [string]$shell.gitBash
      $gitRoot = Split-Path (Split-Path $gitBash -Parent) -Parent
      Assert-True ($gitBash -ne $fixtureBash) 'gitBash reused the unrelated PATH winner'
      Assert-True (Test-Path -LiteralPath $gitBash -PathType Leaf) 'gitBash does not identify an existing executable'
      Assert-True (Test-Path -LiteralPath (Join-Path $gitRoot 'git-bash.exe') -PathType Leaf) 'gitBash is not beneath a Git for Windows installation'
    }
  }

  if (Test-Case -Name 'instructions') {
    $instructionRoot = Join-Path $fixtureDir 'instructions-root'
    $instructionCwd = Join-Path $instructionRoot 'nested'
    [System.IO.Directory]::CreateDirectory($instructionCwd) | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $instructionRoot 'AGENTS.md'), 'root instructions')
    [System.IO.File]::WriteAllText((Join-Path $instructionCwd 'CLAUDE.md'), 'local instructions')

    $result = Invoke-ProbeJson -Mode 'instructions' -WorkingDirectory $instructionCwd
    $files = @($result.facts.instructions.files)
    $agents = @($files | Where-Object { $_.path -eq (Join-Path $instructionRoot 'AGENTS.md') })
    $claude = @($files | Where-Object { $_.path -eq (Join-Path $instructionCwd 'CLAUDE.md') })

    Assert-True ($agents.Count -eq 1) 'instructions mode omitted an ancestor AGENTS.md'
    Assert-True ($agents[0].scope -eq 'ancestor') 'ancestor AGENTS.md has the wrong scope'
    Assert-True ($claude.Count -eq 1) 'instructions mode omitted a cwd CLAUDE.md'
    Assert-True ($claude[0].scope -eq 'cwd') 'cwd CLAUDE.md has the wrong scope'
  }

  if (Test-Case -Name 'repo') {
    $repoRoot = Join-Path $fixtureDir 'repo-root'
    $laneRoot = Join-Path $fixtureDir 'repo-lane'
    & git init --initial-branch=main $repoRoot | Out-Null
    & git -C $repoRoot config user.name 'System Probe Test'
    & git -C $repoRoot config user.email 'system-probe@example.invalid'
    [System.IO.File]::WriteAllText((Join-Path $repoRoot 'README.md'), 'fixture')
    & git -C $repoRoot add README.md
    & git -C $repoRoot commit -m 'fixture' | Out-Null
    & git -C $repoRoot worktree add --quiet -b feat/test-lane $laneRoot
    [System.IO.File]::WriteAllText((Join-Path $laneRoot 'untracked.txt'), 'dirty')

    $result = Invoke-ProbeJson -Mode 'repo' -WorkingDirectory $laneRoot
    $current = $result.facts.repo.current

    Assert-True ($null -ne $current) 'repo mode omitted the caller repository'
    Assert-True ([string]$current.path -eq $laneRoot) 'repo mode reported the wrong caller repository path'
    Assert-True ([string]$current.branch -eq 'feat/test-lane') 'repo mode reported the wrong caller branch'
    Assert-True ([bool]$current.isWorktree) 'repo mode did not identify the caller as a linked worktree'
    Assert-True ([bool]$current.dirty) 'repo mode did not report the caller worktree as dirty'
    Assert-True ([int]$current.changeCount -eq 1) 'repo mode reported the wrong caller change count'
    Assert-True ($current.PSObject.Properties.Name -contains 'origin') 'repo mode omitted the caller origin field'
  }
}
finally {
  $env:PATH = $originalPath
  if (Test-Path -LiteralPath $fixtureDir) { Remove-Item -LiteralPath $fixtureDir -Recurse -Force }
}

Write-Output "system-probe $Case facts passed"

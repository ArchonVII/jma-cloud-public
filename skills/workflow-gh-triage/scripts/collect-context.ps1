[CmdletBinding()]
param(
    [string]$Path = ".",
    [int]$RunLimit = 10,
    [switch]$SkipGh,
    [ValidateSet("Markdown", "Json")]
    [string]$Format = "Markdown"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-CapturedCommand {
    param(
        [Parameter(Mandatory = $true)][string]$File,
        [string[]]$Arguments = @(),
        [string]$WorkingDirectory = $null
    )

    $oldLocation = Get-Location
    try {
        if ($WorkingDirectory) {
            Set-Location -LiteralPath $WorkingDirectory
        }

        $output = & $File @Arguments 2>&1
        $exitCode = $LASTEXITCODE
        if ($null -eq $exitCode) {
            $exitCode = 0
        }

        [pscustomobject]@{
            ok = ($exitCode -eq 0)
            exitCode = $exitCode
            output = (($output | ForEach-Object { "$_" }) -join "`n").Trim()
        }
    }
    catch {
        [pscustomobject]@{
            ok = $false
            exitCode = $null
            output = $_.Exception.Message
        }
    }
    finally {
        Set-Location -LiteralPath $oldLocation
    }
}

function Resolve-ExistingPath {
    param([string]$InputPath)

    try {
        return (Resolve-Path -LiteralPath $InputPath -ErrorAction Stop).Path
    }
    catch {
        return (Resolve-Path -LiteralPath "." -ErrorAction Stop).Path
    }
}

function Get-GitRoot {
    param([string]$StartPath)

    $result = Invoke-CapturedCommand -File "git" -Arguments @("-C", $StartPath, "rev-parse", "--show-toplevel")
    if ($result.ok -and $result.output) {
        return ($result.output -split "`n" | Select-Object -First 1).Trim()
    }

    return $null
}

function Convert-RemoteToRepo {
    param([string]$Remote)

    if (-not $Remote) {
        return $null
    }

    $patterns = @(
        "github\.com[:/](?<owner>[^/]+)/(?<repo>[^/]+?)(?:\.git)?$",
        "^https://github\.com/(?<owner>[^/]+)/(?<repo>[^/]+?)(?:\.git)?$"
    )

    foreach ($pattern in $patterns) {
        $match = [regex]::Match($Remote.Trim(), $pattern)
        if ($match.Success) {
            return "$($match.Groups["owner"].Value)/$($match.Groups["repo"].Value)"
        }
    }

    return $null
}

function Get-AncestorFiles {
    param(
        [string]$StartPath,
        [string[]]$Names
    )

    $items = New-Object System.Collections.Generic.List[object]
    $current = Get-Item -LiteralPath $StartPath
    if (-not $current.PSIsContainer) {
        $current = $current.Directory
    }

    while ($null -ne $current) {
        foreach ($name in $Names) {
            $candidate = Join-Path $current.FullName $name
            if (Test-Path -LiteralPath $candidate) {
                $items.Add([pscustomobject]@{
                    name = $name
                    path = $candidate
                })
            }
        }

        $current = $current.Parent
    }

    return $items
}

function Get-RepoCandidates {
    param(
        [string]$Root,
        [int]$MaxDepth = 2,
        [int]$Limit = 25
    )

    if (-not (Test-Path -LiteralPath $Root)) {
        return @()
    }

    $skip = @(".git", "node_modules", ".venv", "venv", "dist", "build", "coverage", ".next", ".turbo")
    $queue = New-Object System.Collections.Queue
    $queue.Enqueue([pscustomobject]@{ path = (Resolve-Path -LiteralPath $Root).Path; depth = 0 })
    $repos = New-Object System.Collections.Generic.List[string]

    while ($queue.Count -gt 0 -and $repos.Count -lt $Limit) {
        $entry = $queue.Dequeue()
        if (Test-Path -LiteralPath (Join-Path $entry.path ".git")) {
            $repos.Add($entry.path)
            continue
        }

        if ($entry.depth -ge $MaxDepth) {
            continue
        }

        Get-ChildItem -LiteralPath $entry.path -Directory -Force -ErrorAction SilentlyContinue |
            Where-Object { $skip -notcontains $_.Name } |
            ForEach-Object {
                $queue.Enqueue([pscustomobject]@{ path = $_.FullName; depth = ($entry.depth + 1) })
            }
    }

    return $repos
}

function Get-PackageScripts {
    param([string]$RepoRoot)

    $packagePath = Join-Path $RepoRoot "package.json"
    if (-not (Test-Path -LiteralPath $packagePath)) {
        return @()
    }

    try {
        $package = Get-Content -LiteralPath $packagePath -Raw | ConvertFrom-Json
        if (-not $package.scripts) {
            return @()
        }

        return $package.scripts.PSObject.Properties |
            Sort-Object Name |
            ForEach-Object {
                [pscustomobject]@{
                    name = $_.Name
                    command = "$($_.Value)"
                }
            }
    }
    catch {
        return @([pscustomobject]@{ name = "parse-error"; command = $_.Exception.Message })
    }
}

function Get-WorkflowFiles {
    param([string]$RepoRoot)

    $workflowRoot = Join-Path $RepoRoot ".github\workflows"
    if (-not (Test-Path -LiteralPath $workflowRoot)) {
        return @()
    }

    Get-ChildItem -LiteralPath $workflowRoot -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -in @(".yml", ".yaml") } |
        Sort-Object Name |
        ForEach-Object {
            $nameLine = $null
            try {
                $nameLine = Get-Content -LiteralPath $_.FullName -TotalCount 80 |
                    Where-Object { $_ -match "^\s*name\s*:" } |
                    Select-Object -First 1
            }
            catch {
                $nameLine = $null
            }

            $workflowName = if ($nameLine) {
                ($nameLine -replace "^\s*name\s*:\s*", "").Trim(" `"'")
            }
            else {
                ""
            }

            [pscustomobject]@{
                file = $_.FullName
                name = $workflowName
            }
        }
}

function Select-UsefulScripts {
    param([object[]]$Scripts)

    if (-not $Scripts) {
        return @()
    }

    $patterns = "^(agent:|wiki:|close|close:|ci|test|lint|typecheck|build|format|verify|pr:|release)"
    $Scripts |
        Where-Object { $null -ne $_ -and $_.PSObject.Properties["name"] -and $_.name -match $patterns } |
        Select-Object -First 30
}

function Format-CommandBlock {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return "_No output._"
    }

    return "``````text`n$Text`n``````"
}

$resolvedPath = Resolve-ExistingPath -InputPath $Path
$gitRoot = Get-GitRoot -StartPath $resolvedPath
$repoName = $null
$originUrl = $null
$branch = $null
$status = $null
$worktrees = $null
$upstream = $null
$ghAuth = $null
$ghVersion = $null
$ghRepo = $null
$ghPr = $null
$ghRuns = $null

$toolVersions = [ordered]@{
    git = (Invoke-CapturedCommand -File "git" -Arguments @("--version")).output
    gh = (Invoke-CapturedCommand -File "gh" -Arguments @("--version")).output
    powershell = $PSVersionTable.PSVersion.ToString()
}

if ($gitRoot) {
    $branch = (Invoke-CapturedCommand -File "git" -Arguments @("-C", $gitRoot, "branch", "--show-current")).output
    $originUrl = (Invoke-CapturedCommand -File "git" -Arguments @("-C", $gitRoot, "remote", "get-url", "origin")).output
    $status = (Invoke-CapturedCommand -File "git" -Arguments @("-C", $gitRoot, "status", "--short", "--branch")).output
    $worktrees = (Invoke-CapturedCommand -File "git" -Arguments @("-C", $gitRoot, "worktree", "list", "--porcelain")).output
    $upstream = (Invoke-CapturedCommand -File "git" -Arguments @("-C", $gitRoot, "rev-parse", "--abbrev-ref", "--symbolic-full-name", "@{u}")).output
    $repoName = Convert-RemoteToRepo -Remote $originUrl
}

$policyFiles = @(Get-AncestorFiles -StartPath $resolvedPath -Names @("AGENTS.md", "CLAUDE.md"))
if ($gitRoot) {
    foreach ($relative in @(".github\PULL_REQUEST_TEMPLATE.md", "README.md", "package.json")) {
        $candidate = Join-Path $gitRoot $relative
        if (Test-Path -LiteralPath $candidate) {
            $policyFiles += [pscustomobject]@{ name = $relative; path = $candidate }
        }
    }
}

$packageScripts = if ($gitRoot) { @(Get-PackageScripts -RepoRoot $gitRoot) } else { @() }
$usefulScripts = @(Select-UsefulScripts -Scripts $packageScripts)
$workflows = if ($gitRoot) { @(Get-WorkflowFiles -RepoRoot $gitRoot) } else { @() }

if (-not $SkipGh) {
    $ghAuth = Invoke-CapturedCommand -File "gh" -Arguments @("auth", "status")
    $ghVersion = Invoke-CapturedCommand -File "gh" -Arguments @("--version")

    if ($gitRoot) {
        $ghRepo = Invoke-CapturedCommand -File "gh" -Arguments @("repo", "view", "--json", "nameWithOwner,url,defaultBranchRef") -WorkingDirectory $gitRoot
        $ghPr = Invoke-CapturedCommand -File "gh" -Arguments @("pr", "view", "--json", "number,title,state,isDraft,url,headRefName,baseRefName,statusCheckRollup,reviewDecision") -WorkingDirectory $gitRoot
    }

    if ($repoName) {
        $ghRuns = Invoke-CapturedCommand -File "gh" -Arguments @("run", "list", "--repo", $repoName, "--limit", "$RunLimit", "--json", "databaseId,workflowName,displayTitle,status,conclusion,headBranch,createdAt,url")
    }
}

$candidateRoots = @("C:\GitHub", "C:\PythonProjects", "C:\Users\josep\skills", "C:\Users\josep\.codex\skills", "C:\Users\josep\.agents\skills") |
    Where-Object { Test-Path -LiteralPath $_ } |
    ForEach-Object {
        [pscustomobject]@{
            path = $_
            repos = @(Get-RepoCandidates -Root $_ -MaxDepth 2 -Limit 15)
        }
    }

$skillRoots = @("C:\Users\josep\.codex\skills", "C:\Users\josep\.agents\skills", "C:\Users\josep\skills-data\shared") |
    Where-Object { Test-Path -LiteralPath $_ } |
    ForEach-Object {
        $rootPath = $_
        [pscustomobject]@{
            path = $rootPath
            knownSkills = @("github", "jma-git-pr-lifecycle", "jma-commit-push-pr","browser-backend-check", "workflow-gh-triage") |
                Where-Object { Test-Path -LiteralPath (Join-Path $rootPath $_) }
        }
    }

$context = [ordered]@{
    generatedAt = (Get-Date).ToString("o")
    startPath = $resolvedPath
    gitRoot = $gitRoot
    repo = $repoName
    origin = $originUrl
    branch = $branch
    upstream = $upstream
    gitStatus = $status
    worktrees = $worktrees
    policyFiles = @($policyFiles | Select-Object -Unique path, name)
    workflowFiles = @($workflows)
    packageScripts = @($usefulScripts)
    ghAuth = $ghAuth
    ghRepo = $ghRepo
    ghPr = $ghPr
    ghRuns = $ghRuns
    toolVersions = $toolVersions
    candidateRoots = @($candidateRoots)
    skillRoots = @($skillRoots)
}

if ($Format -eq "Json") {
    $context | ConvertTo-Json -Depth 8
    exit 0
}

Write-Output "# Workflow/GitHub Triage Context"
Write-Output ""
Write-Output "- Generated: $($context.generatedAt)"
Write-Output "- Start path: $($context.startPath)"
Write-Output "- Git root: $(if ($gitRoot) { $gitRoot } else { '_Not inside a git repo._' })"
Write-Output "- Repo: $(if ($repoName) { $repoName } else { '_Unknown._' })"
Write-Output "- Branch: $(if ($branch) { $branch } else { '_Unknown._' })"
Write-Output "- Upstream: $(if ($upstream) { $upstream } else { '_Unknown or none._' })"
Write-Output ""

Write-Output "## Git Status"
Write-Output ""
Write-Output (Format-CommandBlock -Text $status)
Write-Output ""

Write-Output "## Worktrees"
Write-Output ""
Write-Output (Format-CommandBlock -Text $worktrees)
Write-Output ""

Write-Output "## Policy And Context Files"
Write-Output ""
if (@($policyFiles).Count -gt 0) {
    $policyFiles | Select-Object -Unique path, name | ForEach-Object {
        Write-Output "- $($_.path)"
    }
}
else {
    Write-Output "_None found from this path._"
}
Write-Output ""

Write-Output "## Workflow Files"
Write-Output ""
if (@($workflows).Count -gt 0) {
    $workflows | ForEach-Object {
        $label = if ($_.name) { $_.name } else { "(no name)" }
        Write-Output "- $label - $($_.file)"
    }
}
else {
    Write-Output "_No .github/workflows files found in the active repo._"
}
Write-Output ""

Write-Output "## Useful Package Scripts"
Write-Output ""
if (@($usefulScripts).Count -gt 0) {
    $usefulScripts | ForEach-Object {
        Write-Output "- $($_.name): $($_.command)"
    }
}
else {
    Write-Output "_No matching package scripts found._"
}
Write-Output ""

Write-Output "## GitHub CLI"
Write-Output ""
Write-Output "### gh auth status"
Write-Output ""
Write-Output (Format-CommandBlock -Text $(if ($ghAuth) { $ghAuth.output } else { "Skipped." }))
Write-Output ""
Write-Output "### gh repo view"
Write-Output ""
Write-Output (Format-CommandBlock -Text $(if ($ghRepo) { $ghRepo.output } else { "Skipped or unavailable." }))
Write-Output ""
Write-Output "### gh pr view"
Write-Output ""
Write-Output (Format-CommandBlock -Text $(if ($ghPr) { $ghPr.output } else { "Skipped or unavailable." }))
Write-Output ""
Write-Output "### Recent workflow runs"
Write-Output ""
Write-Output (Format-CommandBlock -Text $(if ($ghRuns) { $ghRuns.output } else { "Skipped or unavailable." }))
Write-Output ""

Write-Output "## Candidate Ecosystem Roots"
Write-Output ""
foreach ($root in $candidateRoots) {
    Write-Output "- $($root.path)"
    foreach ($repo in $root.repos) {
        Write-Output "  - repo: $repo"
    }
}
Write-Output ""

Write-Output "## Skill Roots"
Write-Output ""
foreach ($root in $skillRoots) {
    Write-Output "- $($root.path)"
    foreach ($skill in $root.knownSkills) {
        Write-Output "  - $skill"
    }
}
Write-Output ""

Write-Output "## Agent Notes"
Write-Output ""
Write-Output "- If the active branch is main and the fix is repo-facing, create/use a proper branch and worktree before editing."
Write-Output "- If gh/auth/browser backend fails outside the repo, route to environment/session setup instead of repo code."
Write-Output "- If the same failed workflow pattern appears in sibling repos, find the template/source owner before patching one copy."

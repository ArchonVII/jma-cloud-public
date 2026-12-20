[CmdletBinding()]
param(
    [string]$CallId = "",
    [string]$Status = "started",
    [string]$Repo = "unknown",
    [string]$Worktree = "",
    [string]$RepairScope = "unknown",
    [string]$ImmediateHelp = "unknown",
    [string]$TriggerContext = "",
    [string]$TriggerContextFile = "",
    [string]$Diagnosis = "",
    [string]$DiagnosisFile = "",
    [string]$Fix = "",
    [string]$FixFile = "",
    [string]$AppliedTo = "",
    [string]$Verification = "",
    [string]$LogRoot = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Read-Field {
    param(
        [string]$Value,
        [string]$Path
    )

    if ($Path) {
        if (-not (Test-Path -LiteralPath $Path)) {
            throw "Field file not found: $Path"
        }
        return (Get-Content -LiteralPath $Path -Raw).Trim()
    }

    if ($Value) {
        return $Value.Trim()
    }

    return ""
}

function Format-Block {
    param(
        [string]$Title,
        [string]$Text
    )

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return "### $Title`n`n_not recorded_`n"
    }

    return "### $Title`n`n``````text`n$Text`n```````n"
}

if (-not $LogRoot) {
    $LogRoot = Join-Path $env:USERPROFILE ".agents\gamemaster"
}

if (-not $Worktree) {
    $Worktree = (Get-Location).Path
}

if (-not $CallId) {
    $CallId = "gm-" + (Get-Date -Format "yyyyMMdd-HHmmss") + "-" + ([guid]::NewGuid().ToString("N").Substring(0, 8))
}

New-Item -ItemType Directory -Path $LogRoot -Force | Out-Null
$logPath = Join-Path $LogRoot "page-gm-log.md"

if (-not (Test-Path -LiteralPath $logPath)) {
    @"
# Page GM Call Log

Durable record of Gamemaster workflow ecosystem incident reviews.

"@ | Set-Content -LiteralPath $logPath -Encoding UTF8
}

$timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"
$contextText = Read-Field -Value $TriggerContext -Path $TriggerContextFile
$diagnosisText = Read-Field -Value $Diagnosis -Path $DiagnosisFile
$fixText = Read-Field -Value $Fix -Path $FixFile

$entry = @()
$entry += "## $timestamp - $Status - $Repo"
$entry += ""
$entry += "- CallId: $CallId"
$entry += "- Repo: $Repo"
$entry += "- Worktree: $Worktree"
$entry += "- Repair scope: $RepairScope"
$entry += "- Immediate help: $ImmediateHelp"
if ($AppliedTo) {
    $entry += "- Applied to: $AppliedTo"
}
if ($Verification) {
    $entry += "- Verification: $Verification"
}
$entry += ""
$entry += (Format-Block -Title "Pasted Context" -Text $contextText)
$entry += (Format-Block -Title "Diagnosis" -Text $diagnosisText)
$entry += (Format-Block -Title "Fix / Application" -Text $fixText)
$entry += ""

Add-Content -LiteralPath $logPath -Value ($entry -join "`n") -Encoding UTF8

[pscustomobject]@{
    CallId = $CallId
    LogPath = $logPath
    Status = $Status
    Repo = $Repo
} | ConvertTo-Json -Compress

[CmdletBinding()]
param(
    [string]$CommitMessage = 'sync Obsidian README to GitHub',
    [switch]$NoPush
)

$ErrorActionPreference = 'Stop'
$repoRoot = [System.IO.Path]::GetFullPath($PSScriptRoot)
$sourcePath = Join-Path $repoRoot 'README.obsidian.md'
$destinationPath = Join-Path $repoRoot 'README.md'
$syncScriptPath = Join-Path $repoRoot 'sync-readme.ps1'

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    & git '-c' "safe.directory=$repoRoot" '-C' $repoRoot @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed (exit code $LASTEXITCODE): git $($Arguments -join ' ')"
    }
}

function Get-GitOutput {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    $output = & git '-c' "safe.directory=$repoRoot" '-C' $repoRoot @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed (exit code $LASTEXITCODE): git $($Arguments -join ' ')"
    }
    return (($output | ForEach-Object { $_.ToString() }) -join [Environment]::NewLine).Trim()
}

if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
    throw "Obsidian source file not found: $sourcePath"
}
if (-not (Test-Path -LiteralPath $syncScriptPath -PathType Leaf)) {
    throw "Sync script not found: $syncScriptPath"
}

$branchArguments = 'rev-parse', '--abbrev-ref', 'HEAD'
$branch = Get-GitOutput -Arguments $branchArguments
if ([string]::IsNullOrWhiteSpace($branch) -or $branch -eq 'HEAD') {
    throw 'Current checkout is detached or has no branch.'
}
$remoteArguments = 'remote', 'get-url', 'origin'
$remoteUrl = Get-GitOutput -Arguments $remoteArguments
if ([string]::IsNullOrWhiteSpace($remoteUrl)) {
    throw 'The origin remote is not configured.'
}

Write-Host '1/4 Sync README.obsidian.md -> README.md'
& powershell -NoProfile -ExecutionPolicy Bypass -File $syncScriptPath
if ($LASTEXITCODE -ne 0) {
    throw "Sync script failed (exit code $LASTEXITCODE)."
}

Write-Host '2/4 Validate GitHub README image paths'
$readmeContent = Get-Content -LiteralPath $destinationPath -Raw -Encoding UTF8
if ($readmeContent -match '!\[\[') {
    throw 'README.md still contains Obsidian wiki image syntax.'
}

$insideCodeFence = $false
$missingImages = New-Object 'System.Collections.Generic.List[string]'
$invalidImagePaths = New-Object 'System.Collections.Generic.List[string]'
foreach ($line in (Get-Content -LiteralPath $destinationPath -Encoding UTF8)) {
    if ($line -match '^\s*```') {
        $insideCodeFence = -not $insideCodeFence
        continue
    }
    if ($insideCodeFence) {
        continue
    }

    foreach ($match in [regex]::Matches($line, '!\[[^\]]*\]\(([^)]+)\)')) {
        $reference = $match.Groups[1].Value.Trim()
        if ($reference -match '^(https?://|/)') {
            continue
        }
        if ($reference -notmatch '^images/') {
            $invalidImagePaths.Add($reference)
            continue
        }
        $imagePath = Join-Path $repoRoot ($reference -replace '/', '\')
        if (-not (Test-Path -LiteralPath $imagePath -PathType Leaf)) {
            $missingImages.Add($reference)
        }
    }
}

if ($invalidImagePaths.Count -gt 0) {
    throw "README.md has local image references without images/: $($invalidImagePaths -join ', ')"
}
if ($missingImages.Count -gt 0) {
    throw "README.md references missing image files: $($missingImages -join ', ')"
}

Write-Host '3/4 Stage files and create commit'
$stageArguments = 'add', '--', 'README.md', 'README.obsidian.md', 'sync-readme.ps1', 'etcgithub.ps1', '.github/workflows/etcgithub.yml', 'images'
Invoke-Git -Arguments $stageArguments
$statusArguments = 'status', '--porcelain'
$stagedChanges = Get-GitOutput -Arguments $statusArguments
if ([string]::IsNullOrWhiteSpace($stagedChanges)) {
    Write-Host 'No changes to commit.'
    exit 0
}

$commitArguments = 'commit', '-m', $CommitMessage
Invoke-Git -Arguments $commitArguments

if ($NoPush) {
    Write-Host "Commit created; -NoPush was specified, so origin/$branch was not pushed."
    exit 0
}

Write-Host "4/4 Push to origin/$branch"
$pushArguments = 'push', 'origin', $branch
Invoke-Git -Arguments $pushArguments
Write-Host "Done: $remoteUrl"

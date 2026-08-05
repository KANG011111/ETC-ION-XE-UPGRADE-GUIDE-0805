[CmdletBinding()]
param(
    [string]$Source,
    [string]$Destination
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($Source)) {
    $Source = Join-Path $PSScriptRoot 'README.obsidian.md'
}
if ([string]::IsNullOrWhiteSpace($Destination)) {
    $Destination = Join-Path $PSScriptRoot 'README.md'
}

$sourcePath = [System.IO.Path]::GetFullPath($Source)
$destinationPath = [System.IO.Path]::GetFullPath($Destination)

if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
    throw "Source file not found: $sourcePath"
}

$content = Get-Content -LiteralPath $sourcePath -Raw -Encoding UTF8
$frontMatterPattern = '\A---\r?\n.*?\r?\n---\r?\n'
$content = [System.Text.RegularExpressions.Regex]::Replace($content, $frontMatterPattern, '', [System.Text.RegularExpressions.RegexOptions]::Singleline)

# Convert Obsidian wiki image links to standard Markdown links.
$content = $content -replace '!\[\[([^\]]+\.(?:jpg|jpeg|png|gif))\]\]', '![圖片](images/$1)'

# Add images/ to local image links while leaving external URLs and existing paths unchanged.
$localImagePattern = '(!\[[^\]]*\]\()(?!(?:https?://|/|images/))([^\)\r\n]+\.(?:jpg|jpeg|png|gif))(\))'
$content = $content -replace $localImagePattern, '${1}images/${2}${3}'

$content = $content -replace '\r\n?', "`n"
$content = $content.Trim() + "`n"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($destinationPath, $content, $utf8NoBom)
Write-Host "Generated GitHub README: $destinationPath"

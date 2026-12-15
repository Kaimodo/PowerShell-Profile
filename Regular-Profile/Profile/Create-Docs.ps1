<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Generates Markdown documentation from PowerShell scripts in Profile\func using Get-MarkdownHelp.ps1
#>

[CmdletBinding()]
param()

$ProfileRoot = Split-Path -Path $PSScriptRoot -Parent
$In = Join-Path -Path $PSScriptRoot -ChildPath "func"
$Out = Join-Path -Path $ProfileRoot -ChildPath "doc\enUS"
$GetMarkdownHelpScript = Join-Path -Path $PSScriptRoot -ChildPath "Get-MarkdownHelp.ps1"

Write-Host "ProfileRoot: $ProfileRoot" -ForegroundColor Green
Write-Host "In: $In" -ForegroundColor Green
Write-Host "Out: $Out" -ForegroundColor Green

if (-not (Test-Path -LiteralPath $GetMarkdownHelpScript)) {
    Write-Warning "Get-MarkdownHelp.ps1 not found at: $GetMarkdownHelpScript"
    return
}

if (-not (Test-Path -LiteralPath $Out)) {
    New-Item -ItemType Directory -Path $Out -Force | Out-Null
}

$files = Get-ChildItem -LiteralPath $In -Filter "*.ps1"

foreach ($file in $files) {
    Write-Host "Processing: $($file.BaseName)" -ForegroundColor Cyan
    $outName = Join-Path -Path $Out -ChildPath "$($file.BaseName).md"
    Write-Host "Output: $outName"

    try {
        & $GetMarkdownHelpScript -Path $file.FullName | Out-String | Set-Content -LiteralPath $outName -Encoding UTF8
    }
    catch {
        Write-Warning "Failed to generate docs for '$($file.Name)': $($_.Exception.Message)"
    }
}
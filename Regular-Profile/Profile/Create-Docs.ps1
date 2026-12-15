<#PSScriptInfo
.VERSION 0.6
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Generates Markdown documentation from PowerShell scripts in Profile\func using Get-MarkdownHelp.ps1
#>

<#
.SYNOPSIS
    Generates Markdown documentation from PowerShell scripts in Profile\func.
.DESCRIPTION
    Iterates over target cultures/languages, invokes Get-MarkdownHelp.ps1 for each script in Profile\func,
    writes Markdown files to doc\<lang>, and generates index files (<lang>.md and <lang>.markdown) in doc\.
.PARAMETER Languages
    Specifies the target language folders to generate (defaults to 'enUS' and 'deDE').
.EXAMPLE
    .\Create-Docs.ps1
.EXAMPLE
    .\Create-Docs.ps1 -Languages deDE
#>

[CmdletBinding()]
param(
    [ValidateSet('enUS', 'deDE')]
    [string[]]$Languages = @('enUS', 'deDE')
)

$ProfileRoot = Split-Path -Path $PSScriptRoot -Parent
$In = Join-Path -Path $PSScriptRoot -ChildPath "func"
$GetMarkdownHelpScript = Join-Path -Path $PSScriptRoot -ChildPath "Get-MarkdownHelp.ps1"

Write-Host "ProfileRoot: $ProfileRoot" -ForegroundColor Green
Write-Host "In: $In" -ForegroundColor Green

if (-not (Test-Path -LiteralPath $GetMarkdownHelpScript)) {
    Write-Warning "Get-MarkdownHelp.ps1 not found at: $GetMarkdownHelpScript"
    return
}

if (-not (Test-Path -LiteralPath $In)) {
    Write-Warning "Input folder not found at: $In"
    return
}

$GetMarkdownHelpCommand = Get-Command -Name $GetMarkdownHelpScript -ErrorAction SilentlyContinue
$SupportsLanguageParam = $false
if ($GetMarkdownHelpCommand -and $GetMarkdownHelpCommand.Parameters) {
    $SupportsLanguageParam = $GetMarkdownHelpCommand.Parameters.ContainsKey('Language') -or $GetMarkdownHelpCommand.Parameters.ContainsKey('Culture')
}

$files = Get-ChildItem -LiteralPath $In -Filter "*.ps1"

foreach ($lang in $Languages) {
    $Out = Join-Path -Path $ProfileRoot -ChildPath "doc\$lang"
    Write-Host "Language: $lang -> Out: $Out" -ForegroundColor Green

    if (-not (Test-Path -LiteralPath $Out)) {
        New-Item -ItemType Directory -Path $Out -Force | Out-Null
    }

    $generatedFiles = foreach ($file in $files) {
        Write-Host "Processing ($lang): $($file.BaseName)" -ForegroundColor Cyan
        $outName = Join-Path -Path $Out -ChildPath "$($file.BaseName).md"
        Write-Host "Output: $outName"

        try {
            $invokeParams = @{
                Path = $file.FullName
            }
            if ($SupportsLanguageParam) {
                if ($GetMarkdownHelpCommand.Parameters.ContainsKey('Language')) {
                    $invokeParams['Language'] = $lang
                }
                elseif ($GetMarkdownHelpCommand.Parameters.ContainsKey('Culture')) {
                    $invokeParams['Culture'] = $lang
                }
            }

            & $GetMarkdownHelpScript @invokeParams | Out-String | Set-Content -LiteralPath $outName -Encoding UTF8
            $file
        }
        catch {
            Write-Warning "Failed to generate docs for '$($file.Name)' ($lang): $($_.Exception.Message)"
        }
    }

    $docRoot = Split-Path -Path $Out -Parent
    $indexLines = [System.Collections.Generic.List[string]]::new()
    $indexLines.Add("# PowerShell Profile Reference ($lang)")
    $indexLines.Add("")
    foreach ($docFile in ($generatedFiles | Sort-Object -Property BaseName)) {
        $indexLines.Add("- [$($docFile.BaseName)]($lang/$($docFile.BaseName).md)")
    }

    $indexContent = $indexLines -join "`r`n"
    Set-Content -LiteralPath (Join-Path -Path $docRoot -ChildPath "$lang.md") -Value $indexContent -Encoding UTF8
    Set-Content -LiteralPath (Join-Path -Path $docRoot -ChildPath "$lang.markdown") -Value $indexContent -Encoding UTF8
}
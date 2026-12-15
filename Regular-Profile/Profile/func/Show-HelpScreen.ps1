<#PSScriptInfo
.VERSION 0.1
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Renders the compact profile help screen using Profile\Help-Themes.json
#>

<#
.SYNOPSIS
    Renders the compact profile help screen using Help-Themes.json.
.DESCRIPTION
    Loads theme settings and text sections from Help-Themes.json and prints a framed help screen to the console.
.PARAMETER ConfigPath
    Path to the Help-Themes.json configuration file.
.PARAMETER ThemeName
    Optional theme name to override ActiveTheme from the configuration.
.EXAMPLE
    Show-HelpScreen
.EXAMPLE
    Show-HelpScreen -ThemeName "Default"
#>

function Show-HelpScreen {
    [CmdletBinding()]
    param(
        [string]$ConfigPath = (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Help-Themes.json'),
        [string]$ThemeName
    )

    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        Write-Warning "Help-Themes.json nicht gefunden: $ConfigPath"
        return
    }

    try {
        $config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
    }
    catch {
        Write-Warning "Fehler beim Lesen von '$ConfigPath': $($_.Exception.Message)"
        return
    }

    if ($config.PSObject.Properties.Name -contains 'Block' -and -not [string]::IsNullOrEmpty($config.Block)) {
        $script:block = $config.Block
        $global:block = $config.Block
    }

    $selectedThemeName = if ($ThemeName) { $ThemeName } elseif ($config.ActiveTheme) { $config.ActiveTheme } else { 'Default' }
    $theme = $config.Themes.$selectedThemeName

    if ($null -eq $theme) {
        Write-Warning "Theme '$selectedThemeName' wurde in '$ConfigPath' nicht gefunden."
        return
    }

    $borderColor = if ($theme.BorderColor) { [string]$theme.BorderColor } else { 'DarkBlue' }
    $sections = @($theme.Sections)

    for ($s = 0; $s -lt $sections.Count; $s++) {
        $lines = @($sections[$s])
        $width = 40
        if ($lines.Count -gt 0 -and $lines[0].Text) {
            $width = ([string]$lines[0].Text).Length
        }

        $rule = '+' + ('-' * $width) + '+'
        Write-Host $rule -ForegroundColor $borderColor

        foreach ($entry in $lines) {
            $text = [string]$entry.Text
            Write-Host '|' -ForegroundColor $borderColor -NoNewline

            if (-not [string]::IsNullOrEmpty([string]$entry.Color)) {
                Write-Host $text -ForegroundColor ([string]$entry.Color) -NoNewline
            }
            else {
                Write-Host $text -NoNewline
            }

            Write-Host '|' -ForegroundColor $borderColor
        }
    }

    if ($sections.Count -gt 0) {
        $lastLines = @($sections[-1])
        $lastWidth = if ($lastLines.Count -gt 0 -and $lastLines[0].Text) { ([string]$lastLines[0].Text).Length } else { 40 }
        Write-Host ('+' + ('-' * $lastWidth) + '+') -ForegroundColor $borderColor
    }
}
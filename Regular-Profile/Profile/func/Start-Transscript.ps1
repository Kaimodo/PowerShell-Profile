<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Self-contained transcript starter with embedded helpers
#>

<#
.SYNOPSIS
    Starts or manages PowerShell session transcript logging.
.DESCRIPTION
    Configures and starts transcript recording and related helper routines for profile sessions.
.EXAMPLE
    .\Start-Transscript.ps1
#>
function Replace-InvalidFileCharacters {
    param(
        [string]$StringIn,
        [string]$ReplacementChar = '-'
    )

    $invalidChars = [System.IO.Path]::GetInvalidFileNameChars()
    $pattern = '[' + [Regex]::Escape(-join $invalidChars) + ']'
    $StringIn -replace $pattern, $ReplacementChar
}

function Test-ConsoleHost {
    return ($host.Name -match 'consolehost')
}

function Get-TranscriptName {
    $date = Get-Date -Format 's'
    $safeDate = Replace-InvalidFileCharacters -StringIn $date -ReplacementChar '-'
    return "PowerShell_Transcript.$env:COMPUTERNAME.$safeDate.txt"
}

function Start-Transscript {
    [CmdletBinding()]
    param(
        [string]$TranscriptDirectory
    )

    if (-not (Test-ConsoleHost)) {
        Write-Warning "Start-Transscript abgebrochen: Host ist '$($host.Name)' (erwartet: ConsoleHost)."
        return
    }

    $targetDir = if ($TranscriptDirectory) {
        $TranscriptDirectory
    }
    elseif ($Environment -and $Environment.Paths.Transcripts) {
        $Environment.Paths.Transcripts
    }
    elseif (Get-Variable -Name doc -Scope Global -ErrorAction SilentlyContinue) {
        $global:doc
    }
    else {
        Join-Path -Path $HOME -ChildPath 'Documents'
    }

    if (-not (Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }

    $transcriptPath = Join-Path -Path $targetDir -ChildPath (Get-TranscriptName)

    try {
        Start-Transcript -Path $transcriptPath -ErrorAction Stop | Out-Null
        Write-Host "Transcript gestartet: $transcriptPath" -ForegroundColor Green
    }
    catch {
        Write-Warning "Start-Transcript fehlgeschlagen: $($_.Exception.Message)"
    }
}

Set-Alias -Name rifc -Value Replace-InvalidFileCharacters -ErrorAction SilentlyContinue | Out-Null
Set-Alias -Name tch -Value Test-ConsoleHost -ErrorAction SilentlyContinue | Out-Null
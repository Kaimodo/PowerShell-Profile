<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Prompts for a yes/no response with a configurable timeout
#>

<#
.SYNOPSIS
    Prompts for a yes/no response with a configurable timeout.
.DESCRIPTION
    Waits for a key press (J/Y for yes, N or Enter for no) up to TimeoutSeconds and falls back to false on timeout or non-console hosts.
.PARAMETER Prompt
    The prompt message shown to the user.
.PARAMETER TimeoutSeconds
    Number of seconds to wait before returning the default response ($false).
.EXAMPLE
    Read-YesNoWithTimeout -Prompt "Continue?" -TimeoutSeconds 5
#>
function Read-YesNoWithTimeout {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Prompt,

        [int]$TimeoutSeconds = 3
    )

    $isConsoleHost = if (Get-Command -Name Test-ConsoleHost -ErrorAction SilentlyContinue) {
        Test-ConsoleHost
    }
    else {
        $Host.Name -match 'consolehost'
    }

    if (-not $isConsoleHost -or [Console]::IsInputRedirected) {
        return $false
    }

    Write-Host "$Prompt [J/N] (Standard: N in ${TimeoutSeconds}s): " -NoNewline -ForegroundColor Yellow

    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    $choice = $null

    while ($stopwatch.Elapsed.TotalSeconds -lt $TimeoutSeconds) {
        if ([Console]::KeyAvailable) {
            $key = [Console]::ReadKey($true)
            switch ($key.KeyChar.ToString().ToUpperInvariant()) {
                'J'  { $choice = $true }
                'Y'  { $choice = $true }
                'N'  { $choice = $false }
                "`r" { $choice = $false }
            }
            if ($null -ne $choice) {
                break
            }
        }
        Start-Sleep -Milliseconds 100
    }

    $stopwatch.Stop()

    if ($null -eq $choice) {
        Write-Host "Nein (Timeout)" -ForegroundColor DarkGray
        return $false
    }

    Write-Host ($(if ($choice) { "Ja" } else { "Nein" })) -ForegroundColor $(if ($choice) { "Green" } else { "Red" })
    return $choice
}
## content of .\Read-YesNoWithTimeout.ps1 ##
<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Set common Aliasses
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
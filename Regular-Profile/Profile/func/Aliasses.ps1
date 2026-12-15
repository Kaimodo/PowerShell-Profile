<#PSScriptInfo
.VERSION 0.5
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Set common aliases, directory helpers, and elevation/safe-remove commands
#>

<#
.SYNOPSIS
    Configures common aliases and helper commands for the PowerShell profile.
.DESCRIPTION
    Sets aliases (dir, ls, sudo, rm) and defines cdirl, Invoke-Elevated, and Remove-ItemSafely.
.EXAMPLE
    Invoke-Elevated pwsh
#>

Set-Alias -Name dir -Value Get-ChildItem -Option AllScope
Set-Alias -Name ls  -Value Get-ChildItem -Option AllScope

function cdirl {
    Get-ChildItem @args | Format-List
}

function Invoke-Elevated {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Arguments
    )

    if (-not $Arguments) {
        Start-Process -FilePath (Get-Process -Id $PID).Path -Verb RunAs
        return
    }

    $argString = ($Arguments | ForEach-Object {
        if ($_ -match '\s') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ }
    }) -join ' '

    Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList "-NoExit -Command $argString" -Verb RunAs
}

function Remove-ItemSafely {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromRemainingArguments = $true)]
        [string[]]$Path,

        [switch]$Recurse,
        [switch]$Force
    )

    process {
        foreach ($item in $Path) {
            if (Test-Path -LiteralPath $item) {
                Remove-Item -LiteralPath $item -Recurse:$Recurse -Force:$Force -WhatIf:$WhatIfPreference -Confirm:$ConfirmPreference
            }
            else {
                Write-Warning "Remove-ItemSafely: Pfad nicht gefunden: '$item'"
            }
        }
    }
}

if (Get-Command -Name Invoke-Elevated -ErrorAction SilentlyContinue) {
    Set-Alias -Name sudo -Value Invoke-Elevated -Option AllScope
}
else {
    Write-Warning "Aliasses.ps1: Funktion 'Invoke-Elevated' nicht gefunden; Alias 'sudo' wurde nicht gesetzt."
}

if (Get-Command -Name Remove-ItemSafely -ErrorAction SilentlyContinue) {
    Set-Alias -Name rm -Value Remove-ItemSafely -Option AllScope
}
else {
    Write-Warning "Aliasses.ps1: Funktion 'Remove-ItemSafely' nicht gefunden; Alias 'rm' wurde nicht ueberschrieben."
}
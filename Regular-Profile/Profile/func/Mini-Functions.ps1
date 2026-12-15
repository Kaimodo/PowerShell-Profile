<#PSScriptInfo
.VERSION 0.5
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Mini helper functions
#>
<#
.SYNOPSIS
    Provides small utility functions and helpers for the PowerShell profile.
.DESCRIPTION
    Defines lightweight helper functions used across interactive PowerShell sessions and profile scripts.
.EXAMPLE
    Get-Help -Name Mini-Functions
#>

# Directory traversal
function cd...  { Set-Location ..\.. }
function cd.... { Set-Location ..\..\.. }

# File hashes
function md5    { Get-FileHash -Algorithm MD5 @args }
function sha1   { Get-FileHash -Algorithm SHA1 @args }
function sha256 { Get-FileHash -Algorithm SHA256 @args }

# Quick editor launch
function n      { notepad @args }
function nppedit {
    param([Parameter(Mandatory = $true)][string]$File)
    & "${env:ProgramFiles(x86)}\Notepad++\notepad++.exe" $File
}

# Work Folders drive (global scope so it persists after profile load)
$workFoldersPath = Join-Path -Path $env:USERPROFILE -ChildPath "Work Folders"
if (Test-Path -LiteralPath $workFoldersPath) {
    if (-not (Get-PSDrive -Name "Work" -ErrorAction SilentlyContinue)) {
        New-PSDrive -Name "Work" -PSProvider FileSystem -Root $workFoldersPath -Description "Work Folders" -Scope Global | Out-Null
    }
    function Work: { Set-Location Work: }
}

# Text-to-speech helper
function Talk-To-Me {
    param([Parameter(Mandatory = $true)][string]$Text)
    Add-Type -AssemblyName System.Speech
    $voice = New-Object System.Speech.Synthesis.SpeechSynthesizer
    $voice.SelectVoice("Microsoft Zira Desktop")
    $voice.Speak($Text)
}

#Test for Elevation
function Test-IsAdmin {
    [CmdletBinding()]
    param()

    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

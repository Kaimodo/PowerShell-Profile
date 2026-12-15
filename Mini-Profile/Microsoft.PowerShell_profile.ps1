<#PSScriptInfo
.VERSION 0.8
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
	MAKRO-Profile Script
#>

#region comments
#
# https://ameliorated.io/ Win 10 debloater
#

##############################################
# https://github.com/ChrisTitusTech/winutil  #
# iwr -useb https://christitus.com/win | iex #
##############################################


#----------------------------------------
# oh-my-posh --init --shell pwsh --config .\ohmyposhv3-v2.json | Invoke-Expression

#ohmyPosh
# winget install JanDeDobbeleer.OhMyPosh -s winget

## Set your PowerShell execution policy
#Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Force

## Install Chocolatey
#iwr https://chocolatey.org/install.ps1 -UseBasicParsing | iex

## Install Chocolatey packages
#choco install git.install -y
#choco install conemu -y

## Install PowerShell modules
#Install-PackageProvider NuGet -MinimumVersion '2.8.5.201' -Force
#Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
#Install-Module -Name 'posh-git'
#Install-Module -Name 'posh-sshell'

#----------------------------------------------------------
# GIT
# https://github.com/janikvonrotz/awesome-powershell
#----------------------------------------------------------

# ssh-keygen -t ed25519 -C "kaikrutscho@gmail.com" -f $env:USERPROFILE/.ssh/id_rsa
# Add-SshKey $env:USERPROFILE/.ssh/id_rsa

# git config --global user.email "kaikrutscho@gmail.com"
# git config --global user.name "kaimodo"
# git config --global push.default simple
# git config --global core.ignorecase false
# git config --global core.autocrlf true

#endregion

#region voice
#https://mattblogsit.com/oob/powershell-pranks-making-work-fun-with-creepy-voices
#$voice = New-Object -ComObject Sapi.spvoice
#$voice | Get-Member
#$voice.GetInstalledVoices().VoiceInfo

# Set the speed - positive numbers are faster, negative numbers, slower
#$voice.rate = 0

# Say something
#$voice.speak("Starting powerShell!")

#function TextToSpeech {
#param([Parameter(Mandatory=$true)]$Text, [switch]$Fast, [switch]$Slow)
#$VoiceObject = New-Object -ComObject SAPI.SpVoice
#if ($Slow) { $VoiceObject.Rate = -8 }
#if ($Fast) { $VoiceObject.Rate = +3 }
#$VoiceObject.Speak($text) | Out-Null}
#TextToSpeech -Text "Hello! My name is Eddie Jackson."
#TextToSpeech -Text "Hello! My name is Eddie Jackson." -Slow
#TextToSpeech -Text "Hello! My name is Eddie Jackson." -Fast

#endregion

#region FirstFunction
function Replace-InvalidFileCharacters {
    param(
        $stringIn,
        $replacementChar
    )
    # Replace-InvalidFileCharacters "my?string"
    # Replace-InvalidFileCharacters (get-date).tostring()
    $stringIn -replace "[$( [System.IO.Path]::GetInvalidFileNameChars() )]", $replacementChar
}

function Test-ConsoleHost {
    if ($host.Name -match 'consolehost') { $true }
    else { $false }
}

function Get-TranscriptName {
    $date = Get-Date -Format s
    "{0}.{1}.{2}.txt" -f "PowerShell_Transcript", $env:COMPUTERNAME,
        (rifc -stringIn $date.ToString() -replacementChar "-")
}

Set-Alias -Name rifc -Value Replace-InvalidFileCharacters | Out-Null
Set-Alias -Name tch -Value Test-ConsoleHost | Out-Null

if (-not (Get-Variable -Name doc -Scope Global -ErrorAction SilentlyContinue)) {
    $documentsPath = Join-Path -Path $HOME -ChildPath 'Documents'
    New-Variable -Name doc -Value $documentsPath `
                 -Description "My documents library. Profile created" `
                 -Option ReadOnly -Scope "Global"
}

if (-not (Get-Variable -Name backupHome -Scope Global -ErrorAction SilentlyContinue)) {
    $backupPath = Join-Path -Path $doc -ChildPath 'WindowsPowerShell\profileBackup'
    New-Variable -Name backupHome -Value $backupPath `
                 -Description "Folder for profile backups. Profile created" `
                 -Option ReadOnly -Scope "Global"
}

$profileDir     = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Path $PROFILE -Parent }
$cfgDir         = Join-Path -Path $profileDir -ChildPath 'Profile'
$powerTabConfig = Join-Path -Path $cfgDir -ChildPath 'PowerTabConfig.xml'
$ompConfig      = Join-Path -Path $cfgDir -ChildPath 'ohmyposhv3-v2.json'
$startScreen    = Join-Path -Path $cfgDir -ChildPath 'StartScreen.ps1'
$helpScreen     = Join-Path -Path $cfgDir -ChildPath 'HelpScreen.ps1'
$helpThemes     = Join-Path -Path $cfgDir -ChildPath 'Help-Themes.json'

function Invoke-Elevated {
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Command,

        [Parameter(Position = 1)]
        [string[]]$ArgumentList
    )

    $pwshExe = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh.exe' } else { 'powershell.exe' }

    if ($Command) {
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($Command))
        Start-Process -FilePath $pwshExe -Verb RunAs -ArgumentList @('-NoProfile', '-EncodedCommand', $encoded)
    }
    elseif ($ArgumentList) {
        Start-Process -FilePath $pwshExe -Verb RunAs -ArgumentList $ArgumentList
    }
    else {
        Start-Process -FilePath $pwshExe -Verb RunAs
    }
}

function Remove-ItemSafely {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName')]
        [string[]]$Path,

        [switch]$Recurse,
        [switch]$Force
    )

    process {
        foreach ($target in $Path) {
            if (-not (Test-Path -LiteralPath $target)) {
                Write-Warning "Pfad nicht gefunden, überspringe: $target"
                continue
            }

            if ($PSCmdlet.ShouldProcess($target, 'Remove-Item')) {
                Remove-Item -LiteralPath $target -Recurse:$Recurse -Force:$Force -ErrorAction Stop
            }
        }
    }
}

function BackUp-Profile {
    param([string]$destination = $backupHome)
    if (-not (Test-Path -LiteralPath $destination)) {
        New-Item -Path $destination -ItemType Directory -Force | Out-Null
    }
    $date = Get-Date -Format s
    $backupName = "{0}.{1}.{2}.{3}" -f $env:COMPUTERNAME, $env:USERNAME,
        (rifc -stringIn $date.ToString() -replacementChar "-"),
        (Split-Path -Path $PROFILE -Leaf)
    $targetBackupPath = Join-Path -Path $destination -ChildPath $backupName
    Copy-Item -LiteralPath $PROFILE -Destination $targetBackupPath -Force
}

function Load-Module {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Name,

        [object[]]$ArgumentList,

        [switch]$PassThru
    )

    $existing = Get-Module -Name $Name -ErrorAction SilentlyContinue
    if ($existing) {
        if ($PassThru) {
            return $existing
        }
        return
    }

    try {
        $importParams = @{
            Name        = $Name
            PassThru    = $true
            ErrorAction = 'Stop'
        }
        if ($PSBoundParameters.ContainsKey('ArgumentList') -and $null -ne $ArgumentList) {
            $importParams['ArgumentList'] = $ArgumentList
        }

        $imported = Import-Module @importParams
        if ($PassThru) {
            return $imported
        }
    }
    catch {
        Write-Warning "Modul '$Name' konnte nicht geladen werden (ggf. mit 'Install-Module $Name -Scope CurrentUser' installieren)."
    }
}

#endregion

#region shortcuts

# Drive shortcuts
function HKLM: { Set-Location HKLM: }
function HKCU: { Set-Location HKCU: }
function Env:  { Set-Location Env: }

# Git
function gcom {
    git add .
    git commit -m "$args"
}
function lazyg {
    git add .
    git commit -m "$args"
    git push
}
#endregion

#region allias
Remove-Item alias:cls -ErrorAction SilentlyContinue
Set-Alias -Name dir -Value Get-ChildItem -Option AllScope
Set-Alias -Name ls -Value Get-ChildItem -Option AllScope
Set-Alias sudo Invoke-Elevated
Set-Alias rm Remove-ItemSafely -Option AllScope
function cdirl { Get-ChildItem @args | Format-List }
#endregion

#region Basic
Set-Location C:\
if (Get-Command -Name Start-SshAgent -ErrorAction SilentlyContinue) {
    Start-SshAgent -Quiet
}
else {
    Write-Warning "Start-SshAgent nicht verfügbar: Module wie 'posh-git' oder 'posh-sshell' sind nicht geladen oder installiert."
}

if (tch) {
    $transcriptFile = Join-Path -Path $doc -ChildPath $(Get-TranscriptName)
    Start-Transcript -Path $transcriptFile
}
#endregion

#region Functions
function whoami { (Get-Content env:\userdomain) + "\" + (Get-Content env:\username) }
function nppedit ($file) { & "${env:ProgramFiles(x86)}\Notepad++\notepad++.exe" $file }
function touch ($file) { echo "" >> $file }
function cls { Clear-Host; Write-Host $block -ForegroundColor Green }

function Talk-To-Me([string]$str) {
    Add-Type -AssemblyName System.speech
    $voice = New-Object System.Speech.Synthesis.SpeechSynthesizer
    $voice.SelectVoice("Microsoft Zira Desktop")
    $voice.Speak($str)
}

function Get-PubIP {
    Invoke-RestMethod -Uri ('http://ipinfo.io/' + (Invoke-WebRequest -Uri "http://ifconfig.me/ip").Content)
}

function AddTo-SystemPath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string[]]$PathToAdd,

        [ValidateSet('User', 'Machine')]
        [string]$Scope = 'User'
    )

    process {
        if ($Scope -eq 'Machine') {
            $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
            if (-not $isAdmin) {
                Write-Warning "Für Scope 'Machine' werden Administratorrechte benötigt. Nutze stattdessen 'User' oder starte die Shell erhöht."
                return
            }
        }

        $persistedPath = [Environment]::GetEnvironmentVariable('Path', $Scope)
        $entries = @($persistedPath -split ';' | Where-Object { $_ -ne '' })
        $changed = $false

        foreach ($rawPath in $PathToAdd) {
            $cleanPath = $rawPath.Trim().TrimEnd('\', '/')
            if ([string]::IsNullOrWhiteSpace($cleanPath)) {
                continue
            }

            if ($entries -contains $cleanPath) {
                Write-Host "Pfad bereits in '$Scope' vorhanden: $cleanPath"
                continue
            }

            $entries += $cleanPath
            $changed = $true
            Write-Host "Füge dauerhaft zu '$Scope' hinzu: $cleanPath"
        }

        if ($changed) {
            $newPersistedPath = $entries -join ';'
            [Environment]::SetEnvironmentVariable('Path', $newPersistedPath, $Scope)
            Update-Path
        }
    }
}

function Update-Path {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
}

function Show-Path {
    param(
        [Alias('Look')]
        [string]$Search
    )

    $machine = [System.Environment]::GetEnvironmentVariable("Path", "Machine") -split ';'
    $user    = [System.Environment]::GetEnvironmentVariable("Path", "User") -split ';'

    $results = $env:Path -split ';' | Where-Object { $_ -ne '' } | ForEach-Object {
        $scope = if ($_ -in $machine) { "Machine" } elseif ($_ -in $user) { "User" } else { "Session" }
        [PSCustomObject]@{
            Scope = $scope
            Path  = $_
        }
    }

    if ($Search) {
        $results | Where-Object { $_.Path -like "*$Search*" }
    }
    else {
        $results
    }
}

function GodMode {
    <#
    .SYNOPSIS
        Access GodMode tools
    .EXAMPLE
        GodMode
    #>
    $GodPath = Join-Path -Path ([Environment]::GetFolderPath("Desktop")) -ChildPath "GodMode.{ED7BA470-8E54-465E-825C-99712043E01C}"

    if (-not (Test-Path -LiteralPath $GodPath)) {
        New-Item -Type Directory -Path $GodPath -Force | Out-Null
    }

    Start-Process -FilePath $GodPath
}

function Search-AllTextFiles {
    param(
        [Parameter(Mandatory = $true, Position = 0)]$Pattern,
        [switch]$CaseSensitive,
        [switch]$SimpleMatch
    )

    Get-ChildItem . * -Recurse -Exclude ('*.dll','*.pdf','*.pdb','*.zip','*.exe','*.jpg','*.gif','*.png','*.ico','*.svg','*.bmp','*.psd','*.cache','*.doc','*.docx','*.xls','*.xlsx','*.dat','*.mdf','*.nupkg','*.snk','*.ttf','*.eot','*.woff','*.tdf','*.gen','*.cfs','*.map','*.min.js','*.data') |
        Select-String -Pattern:$Pattern -SimpleMatch:$SimpleMatch -CaseSensitive:$CaseSensitive
}
#endregion

#region Chocolatey
$ChocolateyProfile = Join-Path -Path $env:ChocolateyInstall -ChildPath "helpers\chocolateyProfile.psm1"
if ($env:ChocolateyInstall -and (Test-Path -LiteralPath $ChocolateyProfile)) {
    Import-Module -Name $ChocolateyProfile
}
#endregion

#region Modules
$moduleTimer = [System.Diagnostics.Stopwatch]::StartNew()

Write-Host " Loading Modules...           " -ForegroundColor Green
Load-Module -Name 'PSReadLine' -PassThru
Load-Module -Name 'Terminal-Icons' -PassThru # https://www.powershellgallery.com/packages/Terminal-Icons/0.11.0

if (Test-Path -LiteralPath $powerTabConfig) {
    Load-Module -Name 'PowerTab' -ArgumentList $powerTabConfig -PassThru
}
else {
    Write-Warning "PowerTab-Config nicht gefunden: $powerTabConfig"
}

$moduleTimer.Stop()
$elapsedSeconds = [math]::Round($moduleTimer.Elapsed.TotalSeconds, 2)
Write-Host " Modules loaded in $elapsedSeconds s." -ForegroundColor DarkCyan
#endregion

##region Startup
if (Test-Path -LiteralPath $helpScreen) {
    . $helpScreen
    if (Get-Command -Name Show-HelpScreen -ErrorAction SilentlyContinue) {
        Show-HelpScreen -ConfigPath $helpThemes
    }
}
else {
    Write-Warning "HelpScreen-Skript nicht gefunden: $helpScreen"
}

if (Test-Path -LiteralPath $startScreen) {
    . $startScreen
    if (Get-Command -Name Write-StartScreen -ErrorAction SilentlyContinue) {
        Write-StartScreen
    }
}
else {
    Write-Warning "StartScreen-Skript nicht gefunden: $startScreen"
}

if (Test-Path -LiteralPath $ompConfig) {
    $ompShell = if ($PSVersionTable.PSVersion.Major -ge 6) { "pwsh" } else { "powershell" }
    oh-my-posh --init --shell $ompShell --config $ompConfig | Invoke-Expression
}
else {
    Write-Warning "Oh-My-Posh-Config nicht gefunden: $ompConfig"
}
#endregion
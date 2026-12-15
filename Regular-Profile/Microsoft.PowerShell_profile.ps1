<#PSScriptInfo
.VERSION 0.10
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
	MINI-Profile Script
#>

using namespace System.Management.Automation.Host

[CmdletBinding()]
Param()

#region Globals
$global:ProfileRoot = $PSScriptRoot
#endregion

#region Helper-Function
function Get-TimeStamp {
    Param(
        [switch]$NoWrap,
        [switch]$Utc
    )

    $dt = Get-Date
    if ($Utc) {
        $dt = $dt.ToUniversalTime()
    }
    $str = "{0:MM/dd/yy} {0:HH:mm:ss}" -f $dt
    if (-not $NoWrap) {
        $str = "[$str]"
    }
    return $str
}
#endregion

#region Lock-File
$LockFile = Join-Path -Path $ProfileRoot -ChildPath "Profile.lock"

if (Test-Path -LiteralPath $LockFile) {
    $lockPid = Get-Content -LiteralPath $LockFile -ErrorAction SilentlyContinue | Select-Object -First 1
    $isRunning = $false
    if ($lockPid -match '^\d+$') {
        $isRunning = $null -ne (Get-Process -Id ([int]$lockPid) -ErrorAction SilentlyContinue)
    }

    if ($isRunning) {
        Write-Warning "$(Get-TimeStamp)[PROFILE] Another profile instance (PID $lockPid) is running, skipping profile load."
        return
    }
    else {
        Remove-Item -LiteralPath $LockFile -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "$(Get-TimeStamp)[PROFILE] No other instance found, continuing boot..." -ForegroundColor Green
Set-Content -LiteralPath $LockFile -Value $PID -Force
#endregion

#region Load Environment.json
$EnvPath = Join-Path -Path $ProfileRoot -ChildPath "Profile"
$envJsonPath = Join-Path -Path $EnvPath -ChildPath "environment.json"
$Environment = if (Test-Path -LiteralPath $envJsonPath) {
    Get-Content -LiteralPath $envJsonPath -Raw | ConvertFrom-Json
}
else {
    Write-Warning "$(Get-TimeStamp)[PROFILE] environment.json not found at $envJsonPath"
    $null
}
#endregion

#region Check for Updates
# TODO: Code for Auto Update
#endregion

#region Dot-Source relevant Functions
Write-Host "$(Get-TimeStamp)[PROFILE] Loading Functions" -ForegroundColor Blue
$FuncPath = Join-Path -Path $EnvPath -ChildPath "func"

if (Test-Path -LiteralPath $FuncPath) {
    Get-ChildItem -LiteralPath $FuncPath -Filter "*.ps1" | Sort-Object -Property Name | ForEach-Object {
        Write-Host "$(Get-TimeStamp)[PROFILE] Function: $($_.Name)" -ForegroundColor Blue
        . $_.FullName
    }
}
else {
    Write-Warning "$(Get-TimeStamp)[PROFILE] Function directory not found: $FuncPath"
}
#endregion

#region Transcript
if (-not (Get-Variable -Name doc -Scope Global -ErrorAction SilentlyContinue)) {
    $documentsPath = Join-Path -Path $HOME -ChildPath 'Documents'
    New-Variable -Name doc -Value $documentsPath `
                 -Description "My documents library. Profile created" `
                 -Option ReadOnly -Scope "Global"
}

if (Get-Command -Name Start-Transscript -ErrorAction SilentlyContinue) {
    Start-Transscript
}
#endregion

#region Modules
$PowerTabConfig = Join-Path -Path $EnvPath -ChildPath "PowerTabConfig.xml"

$isAdminSession = if (Get-Command -Name Test-IsAdmin -ErrorAction SilentlyContinue) {
    Test-IsAdmin
}
else {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if ($isAdminSession) {
    if (Read-YesNoWithTimeout -Prompt "Search for Updates to your Modules?" -TimeoutSeconds 3) {
        Write-Host "$(Get-TimeStamp)[PROFILE] Searching for Module-Updates" -ForegroundColor Green
        if (Get-Command -Name Update-Modules -ErrorAction SilentlyContinue) {
            Update-Modules
        }
    }
    else {
        Write-Host "$(Get-TimeStamp)[PROFILE] Skipped Module-Update check" -ForegroundColor Red
    }
}
else {
    Write-Verbose "$(Get-TimeStamp)[PROFILE] Not running as Administrator; skipping module update prompt."
}

$ModulePath = $EnvPath
Write-Verbose "$(Get-TimeStamp)[PROFILE] Path to Modules.json: $ModulePath"

$currentPSVersion = $PSVersionTable.PSVersion
$PSV = $currentPSVersion.ToString()

$loadModuleList = {
    param(
        [object[]]$ModuleList,
        [bool]$AllowPowerTab = $true
    )

    foreach ($Mod in $ModuleList) {
        $rawVersion = [string]$Mod.Version
        if ([string]::IsNullOrWhiteSpace($rawVersion)) {
            $minVersion = [version]"0.0"
        }
        elseif ($rawVersion -match '^\d+$') {
            $minVersion = [version]"$rawVersion.0"
        }
        else {
            $minVersion = [version]$rawVersion
        }

        if ($minVersion -le $currentPSVersion) {
            if ($Mod.Name -ne "PowerTab") {
                Load-Module -Name $Mod.Name
            }
            elseif ($AllowPowerTab) {
                Load-Module -Name $Mod.Name -ArgumentList $PowerTabConfig
            }
        }
        else {
            Write-Host "$(Get-TimeStamp)[PROFILE] Module: $($Mod.Name).$($Mod.Version) is not Supported by your Powershell Version: $($PSV)" -ForegroundColor Red
        }
    }
}

$sampleMode = $Environment -and ($Environment.Variables.SampleMode -eq $true)
$moduleSet = if ($sampleMode) {
    $moduleJsonPath = Join-Path -Path $ModulePath -ChildPath "module.json.sample"
    Write-Host "$(Get-TimeStamp)[PROFILE] Samples" -ForegroundColor Red
    Write-Host "$(Get-TimeStamp)[PROFILE] Change SampleMode to false in '/Profile/environment.json' when you are done with testing" -ForegroundColor Red
    (Get-Content -LiteralPath $moduleJsonPath -Raw | ConvertFrom-Json).MyModules | Select-Object -First 1
}
else {
    Write-Host "$(Get-TimeStamp)[PROFILE] WorkMode" -ForegroundColor Green
    $moduleJsonPath = Join-Path -Path $ModulePath -ChildPath "module.json"
    (Get-Content -LiteralPath $moduleJsonPath -Raw | ConvertFrom-Json).MyModules | Select-Object -First 1
}

if ($null -ne $moduleSet) {
    & $loadModuleList -ModuleList $moduleSet.Normal.Modules -AllowPowerTab $true

    if (Read-YesNoWithTimeout -Prompt "Install Extended Modules?" -TimeoutSeconds 3) {
        Write-Host "$(Get-TimeStamp)[PROFILE] ExtendedModules" -ForegroundColor Green
        & $loadModuleList -ModuleList $moduleSet.Extended.Modules -AllowPowerTab $false
    }
    else {
        Write-Host "$(Get-TimeStamp)[PROFILE] Extended Modules not loaded" -ForegroundColor Red
    }
}
else {
    Write-Warning "$(Get-TimeStamp)[PROFILE] No 'MyModules' entries found in $moduleJsonPath"
}
#endregion

#region Start Profile
Write-Host "$(Get-TimeStamp)[PROFILE] Initializing Profile" -ForegroundColor Blue

$ompConfig = Join-Path -Path $EnvPath -ChildPath "ohmyposhv3-v2.json"
if ((Get-Command -Name oh-my-posh -ErrorAction SilentlyContinue) -and (Test-Path -LiteralPath $ompConfig)) {
    $ompShell = if ($PSVersionTable.PSVersion.Major -ge 6) { "pwsh" } else { "powershell" }
    oh-my-posh --init --shell $ompShell --config $ompConfig | Invoke-Expression
}
#endregion

#region Chocolatey
$ChocolateyProfile = Join-Path -Path $env:ChocolateyInstall -ChildPath "helpers\chocolateyProfile.psm1"
if ($env:ChocolateyInstall -and (Test-Path -LiteralPath $ChocolateyProfile)) {
    Import-Module -Name $ChocolateyProfile
}
#endregion

$helpThemesPath = Join-Path -Path $EnvPath -ChildPath "Help-Themes.json"
if ((Get-Command -Name Show-HelpScreen -ErrorAction SilentlyContinue) -and (Test-Path -LiteralPath $helpThemesPath)) {
    Show-HelpScreen -ConfigPath $helpThemesPath
}

if (Get-Command -Name Write-StartScreen -ErrorAction SilentlyContinue) {
    Write-StartScreen
}

#region Remove the lock file when the script finishes
if (Test-Path -LiteralPath $LockFile) {
    Remove-Item -LiteralPath $LockFile -Force -ErrorAction SilentlyContinue
}
#endregion
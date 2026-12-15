<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Checks installed PowerShell modules for available updates and optionally updates them.
.LINK
    [1]: https://www.github.com/Kaimodo/PowerShell-Profile
    [2]: https://sqladm.in/posts/check-if-you-have-old-versions-of-modules/
#>

function Update-Modules {
    <#
    .SYNOPSIS
        Update Installed Modules
    .DESCRIPTION
        Checks installed PowerShell modules against PSGallery and optionally updates outdated ones.
    .EXAMPLE
        PS> Update-Modules
    .NOTES
        Author: Kai Krutscho
    .LINK
        [1]: https://www.github.com/Kaimodo/PowerShell-Profile
        [2]: https://sqladm.in/posts/check-if-you-have-old-versions-of-modules/
    #>
    [CmdletBinding()]
    param()

    begin {
        $FunctionName = $MyInvocation.MyCommand.Name
        Write-Verbose "$FunctionName : Begin."
        $prevErrorAction = $ErrorActionPreference

        if (-not (Get-Command -Name Get-TimeStamp -ErrorAction SilentlyContinue)) {
            function global:Get-TimeStamp {
                param(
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
        }

        [string]$logFilePrefix = 'Update-Modules_'
        [string]$logFileDateFormat = 'yyyyMMdd_HHmmss'
        [int]$logFileRetentionDays = 30
        [string]$logFileFolderPath = ''
        $startedOwnTranscript = $false

        $baseProfileRoot = if ($ProfileRoot) { $ProfileRoot } else { Split-Path -Path $PSScriptRoot -Parent }
        $envDir = Join-Path -Path $baseProfileRoot -ChildPath 'Profile'
        $envFile = Join-Path -Path $envDir -ChildPath 'environment.json'

        if (Test-Path -LiteralPath $envFile) {
            $Environment = Get-Content -LiteralPath $envFile -Raw | ConvertFrom-Json

            if ($Environment.Variables.ErrorActionPreference) {
                $ErrorActionPreference = [string]$Environment.Variables.ErrorActionPreference
            }
            else {
                $ErrorActionPreference = 'Stop'
            }

            if ($Environment.Variables.Logging -eq $true -and $Environment.Variables.LogPath) {
                $relLogPath = ([string]$Environment.Variables.LogPath).TrimStart('\', '/')
                $logFileFolderPath = Join-Path -Path $envDir -ChildPath $relLogPath
            }
        }
        else {
            $ErrorActionPreference = 'Stop'
            $logFileFolderPath = Join-Path -Path $envDir -ChildPath 'log'
        }

        Write-Verbose "$(Get-TimeStamp):$FunctionName : ErrorActionPreference: $ErrorActionPreference"

        if (-not [string]::IsNullOrWhiteSpace($logFileFolderPath)) {
            if (-not (Test-Path -LiteralPath $logFileFolderPath -PathType Container)) {
                Write-Verbose "$(Get-TimeStamp):$FunctionName : Creating directory $logFileFolderPath"
                New-Item -ItemType Directory -Force -Path $logFileFolderPath | Out-Null
            }
            else {
                $dateToDelete = (Get-Date).AddDays(-$logFileRetentionDays)
                Get-ChildItem -LiteralPath $logFileFolderPath -Filter "$logFilePrefix*" -ErrorAction SilentlyContinue |
                    Where-Object { $_.LastWriteTime -lt $dateToDelete } |
                    Remove-Item -Force -ErrorAction SilentlyContinue
            }

            $logFileName = "$logFilePrefix$(Get-Date -Format $logFileDateFormat).LOG"
            $logFilePath = Join-Path -Path $logFileFolderPath -ChildPath $logFileName

            try {
                Start-Transcript -Path $logFilePath -Append -ErrorAction Stop | Out-Null
                $startedOwnTranscript = $true
            }
            catch {
                Write-Warning "$(Get-TimeStamp):$FunctionName : Unable to start Transcript: $($_.Exception.Message)"
                $startedOwnTranscript = $false
            }
        }
    }

    process {
        try {
            Write-Verbose "$(Get-TimeStamp):$FunctionName : Process"
            Write-Progress -Activity 'Checking Modules...' -CurrentOperation 'Retrieving modules list...' -PercentComplete 0

            $Modules = @(Get-InstalledModule -ErrorAction SilentlyContinue)
            if ($Modules.Count -eq 0) {
                Write-Host 'No installed modules found via PowerShellGet.'
                return
            }

            $modcheck = [System.Collections.Generic.List[pscustomobject]]::new()
            $i = 0

            foreach ($mod in $Modules) {
                $i++
                $pct = [math]::Min(100, [int](($i * 100) / $Modules.Count))
                Write-Progress -Activity 'Checking Modules...' -CurrentOperation $mod.Name -PercentComplete $pct

                $PSGalleryMod = Find-Module -Name $mod.Name -Repository PSGallery -ErrorAction SilentlyContinue |
                    Sort-Object -Property Version -Descending |
                    Select-Object -First 1

                if ($null -ne $PSGalleryMod -and ([version]$PSGalleryMod.Version -gt [version]$mod.Version)) {
                    $modcheck.Add([pscustomobject]@{
                        Name             = $mod.Name
                        InstalledVersion = $mod.Version
                        InstalledPubDate = if ($mod.PublishedDate) { $mod.PublishedDate.ToString('MM/dd/yy') } else { '' }
                        AvailableVersion = $PSGalleryMod.Version
                        NewPubDate       = if ($PSGalleryMod.PublishedDate) { $PSGalleryMod.PublishedDate.ToString('MM/dd/yy') } else { '' }
                    })
                }
            }

            Write-Progress -Activity 'Checking Modules...' -Completed

            if ($modcheck.Count -eq 0) {
                Write-Host 'No outdated modules found.'
            }
            else {
                $modcheck | Format-Table -AutoSize
                $doUpdate = Read-Host -Prompt "Do you want to update all $($modcheck.Count) outdated module(s) now? (Y/N)"

                if ($doUpdate.Trim().ToUpperInvariant().StartsWith('Y')) {
                    $u = 0
                    foreach ($entry in $modcheck) {
                        $u++
                        $uPct = [math]::Min(100, [int](($u * 100) / $modcheck.Count))
                        Write-Progress -Activity 'Updating Modules...' -CurrentOperation $entry.Name -PercentComplete $uPct
                        Update-Module -Name $entry.Name -ErrorAction Continue
                    }
                    Write-Progress -Activity 'Updating Modules...' -Completed
                }
            }
        }
        catch {
            Write-Verbose "$(Get-TimeStamp):$FunctionName : Process.catch"
            Write-Warning "$(Get-TimeStamp):$FunctionName : Error on line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)"
        }
    }

    end {
        Write-Verbose "$(Get-TimeStamp):$FunctionName : End."
        $ErrorActionPreference = $prevErrorAction
        if ($startedOwnTranscript) {
            try {
                Stop-Transcript -ErrorAction SilentlyContinue | Out-Null
            }
            catch {}
        }
    }
}
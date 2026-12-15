<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Shows StartScreen
#>
function Write-StartScreen {
<#
	.SYNOPSIS
		Shows a SpashScreen
	.DESCRIPTION
		Shows a SpashScreen on start of PowerShell
	.EXAMPLE
		PS> ./Write-StartScreen.ps1
	.NOTES
		Author: Kai Krutscho
	.LINK
		[1]: 	https://www.github.com/Kaimodo/PowerShell-Profile
	#>
	[CmdletBinding()]
	Param()

	begin {
		$FunctionName = $MyInvocation.MyCommand.Name
		Write-Verbose "$($FunctionName): Begin."
		$TempErrAct = $ErrorActionPreference
		$ErrorActionPreference = "Stop"
	}

	process {
		try {
			Write-Verbose "$($FunctionName): Process"

			$ipaddress = [System.Net.DNS]::GetHostByName($null)
			$ModernConsole_IPv4Address = $null
			foreach ($ip in $ipaddress.AddressList) {
				if ($ip.IPAddressToString -like "*178*") {
					$ModernConsole_IPv4Address = $ip.IPAddressToString
					break
				}
			}

			if ($PSVersionTable.PSVersion.Major -gt 4) {
				$ModernConsole_PSVersion = "$($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor).$($PSVersionTable.PSVersion.Build).$($PSVersionTable.PSVersion.Revision)"
			}
			else {
				$ModernConsole_PSVersion = "$($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)"
			}

			$hostName = try {
				[System.Net.Dns]::GetHostEntry([string]$env:computername).HostName
			}
			catch {
				$env:COMPUTERNAME
			}

			$userLabel = "$env:USERDOMAIN\$env:USERNAME"
			$dateLabel = Get-Date -Format F
			$githubUrl = "[https://GitHub.com/Kaimodo]"

			Write-Host ""
			Write-Host "                                        ____                        ____  _          _ _     "
			Write-Host "     SS                                     |  _ \ _____      _____ _ __/ ___|| |__   ___| | |    "
			Write-Host "     SSSSS                                  | |_) / _ \ \ /\ / / _ \ '__\___ \| '_ \ / _ \ | |    "
			Write-Host "     SSSSSSSS                               |  __/ (_) \ V  V /  __/ |   ___) | | | |  __/ | |    "
			Write-Host "     SSSSSSSSSSS                            |_|   \___/ \_/\_/ \___|_|  |____/|_| |_|\___|_|_|    "
			Write-Host "        SSSSSSSSSSS                                                                             "
			Write-Host "           SSSSSSSSSSS              +=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=+"
			Write-Host "              SSSSSSSSSSS           |"
			Write-Host "               SSSSSSSSSS           |   Domain\Username  :  " -NoNewline
			Write-Host $userLabel -ForegroundColor Blue
			Write-Host "              SSSSSSSSSSS           |   Hostname         :  " -NoNewline
			Write-Host $hostName -ForegroundColor Blue
			Write-Host "           SSSSSSSSSSS              |   IPv4-Address     :  " -NoNewline
			Write-Host $ModernConsole_IPv4Address -ForegroundColor Blue
			Write-Host "        SSSSSSSSSSS                 |   PSVersion        :  " -NoNewline
			Write-Host $ModernConsole_PSVersion -ForegroundColor Blue
			Write-Host "     SSSSSSSSSSS                    |   Date & Time      :  " -NoNewline
			Write-Host $dateLabel -ForegroundColor Blue
			Write-Host "     SSSSSSSS                       |                   "
			Write-Host "     SSSSS      SSSSSSSSSSSSSSS     +=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=+"
			Write-Host "     SS      SSSSSSSSSSSSSSS                                          " -NoNewline
			Write-Host $githubUrl -ForegroundColor Blue
			Write-Host ""
		}
		catch [Exception] {
			Write-Verbose "$($FunctionName): Process.catch"
			Write-Host "Error on line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)" -ForegroundColor Red
		}
	}

	end {
		Write-Verbose "$($FunctionName): End."
		$ErrorActionPreference = $TempErrAct
	}
}
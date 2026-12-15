<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Configure PSReadLine key handlers and F7 history search
#>

function Initialize-PSReadLineConfig {
    <#
    .SYNOPSIS
        Setup PSReadLine
    .DESCRIPTION
        Configures UpArrow/DownArrow history search and F7 Out-GridView history selector.
    .EXAMPLE
        PS> Initialize-PSReadLineConfig
    .NOTES
        Author: Kai Krutscho
    .LINK
        [1]: https://www.github.com/Kaimodo/PowerShell-Profile
    #>
    [CmdletBinding()]
    param()

    begin {
        $FunctionName = $MyInvocation.MyCommand.Name
        Write-Verbose "$FunctionName : Begin."
        $prevErrorAction = $ErrorActionPreference
        $ErrorActionPreference = 'Stop'
    }

    process {
        try {
            Write-Verbose "$FunctionName : Process"

            if (-not (Get-Module -Name PSReadLine)) {
                Write-Verbose "$FunctionName : PSReadLine module not loaded; skipping."
                return
            }

            Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
            Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

            Set-PSReadLineKeyHandler -Key F7 `
                -BriefDescription History `
                -LongDescription 'Show command history' `
                -ScriptBlock {
                    if (-not (Get-Command -Name Out-GridView -ErrorAction SilentlyContinue)) {
                        Write-Warning "Out-GridView is not available in this session."
                        return
                    }

                    $historyPath = (Get-PSReadLineOption).HistorySavePath
                    if (-not $historyPath -or -not (Test-Path -LiteralPath $historyPath)) {
                        return
                    }

                    $pattern = $null
                    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$pattern, [ref]$null)
                    if ($pattern) {
                        $pattern = [regex]::Escape($pattern)
                    }

                    $history = [System.Collections.ArrayList]@()
                    $last = ''
                    $lines = ''

                    foreach ($line in [System.IO.File]::ReadLines($historyPath)) {
                        if ($line.EndsWith('`')) {
                            $line = $line.Substring(0, $line.Length - 1)
                            $lines = if ($lines) { "$lines`n$line" } else { $line }
                            continue
                        }

                        if ($lines) {
                            $line = "$lines`n$line"
                            $lines = ''
                        }

                        if (($line -cne $last) -and (-not $pattern -or ($line -match $pattern))) {
                            $last = $line
                            [void]$history.Add($line)
                        }
                    }

                    $history.Reverse()

                    $command = $history | Out-GridView -Title History -PassThru
                    if ($null -ne $command) {
                        [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
                        [Microsoft.PowerShell.PSConsoleReadLine]::Insert(($command -join "`n"))
                    }
                }
        }
        catch {
            Write-Verbose "$FunctionName : Process.catch"
            Write-Warning "Error on line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)"
        }
    }

    end {
        Write-Verbose "$FunctionName : End."
        $ErrorActionPreference = $prevErrorAction
    }
}

Initialize-PSReadLineConfig
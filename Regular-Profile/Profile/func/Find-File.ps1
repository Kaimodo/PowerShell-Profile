<#PSScriptInfo
.VERSION 0.1
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Searches recursively for files matching a name pattern in the current directory
#>

function find-file {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Name
    )

    Get-ChildItem -Path . -Recurse -Filter "*${Name}*" -ErrorAction SilentlyContinue | ForEach-Object {
        Join-Path -Path $_.DirectoryName -ChildPath $_.Name
    }
}
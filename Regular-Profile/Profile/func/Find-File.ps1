<#PSScriptInfo
.VERSION 0.1
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Searches recursively for files matching a name pattern in the current directory
#>

<#
.SYNOPSIS
    Searches recursively for files matching a name pattern in the current directory.
.DESCRIPTION
    Finds all files in the current directory tree whose name contains the specified string.
.PARAMETER Name
    The file name or partial name to search for.
.EXAMPLE
    Find-File "profile"
#>
function Find-File {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Name
    )

    Get-ChildItem -Path . -Recurse -Filter "*${Name}*" -ErrorAction SilentlyContinue | ForEach-Object {
        Join-Path -Path $_.DirectoryName -ChildPath $_.Name
    }
}
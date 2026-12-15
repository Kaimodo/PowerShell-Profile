function Scan-Folder {
    <#
    .SYNOPSIS
        Lists files and folders using either the native tree command or Get-ChildItem.
    .EXAMPLE
        Scan-Folder
    .EXAMPLE
        Scan-Folder -Path .\Regular-Profile -Mode Tree -Ascii
    .EXAMPLE
        Scan-Folder -Mode List -ExcludeDirs @('.git', '.qodo', 'Log')
    .EXAMPLE
        Scan-Folder -Mode Objects | Where-Object { -not $_.PSIsContainer }
    #>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Path = '.',

        [ValidateSet('Tree', 'List', 'Objects')]
        [string]$Mode = 'Tree',

        [switch]$Ascii,

        [string[]]$ExcludeDirs = @('.git', '.qodo', 'Log', 'node_modules')
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        Write-Warning "Pfad nicht gefunden: $Path"
        return
    }

    $resolvedPath = (Resolve-Path -LiteralPath $Path).Path

    switch ($Mode) {
        'Tree' {
            $treeExe = Join-Path -Path $env:WINDIR -ChildPath 'System32\tree.com'
            if (-not (Test-Path -LiteralPath $treeExe)) {
                $treeExe = 'tree.com'
            }

            if ($ExcludeDirs.Count -eq 0) {
                if ($Ascii) {
                    & $treeExe $resolvedPath /F /A
                }
                else {
                    & $treeExe $resolvedPath /F
                }
                return
            }

            # Bei Ausschlüssen temporär ohne ausgeschlossene Ordner spiegeln, damit tree sauber rendert
            $tempRoot = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ("ScanFolder_" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

            try {
                $excludePattern = ($ExcludeDirs | ForEach-Object { [Regex]::Escape($_) }) -join '|'
                $regex = [Regex]::new("(^|[\\/])$excludePattern([\\/]|$)", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)

                Get-ChildItem -LiteralPath $resolvedPath -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object {
                    $relPath = $_.FullName.Substring($resolvedPath.Length).TrimStart('\', '/')
                    if ([string]::IsNullOrWhiteSpace($relPath) -or $regex.IsMatch($relPath)) {
                        return
                    }

                    $targetPath = Join-Path -Path $tempRoot -ChildPath $relPath
                    if ($_.PSIsContainer) {
                        New-Item -ItemType Directory -Path $targetPath -Force | Out-Null
                    }
                    else {
                        $parentDir = Split-Path -Path $targetPath -Parent
                        if (-not (Test-Path -LiteralPath $parentDir)) {
                            New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
                        }
                        Copy-Item -LiteralPath $_.FullName -Destination $targetPath -Force -ErrorAction SilentlyContinue
                    }
                }

                if ($Ascii) {
                    & $treeExe $tempRoot /F /A
                }
                else {
                    & $treeExe $tempRoot /F
                }
            }
            finally {
                Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        'List' {
            $excludePattern = if ($ExcludeDirs.Count -gt 0) {
                ($ExcludeDirs | ForEach-Object { [Regex]::Escape($_) }) -join '|'
            }
            else {
                $null
            }
            $regex = if ($excludePattern) {
                [Regex]::new("(^|[\\/])$excludePattern([\\/]|$)", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
            }
            else {
                $null
            }

            Get-ChildItem -LiteralPath $resolvedPath -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object {
                $relPath = $_.FullName.Substring($resolvedPath.Length).TrimStart('\', '/')
                if ($regex -and $regex.IsMatch($relPath)) {
                    return
                }
                $relPath
            }
        }

        'Objects' {
            $excludePattern = if ($ExcludeDirs.Count -gt 0) {
                ($ExcludeDirs | ForEach-Object { [Regex]::Escape($_) }) -join '|'
            }
            else {
                $null
            }
            $regex = if ($excludePattern) {
                [Regex]::new("(^|[\\/])$excludePattern([\\/]|$)", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
            }
            else {
                $null
            }

            Get-ChildItem -LiteralPath $resolvedPath -Recurse -Force -ErrorAction SilentlyContinue | Where-Object {
                $relPath = $_.FullName.Substring($resolvedPath.Length).TrimStart('\', '/')
                -not ($regex -and $regex.IsMatch($relPath))
            }
        }
    }
}
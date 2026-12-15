<!-- markdownlint-disable MD033 -->
# Show-HelpScreen

Renders the compact profile help screen using Help-Themes.json.

## Syntax

```PowerShell
Show-HelpScreen
    [-ConfigPath <String> = (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Help-Themes.json')]
    [-ThemeName <String>]
    [<CommonParameters>]
```

## Description

Loads theme settings and text sections from Help-Themes.json and prints a framed help screen to the console.

## Examples
### <a id="example-1">Example 1:</a>

Show-HelpScreen

### <a id="example-2">Example 2:</a>

Show-HelpScreen -ThemeName "Default"


## Parameters

### <a id="-configpath">`-ConfigPath` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String">&lt;String&gt;</a></a>

Path to the Help-Themes.json configuration file.

```powershell
Name:                       -ConfigPath
Aliases:                    # None
Type:                       [String]
Value (default):            (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Help-Themes.json')
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

### <a id="-themename">`-ThemeName` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String">&lt;String&gt;</a></a>

Optional theme name to override ActiveTheme from the configuration.

```powershell
Name:                       -ThemeName
Aliases:                    # None
Type:                       [String]
Value (default):            # Undefined
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

[comment]: <> (Created with Get-MarkdownHelp: Install-Script -Name Get-MarkdownHelp)


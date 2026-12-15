<!-- markdownlint-disable MD033 -->
# Scan-Folder

Lists files and folders using either the native tree command or Get-ChildItem.

## Syntax

```PowerShell
Scan-Folder
    [-Path <String> = '.']
    [-Mode <String> = 'Tree']
    [-Ascii]
    [-ExcludeDirs <String[]> = @('.git', '.qodo', 'Log', 'node_modules')]
    [<CommonParameters>]
```

## Examples
### <a id="example-1">Example 1:</a>

Scan-Folder

### <a id="example-2">Example 2:</a>

Scan-Folder -Path .\Regular-Profile -Mode Tree -Ascii

### <a id="example-3">Example 3:</a>

Scan-Folder -Mode List -ExcludeDirs @('.git', '.qodo', 'Log')

### <a id="example-4">Example 4:</a>

Scan-Folder -Mode Objects | Where-Object { -not $_.PSIsContainer }


## Parameters

### <a id="-path">`-Path` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String">&lt;String&gt;</a></a>

```powershell
Name:                       -Path
Aliases:                    # None
Type:                       [String]
Value (default):            '.'
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

### <a id="-mode">`-Mode` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String">&lt;String&gt;</a></a>

```powershell
Name:                       -Mode
Aliases:                    # None
Type:                       [String]
Value (default):            'Tree'
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

### <a id="-ascii">`-Ascii`</a>

```powershell
Name:                       -Ascii
Aliases:                    # None
Type:                       [SwitchParameter]
Value (default):            # Undefined
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

### <a id="-excludedirs">`-ExcludeDirs` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String[]">&lt;String[]&gt;</a></a>

```powershell
Name:                       -ExcludeDirs
Aliases:                    # None
Type:                       [String[]]
Value (default):            @('.git', '.qodo', 'Log', 'node_modules')
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

[comment]: <> (Created with Get-MarkdownHelp: Install-Script -Name Get-MarkdownHelp)


<!-- markdownlint-disable MD033 -->
# Find-File

Searches recursively for files matching a name pattern in the current directory.

## Syntax

```PowerShell
Find-File
    -Name <String>
    [<CommonParameters>]
```

## Description

Finds all files in the current directory tree whose name contains the specified string.

## Examples
### <a id="example-1">Example 1:</a>

Find-File "profile"


## Parameters

### <a id="-name">`-Name` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String">&lt;String&gt;</a></a>

The file name or partial name to search for.

```powershell
Name:                       -Name
Aliases:                    # None
Type:                       [String]
Value (default):            # Undefined
Parameter sets:             # All
Mandatory:                  True
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

[comment]: <> (Created with Get-MarkdownHelp: Install-Script -Name Get-MarkdownHelp)


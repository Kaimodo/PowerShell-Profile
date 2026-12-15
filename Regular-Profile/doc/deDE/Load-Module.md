<!-- markdownlint-disable MD033 -->
# Load-Module

Install and Import Module.

## Syntax

```PowerShell
Load-Module
    -Name <String>
    -ArgumentList <Object[]>
    [-PassThru]
    [<CommonParameters>]
```

## Description

Imports a module if available locally, or installs it from PSGallery and imports it.

## Parameters

### <a id="-name">`-Name` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String">&lt;String&gt;</a></a>

The Name of the Module.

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

### <a id="-argumentlist">`-ArgumentList` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.Object[]">&lt;Object[]&gt;</a></a>

Arguments needed for importing the module.

```powershell
Name:                       -ArgumentList
Aliases:                    # None
Type:                       [Object[]]
Value (default):            # Undefined
Parameter sets:             # All
Mandatory:                  True
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

### <a id="-passthru">`-PassThru`</a>

Returns the imported module object.

```powershell
Name:                       -PassThru
Aliases:                    # None
Type:                       [SwitchParameter]
Value (default):            # Undefined
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

[comment]: <> (Created with Get-MarkdownHelp: Install-Script -Name Get-MarkdownHelp)


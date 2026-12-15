<!-- markdownlint-disable MD033 -->
# Read-YesNoWithTimeout

Prompts for a yes/no response with a configurable timeout.

## Syntax

```PowerShell
Read-YesNoWithTimeout
    -Prompt <String>
    [-TimeoutSeconds <Int32> = 3]
    [<CommonParameters>]
```

## Description

Waits for a key press (J/Y for yes, N or Enter for no) up to TimeoutSeconds and falls back to false on timeout or non-console hosts.

## Examples
### <a id="example-1">Example 1:</a>

Read-YesNoWithTimeout -Prompt "Continue?" -TimeoutSeconds 5


## Parameters

### <a id="-prompt">`-Prompt` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.String">&lt;String&gt;</a></a>

The prompt message shown to the user.

```powershell
Name:                       -Prompt
Aliases:                    # None
Type:                       [String]
Value (default):            # Undefined
Parameter sets:             # All
Mandatory:                  True
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

### <a id="-timeoutseconds">`-TimeoutSeconds` <a href="https://docs.microsoft.com/en-us/dotnet/api/System.Int32">&lt;Int32&gt;</a></a>

Number of seconds to wait before returning the default response ($false).

```powershell
Name:                       -TimeoutSeconds
Aliases:                    # None
Type:                       [Int32]
Value (default):            3
Parameter sets:             # All
Mandatory:                  False
Position:                   # Named
Accept pipeline input:      False
Accept wildcard characters: False
```

[comment]: <> (Created with Get-MarkdownHelp: Install-Script -Name Get-MarkdownHelp)


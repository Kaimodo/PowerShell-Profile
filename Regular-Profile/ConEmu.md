# ConEmu Task Commands

Overview of ConEmu task commands for launching Windows PowerShell, PowerShell 7+, and custom profile configurations.

> **ConEmu Flags:**
>
> - `-new_console` – Opens the command in a new ConEmu tab/console.
> - `-new_console:a` – Opens the command in a new elevated (Administrator) console.
> - `-cur_console:d:<Path>` – Sets the initial working directory for the console.

---

## Standard (CMD)

Starts the default ConEmu Command Prompt with elevated privileges.

```powershell
cmd.exe /k "%ConEmuBaseDir%\CmdInit.cmd" -new_console:a
```

## Profile (Admin)

Starts Windows PowerShell elevated without loading the default profile, explicitly executing the modular profile script.

```powershell
powershell.exe -NoExit -NoProfile -File "C:\Users\USERNAME\Documents\WindowsPowerShell\MINIProfile\Microsoft.PowerShell_profile.ps1" -new_console:a
```

## Profile (Standard User)

Starts Windows PowerShell as a standard user with the modular profile script.

```powershell
powershell.exe -NoExit -NoProfile -File "C:\Users\USERNAME\Documents\WindowsPowerShell\MINIProfile\Microsoft.PowerShell_profile.ps1" -new_console
```

## NoProfile (Admin)

Starts a clean elevated Windows PowerShell session without loading any profile scripts.

```powershell
powershell.exe -NoProfile -new_console:a
```

## PowerShell 7 (Admin)

Starts PowerShell 7 (`pwsh.exe`) elevated in the specified working directory using the modular profile script.

```powershell
-cur_console:d:C:\Users\USERNAME D:\_dev\_workdir\PS7\pwsh.exe -NoExit -NoProfile -File "C:\Users\USERNAME\Documents\WindowsPowerShell\MINIProfile\Microsoft.PowerShell_profile.ps1" -new_console:a
```

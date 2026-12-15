# 🎨 PowerShell-Profile V2.0

<a name="top"></a>

![](./media/powershell.png)

Modular PowerShell profile architecture for Windows PowerShell and PowerShell 7+, split into a full-featured regular profile and a lightweight mini profile.

## Structure

- `Regular-Profile/` – Full modular profile setup (`Microsoft.PowerShell_profile.ps1`) with extended functions, screens, and module sets.
- `Mini-Profile/` – Streamlined modular profile setup (`Microsoft.PowerShell_profile.ps1`) designed for fast startup and standard profile deployment.
- `Profile/` – Shared configuration and runtime assets:
  - `func/` – Modular function scripts (such as `Start-Transscript.ps1`, `Mini-Functions.ps1`, `Find-File.ps1`, `HelpScreen.ps1`, `Write-StartScreen.ps1`, `Update-Modules.ps1`).
  - `environment.json` (and `.sample` templates) – Environment variables and runtime flags (such as `SampleMode`).
  - `module.json` (and `.sample` templates) – Module definitions (`Normal`, `Extended`, etc.).
  - `Help-Themes.json` – Help screen themes, colors, and ASCII block data.

## Installation

Copy either `Mini-Profile` or `Regular-Profile` (together with `Profile/`) into `Documents\WindowsPowerShell` (or the directory of your `$PROFILE` path), copy or rename any `.sample` JSON/XML files to their active filenames, and set `SampleMode` in `Profile/environment.json` to `false`.

## Fonts

The `/Fonts` directory contains three font packages for terminal and code display:

- **Delugia Complete** (`delugia-complete`)
- **Hack Nerd Font** (`HackNerdFont`)
- **Cascadia Code** (`CascadiaCode`)
- 
---

> [!NOTE]
> Current status:
>
> - [x] Unified modular architecture for Regular-Profile and Mini-Profile
> - [x] Function auto-loading from `Profile/func/`
> - [x] Externalized JSON configuration (`environment.json`, `module.json`, `Help-Themes.json`)
> - [x] Automatic transcript logging in console hosts via `Start-Transscript`
> - [x] Lock-file guard (`Profile.lock`) and documentation generation (`Create-Docs.ps1`)

Now, enjoy your enhanced and stylish PowerShell experience! 🚀

## Documentation

- [English](./Regular-Profile/Profile/doc/enUS.md)
- [German](./Regular-Profile/Profile/doc/deDE.md)

[Back to top](#top)

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/D1D1TA89P)
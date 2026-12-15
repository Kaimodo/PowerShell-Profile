# Changelog for PowerShell-Profile

---

## v2.0 [2026-12-15]

### Features

- Refactored architecture into `Regular-Profile` and `Mini-profile` sharing a unified modular structure
- Externalized UI components into `HelpScreen.ps1`, `Write-StartScreen.ps1`, and `Help-Themes.json`
- Added self-contained `Start-Transscript.ps1` with embedded helpers (`Get-TranscriptName`, `Test-ConsoleHost`, `Replace-InvalidFileCharacters`)
- Added `Find-file.ps1` to `Profile/func/`
- Added PID-validated `Profile.lock` concurrency guard and `Test-IsAdmin` checks
- Automated Markdown documentation generation via `Create-Docs.ps1`

### Changed

- Removed legacy monolithic profile layout and `setup.ps1` in favor of direct folder deployment into `Documents\WindowsPowerShell`
- Updated `README.md` and `Con-Emu.md` to reflect the new profile structure and task commands

---

## v1.0 [2024-03-25]

### Features

- Added some Mini-Functions

### Fix

- changed cls to clsa
- fixed Get-MarkdownHelp
- fixed Aliasses

---

## v0.9 [2024-03-24]

### Features

- Finalized Profile.ps1
- Finalized Overall Structure
- Finalized setup.ps1
- Finalized Documentation
- Added Auto Documentation [Get-MarkdownHelp](https://github.com/iRon7/Get-MarkdownHelp)

---

## v0.8 [2024-03-21]

### Features

- (Hopefully)Finalized Profile.ps1
- (Hopefully)Finalized Overall Structure
- (Hopefully)Finalized setup.ps1

---

## v0.7 [2024-03-07]

### Features

- Finalized both json Files
- Finalized Overall Structure
- Profile is Running

---

## v0.6 [2024-03-07]

### Features

- Changed Timed Modules to just extended calls.

---

## v0.5 [2024-03-05]

### Features

- Worked on Logging
- Added more Mini Functions
- Added Environment File

### Dev

- Templates optimized

---

## v0.4 [2024-03-04]

### Features

- Added init-Script (wip)
- Changed json for modules

### Dev

- Worked on internal Structures

---

## v0.3 [2024-02-27]

### Features

- Added Modules-Updater

### Dev

- Worked on Basic Folder/File Structure
- Added Template Files
- Added VS-Code Task-Template

---

## v0.2 [2024-02-27]

### Features

- Added Setup-File

### Dev

- Added Template.
- Modified JSON File for Modules
- Updated ReadMe
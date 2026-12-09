# Extended Bags (DaylightUI Plugin) - Project Rules & Conventions

## 1. Repository & Testing Deployment
- **Source of Truth**: Edit addon files only inside `ExtendedBags\` in this repository (`c:\Users\dalab\Documents\antigravity\DaylightUI Extended Bags\ExtendedBags`). Never edit files directly in the WoW AddOns folder.
- **Testing Folder**: `E:\Games\World of Warcraft\_forever_\Interface\AddOns\ExtendedBags`
- **Deploy After Edits**: After making changes, run `powershell -NoProfile -ExecutionPolicy Bypass -File .\sync.ps1` from the repository root to mirror only the addon files into the WoW testing folder (and clean up any legacy `DaylightUI_ExtendedBags` folder).
- **Git**: Do not commit or push to remote unless explicitly asked by the user.

## 2. Versioning & `.toc` (`ExtendedBags/ExtendedBags.toc`)
- **Version Format**: `MAJOR.MODERATE.MINOR` (currently `1.3.0`).
  - Bump `MINOR` (`1.0.x`) for small fixes, UI adjustments, or minor cleanups.
  - Bump `MODERATE` (`1.x.0`) for new features or notable enhancements.
  - Bump `MAJOR` (`x.0.0`) only for major releases or breaking overhauls.
- **Changelog**: Every version bump must also add a corresponding entry to `CHANGELOG.md` (suitable for CurseForge release notes).
- **Supported Clients (`## Interface:`)**: Keep `11509, 16001, 20506, 50504, 120107` (Classic Era 1.15.9, Forever 1.60.1, TBC 2.5.6, Pandaria 5.5.4, Retail 12.1.7).
- **DaylightUI Plugin Naming & Folder Rules (DaylightUI 1.27+)**:
  - Addon folder must **never** start with `DaylightUI_` (reserved for DaylightUI's own modules); keep `ExtendedBags\`.
  - Keep `## Title: Extended Bags (DaylightUI Plugin)`, `## Category: DaylightUI Plugins`, `## Group: ExtendedBags`, and `## Dependencies: DaylightUI, DaylightUI_Bags` in `ExtendedBags.toc` (do not use locale-specific `## Category-<locale>` overrides so `GetAddOnMetadata("ExtendedBags", "Category")` always returns `"DaylightUI Plugins"`).

## 3. Cross-Client & DaylightUI API Compatibility
- Use safe API fallbacks (`C_Item and C_Item.GetItemClassInfo` or `GetItemClassInfo`) rather than assuming one global exists.
- Never copy DaylightUI code, art, or text into this addon; use `DaylightUI.API` (`API.For`, `API.Menu`, `API.RefreshBags`, `my.Wrap`, `my.Hook`, etc.).
- Never hook Blizzard game frame methods with `hooksecurefunc`.

## 4. Localization (`ExtendedBags/Locales/`)
- All 11 official WoW client locales are supported (`enUS`, `deDE`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`), all LTR.
- Every `L.<KEY>` referenced in Lua code must be defined in all 11 locale files.
- UI buttons and labels must dynamically size, truncate cleanly, or wrap text so longer translations do not clip or overlap adjacent controls.

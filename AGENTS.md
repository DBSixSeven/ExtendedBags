# Extended Bags (DaylightUI Plugin) - Project Rules & Workflow

## 1. Repository & Testing Deployment
- **Source of Truth**: Edit addon files only inside `ExtendedBags\` in this repository (`C:\Users\dalab\OneDrive\Dokument\antigravity\DaylightUI Extended Bags\ExtendedBags`). Never edit files directly in the WoW AddOns folder.
- **Testing Folders**:
  - `E:\Games\World of Warcraft\_forever_\Interface\AddOns\ExtendedBags`
  - `E:\Games\World of Warcraft\_retail_\Interface\AddOns\ExtendedBags`
- **Deploy After Edits**: Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\sync.ps1` (also compatible with `tools/deploy_local.ps1` conventions) to mirror only addon runtime files into the WoW AddOns folder(s) and remove any legacy `DaylightUI_ExtendedBags` folder. Exclude `.luarc.json`, `types/`, `tools/`, `.github/`, and dev files in both `.pkgmeta` and local deploy scripts.
- **Wait for In-Game Confirmation**: After deploying locally, wait for the user's `/reload` in-game test confirmation before bumping or releasing.
- **Git**: Do not commit or push to remote unless explicitly asked by the user.

## 2. Code, UI & Localization Standards
- **Lua 5.1 & Taint Safety**: Target Lua 5.1, zero global leaks, and taint-safe Blizzard UI patterns. Never write custom fields onto Blizzard frames (use weak-keyed lookup tables where needed), and guard potentially secret/protected API or event values with `issecretvalue` before comparing or concatenating.
- **UI & DaylightUI Skinning**: Use DaylightUI's API (`DaylightUI.API` — `API.For`, `API.Menu`, `API.RefreshBags`, `my.Wrap`, `my.Hook`, `my.AddBagGroup`, etc.) or native Blizzard UI templates and fonts so skins reskin cleanly. Never copy DaylightUI code, art, or text, and never hook Blizzard frame methods with `hooksecurefunc`. If using `MinimalSliderWithSteppersTemplate` with Left/Right min/max labels, inset sliders inside their holder so text never overflows.
- **Localization (`ExtendedBags/Locales/`)**:
  - Wrap all user-facing UI strings in `L.<KEY>` / `L[...]` and keep all 11 official WoW client locales (`enUS`, `deDE`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`) in sync (0 missing keys, matching `string.format` specifiers).
  - Dynamically size, truncate, or wrap UI labels so longer translations do not clip or overflow.
  - Follow DaylightUI's language picker (`DaylightUI.LOCALE` / `WithLanguage`).
  - Use pure ASCII UI symbols (`v`, `^`, `X`, `-`, `[x]`) instead of missing-glyph Unicode characters.
- **Cross-Client Compatibility**: Use safe API fallbacks (`C_Item and C_Item.GetItemClassInfo` or `GetItemClassInfo`, `C_EquipmentSet` or legacy fallbacks).
- **Manifest (`.toc`) & DaylightUI Plugin Rules (1.27+)**:
  - Keep `## Interface:` accurate for targeted live clients (`11509, 16001, 20506, 50504, 120107`).
  - Addon folder must **never** start with `DaylightUI_` (keep `ExtendedBags\`).
  - Keep `## Title: Extended Bags (DaylightUI Plugin)`, `## Category: DaylightUI Plugins`, `## Group: ExtendedBags`, and `## Dependencies: DaylightUI, DaylightUI_Bags` (do not add locale-specific `## Category-<locale>` overrides).
  - Keep `## X-Curse-Project-ID: 1800914`, `## X-Wago-ID: EGPa93N1`, and `## X-Website: https://github.com/DBSixSeven/ExtendedBags`.
- **Tooling**: Maintain `.luarc.json` (`"runtime.version": "Lua 5.1"`) and `types/daylightui.lua`.

## 3. Pre-Deploy Audit & Verification (Before Every Test Build & Release)
- Run `lua-language-server.exe --check` with `sumneko.lua` + `ketho.wow-api` (`Annotations\Core` and `Annotations\FrameXML`) and fix or properly type/declare any warnings until it reports **0 problems**.
- Run static checks verifying:
  - All files listed in `ExtendedBags.toc` exist and pass Lua 5.1 syntax/block balance.
  - Version strings match across `ExtendedBags.toc` and any Lua version constants / verification scripts.
  - All 11 locale files have identical keys and matching format specifiers (0 missing keys).
  - No deprecated XML templates, `hooksecurefunc` calls, or unsafe global leaks were introduced.
- Deploy locally (`sync.ps1`) and wait for user in-game `/reload` confirmation before releasing.

## 4. Versioning, Changelog & Automated Publishing
- **Version Format**: `MAJOR.MODERATE.MINOR` (currently `1.4.1`).
  - Bump `MINOR` (`x.y.z`) for small fixes, UI adjustments, or minor cleanups.
  - Bump `MODERATE` (`x.y.0`) for new features or notable enhancements.
  - Bump `MAJOR` (`x.0.0`) only for major releases or breaking overhauls.
- **Release Steps** (only after user approval):
  1. Bump the version in `ExtendedBags/ExtendedBags.toc` (and any version constants / verification scripts) and add a concise, **user-oriented** entry to `CHANGELOG.md` (player-facing features and fixes, not internal refactors).
  2. Re-run the Ketho WoW API + LuaLS check and static checks.
  3. Deploy locally (`sync.ps1`).
  4. Commit, push `main`, create annotated tag `vX.Y.Z`, push the tag, and watch the GitHub Actions `BigWigsMods/packager@v2` workflow (`gh run watch`) to confirm GitHub Releases, CurseForge, and Wago.io all succeed.
- **Communication**: Keep user/issue replies and store descriptions plain-language, accurate to what is actually released, and clear.

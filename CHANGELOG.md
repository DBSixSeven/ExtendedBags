# Changelog

## [1.4.1] - 2026-12-27
### Fixed
- **Custom Groups in Expansion Mode**: When **Categorize by expansion** and **Use categories in expansion** are both enabled, your custom groups (such as *Alchemy*) are now split by expansion using their display name (e.g., *Midnight - Alchemy*, *The War Within - Alchemy*) instead of bypassing expansion grouping or showing internal keys like `custom1`.
- When **Categorize by expansion** is enabled without **Use categories in expansion**, custom groups stay intact in their own group.

## [1.4.0] - 2026-12-27
### Added
- **Categorize by Expansion** (Retail): Added a **Categorize by expansion** toggle under **Plugins > Extended Bags** to automatically group bag items by expansion (*Midnight*, *The War Within*, *Dragonflight*, etc., newest first). Pinned items, custom groups, Recent, Hearthstone, Equipment sets, Quest items, and Junk keep their own groups.
- **Use Categories in Expansion** (Retail): Added a second toggle to split each expansion into separate item-category groups (for example, *The War Within - Trade Goods*, *Dragonflight - Consumables*). Groups are created dynamically as items are seen to keep **Bags > Categories** clean.
- Both toggles are hidden automatically on single-expansion clients such as WoW: Forever.

## [1.3.1] - 2026-12-27
### Fixed
- **Retail Blizzard Categories Cleanup**:
  - Filtered out `"Reserved"`, `"Unused"`, `"Deprecated"`, `"Placeholder"`, `"Do Not Use"`, and `"NYI"` entries from the Blizzard Categories dropdown (alongside `"Obsolete"`).
  - Added Retail subclass enum mappings (`ItemBattlepetSubclass`, `ItemWoWTokenSubclass`, `ItemHousingSubclass`) and deduplicated subclasses by localized name so entries stay clean and properly grouped.

## [1.3.0] - 2026-12-09
### Changed
- **DaylightUI 1.27+ Plugin Compliance**:
  - Renamed the addon folder and `.toc` from `DaylightUI_ExtendedBags` to `ExtendedBags` (`DaylightUI_` folder prefixes are now reserved for DaylightUI's own modules).
  - Updated `ExtendedBags.toc` with `## Category: DaylightUI Plugins` and `## Group: ExtendedBags` so it files under the **DaylightUI Plugins** heading in the AddOns list across all client languages.
  - Updated internal icon paths (`Interface\AddOns\ExtendedBags\Media\...`); DaylightUI profile settings and category assignments remain under `"ExtendedBags"` with no data loss.
  - Note: If updating manually over v1.2.2 or earlier, delete the old `Interface\AddOns\DaylightUI_ExtendedBags` folder.

## [1.2.2] - 2026-12-09
### Changed
- **Performance & Memory Optimization**:
  - Replaced per-item string concatenation and rule scanning in `Categories.Assign` with a weak-keyed compiled rule index cache (`byClass`, nested `bySubClass`, `bySlot`, `bySetName`) and an early exit when no rules are attached.
  - Avoided retaining unused locale tables in memory once `DaylightUI.WithLanguage` has resolved the active language.
  - Localized Lua standard library and cross-client WoW API lookups at load time and bounded the parsed search cache.
- **Cross-Client & Code-Quality Hardening**:
  - Guarded `EQUIPMENT_SETS_CHANGED` registration with `pcall` and equipment-set API availability checks for Classic Era compatibility.
  - Guarded `GameTooltip:Hide()` with `GameTooltip:IsOwned(btn)` and stored button/hook references in weak-keyed tables rather than writing fields onto DaylightUI's own frames/tables.
  - Added workspace LuaLS configuration (`.luarc.json` and `types/daylightui.lua`) with full EmmyLua/LuaLS type annotations.

## [1.2.1] - 2026-12-07
### Changed
- **DaylightUI Language Picker Integration**: `LocaleCore` now follows `DaylightUI.LOCALE` (and `DaylightUI.WithLanguage` / `DaylightUI.LANGUAGE_FILE` aliases) so changing your language inside DaylightUI's Home options applies to Extended Bags across all 7 languages DaylightUI supports (`enUS`, `deDE`, `esES`, `frFR`, `ruRU`, `koKR`, `zhCN`) as well as all 11 official WoW client locales.
- Aligned Korean (`koKR`) terminology (`범주`, `장비 구성`) with DaylightUI's own Korean translations.
- Updated `.toc` `Notes` descriptions across all 11 locales to include armor slots and equipment sets.

## [1.2.0] - 2026-12-05
### Added
- **Armor Slot categorization**: Attach specific armor/gear slots (Head, Neck, Shoulders, Back, Chest/Robe, Wrist, Hands, Waist, Legs, Feet, Finger, Trinket, Shield, Off-Hand, Shirt, Tabard) to any custom group.
- **Equipment Set categorization**: Attach **Any Equipment Set** or individual saved Equipment Sets (`C_EquipmentSet` / legacy `GetEquipmentSetInfo` fallback) to any custom group, with automatic bag refresh on `EQUIPMENT_SETS_CHANGED`.
- Organized the dropdown menu into clear sections (*Equipment Sets*, *Armor Slots*, and *Blizzard Categories*).

### Fixed
- Replaced the em-dash (`—`) in subclass display names with an ASCII hyphen (`-`) to avoid missing-glyph boxes.

## [1.1.1] - 2026-11-20
### Fixed
- Replaced Unicode symbols (`▼`, `↳`, `•`) that rendered as missing-glyph boxes in WoW's font with clean ASCII equivalents (`v`, `-`, `[x]`).
- Filtered out any item class or subclass whose localized name contains `"obsolete"` (such as `Generic(OBSOLETE)` and `Jewelry(OBSOLETE)`).
- Kept the Blizzard category dropdown open and scrolled to the last toggled item when selecting categories so multiple categories can be attached in one pass without reopening the menu.

## [1.1.0] - 2026-11-20
### Added
- Dynamically query both `Enum.ItemClass` and `GetItemSubClassInfo` (plus `Enum.Item*Subclass` tables when available) at runtime so the dropdown includes both top-level Blizzard item classes and their localized subcategories (e.g., *Consumable → Potion*, *Trade Goods → Herb*) for the active game client.
- Widened the inline **Blizzard type** dropdown button (`150px`) and expanded the menu height to `20` visible rows for easier browsing.

## [1.0.0] - 2026-11-20
### Added
- Initial release of **Extended Bags (DaylightUI Plugin)**.
- Added a **Blizzard Category** dropdown button directly to each custom bag group row in **DaylightUI Options > Bags > Categories**.
- Supports attaching one or multiple Blizzard item categories (`Enum.ItemClass` / `GetItemClassInfo`) to any custom group for automatic item sorting.
- Added **Extended Bags** plugin settings page under **Plugins** in DaylightUI Options (enable/disable toggle and search-interaction mode: *Match search OR Blizzard category* vs *Only when search is empty*).
- Automatic cleanup of attached Blizzard categories when a custom group is deleted.
- Full localization support for all 11 official World of Warcraft client locales.

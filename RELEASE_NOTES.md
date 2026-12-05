# Extended Bags (DaylightUI Plugin) — v1.2.0

A plugin for **DaylightUI** (`DaylightUI_Bags`) that lets you attach **Blizzard Item Classes & Subclasses**, **Armor Slots**, and **Saved Equipment Sets** directly to your custom bag categories for automatic sorting.

## Highlights
- **Inline Multi-Select Rule Dropdown**: Each custom group in **DaylightUI Options > Bags > Categories** gets a **Blizzard type** dropdown right next to its search field. Click as many rules as you want in one pass without reopening the menu.
- **Saved Equipment Sets**: Assign **Any Equipment Set** or specific saved Equipment Sets (e.g., *Raid*, *PvP*, *Tank*) to your own custom bag groups, with automatic re-sorting whenever your sets change (`EQUIPMENT_SETS_CHANGED`).
- **Armor Slots**: Sort gear into custom groups by slot (*Head*, *Neck*, *Shoulders*, *Back*, *Chest/Robe*, *Wrist*, *Hands*, *Waist*, *Legs*, *Feet*, *Finger*, *Trinket*, *Shield*, *Off-Hand*, *Shirt*, *Tabard*).
- **Dynamic Blizzard Classes & Subclasses**: Dynamically queries `Enum.ItemClass`, `GetItemClassInfo`, and `GetItemSubClassInfo` for the active client and locale (filtering out obsolete/hidden entries) so you can match whole item classes or specific subclasses (e.g., *Consumable - Potion*, *Trade Goods - Herb*).
- **Search Integration & Profile Sync**: Saved inside your DaylightUI profile with configurable match mode under **Plugins > Extended Bags** (*Match search OR Blizzard rule* vs *Only when search is empty*), automatic cleanup when a custom group is deleted, and manual item pins always respected.
- **Cross-Client & Localized**: Supports WoW Classic Era (`1.15.9`), Forever (`1.60.1`), TBC (`2.5.6`), Mists of Pandaria Classic (`5.5.4`), and Retail (`12.1.7`) across all 11 official WoW locales.

## Installation
1. Make sure **DaylightUI** and **DaylightUI_Bags** are installed and enabled.
2. Extract `DaylightUI_ExtendedBags` into your `World of Warcraft\<version>\Interface\AddOns\` folder.
3. Open `/dui` -> **Bags** -> **Categories** and click **Blizzard type** on any custom group row.

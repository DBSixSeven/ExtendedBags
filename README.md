# Extended Bags (DaylightUI Plugin)

A plugin for **DaylightUI** (`DaylightUI_Bags`) that extends your custom bag categories with a multi-select dropdown for **Blizzard Item Categories & Subclasses**, **Armor Slots**, and **Saved Equipment Sets**, enabling automatic item sorting directly into your own bag groups.

## Features
- **Inline Dropdown in Bags > Categories**: Every custom group row in **DaylightUI Options > Bags > Categories** gets a **Blizzard type** dropdown button right next to its search box.
- **Blizzard Item Classes & Subclasses**: Dynamically queries `Enum.ItemClass`, `GetItemClassInfo`, and `GetItemSubClassInfo` (filtering out obsolete/hidden classes) so you can attach whole categories (e.g. *Armor*, *Consumable*) or specific subcategories (e.g. *Consumable - Potion*, *Trade Goods - Herb*).
- **Armor Slot Categorization**: Attach specific gear slots (*Head*, *Neck*, *Shoulders*, *Back*, *Chest/Robe*, *Wrist*, *Hands*, *Waist*, *Legs*, *Feet*, *Finger*, *Trinket*, *Shield*, *Off-Hand*, *Shirt*, *Tabard*).
- **Equipment Set Categorization**: Attach **Any Equipment Set** or individual saved Equipment Sets (`C_EquipmentSet` with legacy fallback), with automatic bag refresh when sets change (`EQUIPMENT_SETS_CHANGED`).
- **Multi-Select Dropdown**: Click multiple rules in one pass without the menu closing; clear all rules for a group in one click.
- **Profile-Synced & Configurable**: Settings live in your DaylightUI profile under **Plugins > Extended Bags**, including an enable/disable toggle and search interaction mode (*Match search OR Blizzard rule* vs *Only when search is empty*).
- **DaylightUI Style & Full Localization**: Custom DaylightUI-styled icons (`Media\icon.png`, `Media\logo.png`) and full localization across all 11 official WoW client locales (`enUS`, `deDE`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`).

## Installation
1. Ensure **DaylightUI** and **DaylightUI_Bags** are installed and enabled.
2. Copy the `ExtendedBags` folder into `Interface\AddOns\` (if upgrading from v1.2.2 or earlier, remove the old `DaylightUI_ExtendedBags` folder).
3. In-game, open `/dui` -> **Bags** -> **Categories**, create a custom group, and click the **Blizzard type** button on its row to attach Blizzard item categories, armor slots, or equipment sets.

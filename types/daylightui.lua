---@meta

---@class DaylightUIRGB
---@field [1] number
---@field [2] number
---@field [3] number

---@class DaylightUIColors
---@field LABEL? DaylightUIRGB
---@field TEXT? DaylightUIRGB
---@field VALUE? DaylightUIRGB

---@class DaylightUIPluginSpec
---@field addon? string
---@field needs? number|string|integer[]
---@field icon? string
---@field color? string|DaylightUIRGB
---@field short? string
---@field blurb? string
---@field title? string
---@field author? string
---@field version? string|number
---@field website? string
---@field desc? string

---@class DaylightUIModuleOptionItem
---@field type string
---@field key? string
---@field label? string
---@field desc? string
---@field values? table<string, string>
---@field order? string[]
---@field disabled? fun(get: fun(key: string): any): boolean
---@field build? fun(row: any)
---@field update? fun(row: any)
---@field height? fun(row: any): number

---@class DaylightUIModuleOptionGroup
---@field label string
---@field desc? string
---@field hidden? fun(): boolean
---@field items DaylightUIModuleOptionItem[]

---@class DaylightUIModuleOptionPage
---@field id string
---@field label string
---@field desc? string
---@field groups DaylightUIModuleOptionGroup[]

---@class DaylightUIModuleOptions
---@field pages DaylightUIModuleOptionPage[]

---@class DaylightUIModuleSpec
---@field plugin? string
---@field label? string
---@field defaults? table<string, any>
---@field options? DaylightUIModuleOptions
---@field OnEnable? fun(mod?: DaylightUIModule)

---@class DaylightUIModule
---@field db? table<string, any>
---@field ns? table<string, any>
---@field options? DaylightUIModuleOptions

---@class DaylightUIPluginHandle
---@field On fun(event: string, fn: fun(...: any)): table
---@field Wrap fun(tbl: table, name: string, fn: fun(original: function, ...: any): ...: any): table
---@field Hook fun(tbl: table, name: string, after: fun(...: any)): table
---@field AddBagGroup fun(key: string, spec: { label: string, match: fun(item: DaylightUIBagItemFacts): boolean })
---@field RemoveBagGroup fun(key: string)

---@class DaylightUIAPI
---@field For fun(pluginName: string): DaylightUIPluginHandle?
---@field GetSetting fun(scope: string, path: string): any
---@field Accent fun(): number, number, number
---@field Colors fun(): DaylightUIColors?
---@field Text fun(parent: Frame, size: string, justify?: string): FontString
---@field Skin fun(frame: Frame, opts?: table)
---@field Menu fun(owner: Frame, keys: any[], values: table<any, string>, current: any, onPick: fun(picked: any), width?: number, opts?: table)
---@field RefreshBags fun()

---@class DaylightUIOptionsPanel
---@field IsShown? fun(): boolean
---@field Refresh? fun()

---@class DaylightUI
---@field LOCALE? string
---@field LANGUAGE_FILE? table<string, string>
---@field API? DaylightUIAPI
---@field OptionsPanel? DaylightUIOptionsPanel
---@field RegisterPlugin fun(self: DaylightUI, name: string, spec?: DaylightUIPluginSpec): table
---@field RegisterModule fun(self: DaylightUI, name: string, spec: DaylightUIModuleSpec)
---@field GetModule fun(self: DaylightUI, name: string): DaylightUIModule?
---@field WithLanguage? fun(fn: fun())
DaylightUI = {}

---@class DaylightUIBagsSearch
---@field Parse fun(text: string): (fun(f: DaylightUIBagItemFacts): boolean)?

---@class DaylightUIBagsCustomGroup
---@field key string
---@field name string
---@field search? string

---@class DaylightUIBagsGroupInfo
---@field key string
---@field name string
---@field custom? boolean
---@field search? string
---@field plugin? string

---@class DaylightUIBagItemFacts
---@field itemID? number
---@field link? string
---@field classID? number
---@field subClassID? number
---@field equipLoc? string
---@field inSet? boolean
---@field setNames? string
---@field quality? number
---@field name? string

---@class DaylightUIBagsCategories
---@field Custom fun(): DaylightUIBagsCustomGroup[]
---@field PinOf fun(itemID?: number): string?
---@field Get fun(key: string): DaylightUIBagsGroupInfo?
---@field Assign fun(f: DaylightUIBagItemFacts, section?: string, noRecent?: boolean): string
---@field DeleteCustom fun(key: string)

---@class ExtendedBagsLocale
---@field PLUGIN_NAME string
---@field PLUGIN_DESC string
---@field GROUP_GENERAL string
---@field OPT_ENABLE string
---@field OPT_ENABLE_DESC string
---@field OPT_MATCH_MODE string
---@field OPT_MATCH_MODE_DESC string
---@field OPT_MODE_OR string
---@field OPT_MODE_EMPTY_ONLY string
---@field OPT_HOWTO_GROUP string
---@field OPT_HOWTO_TEXT string
---@field BTN_NONE string
---@field BTN_COUNT string
---@field TIP_TITLE string
---@field TIP_DESC string
---@field TIP_ATTACHED string
---@field TIP_NONE string
---@field MENU_CLEAR string
---@field HDR_EQSETS string
---@field EQSET_ANY string
---@field HDR_ARMOR_SLOTS string
---@field HDR_ITEM_CLASSES string
---@field PREFIX_SLOT string
---@field PREFIX_SET string
---@field GROUP_EXPANSIONS string
---@field OPT_EXPAC string
---@field OPT_EXPAC_DESC string
---@field OPT_EXPAC_CATS string
---@field OPT_EXPAC_CATS_DESC string

---@class ExtendedBagsNS
---@field L ExtendedBagsLocale
---@field locale string
---@field locales? table<string, table<string, string>>
---@field RegisterLocale fun(loc: string, tbl: table<string, string>)
---@field OnLocaleUpdated? fun()

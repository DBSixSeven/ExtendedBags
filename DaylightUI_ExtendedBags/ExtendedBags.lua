local _, ns = ...
local L = ns.L

if type(DaylightUI) ~= "table" or type(DaylightUI.RegisterPlugin) ~= "function" then return end

DaylightUI:RegisterPlugin("ExtendedBags", {
    addon = "DaylightUI_ExtendedBags",
    needs = { 1, 7 },
    icon = "Interface\\AddOns\\DaylightUI_ExtendedBags\\Media\\icon.png",
    color = "66cc99",
    short = L.PLUGIN_NAME,
})

local API = DaylightUI.API
if type(API) ~= "table" or type(API.For) ~= "function" then return end

local my = API.For("ExtendedBags")
if not my then return end

local SKIP_CLASSES = {
    [10] = true, -- CurrencyTokenObsolete
    [14] = true, -- PermanentObsolete
}

local SUBCLASS_ENUMS = {
    [0] = "ItemConsumableSubclass",
    [1] = "ItemContainerSubclass",
    [2] = "ItemWeaponSubclass",
    [3] = "ItemGemSubclass",
    [4] = "ItemArmorSubclass",
    [5] = "ItemReagentSubclass",
    [6] = "ItemProjectileSubclass",
    [7] = "ItemTradeGoodsSubclass",
    [8] = "ItemItemEnhancementSubclass",
    [9] = "ItemRecipeSubclass",
    [11] = "ItemQuiverSubclass",
    [15] = "ItemMiscellaneousSubclass",
    [16] = "ItemGlyphSubclass",
    [19] = "ItemProfessionSubclass",
}

local function getItemClassInfo(classID)
    if C_Item and type(C_Item.GetItemClassInfo) == "function" then
        local ok, name = pcall(C_Item.GetItemClassInfo, classID)
        if ok and type(name) == "string" and name ~= "" then return name end
    end
    if type(_G.GetItemClassInfo) == "function" then
        local ok, name = pcall(_G.GetItemClassInfo, classID)
        if ok and type(name) == "string" and name ~= "" then return name end
    end
    return nil
end

local function getItemSubClassInfo(classID, subClassID)
    if C_Item and type(C_Item.GetItemSubClassInfo) == "function" then
        local ok, name, hidden = pcall(C_Item.GetItemSubClassInfo, classID, subClassID)
        if ok and type(name) == "string" and name ~= "" and hidden ~= true then return name end
    end
    if type(_G.GetItemSubClassInfo) == "function" then
        local ok, name, hidden = pcall(_G.GetItemSubClassInfo, classID, subClassID)
        if ok and type(name) == "string" and name ~= "" and hidden ~= true then return name end
    end
    return nil
end

local function isObsolete(name, enumName)
    if type(enumName) == "string" and string.find(string.lower(enumName), "obsolete", 1, true) then
        return true
    end
    if type(name) == "string" and string.find(string.lower(name), "obsolete", 1, true) then
        return true
    end
    return false
end

local cachedEntries
local cachedByKey
local function getBlizzardCategories()
    if cachedEntries then return cachedEntries, cachedByKey end
    local seenClass, classes = {}, {}
    local function addClass(id, enumName)
        if type(id) ~= "number" or id < 0 or SKIP_CLASSES[id] or seenClass[id] then return end
        local name = getItemClassInfo(id)
        if name and not isObsolete(name, enumName) then
            seenClass[id] = true
            classes[#classes + 1] = { id = id, name = name }
        end
    end

    if type(Enum) == "table" and type(Enum.ItemClass) == "table" then
        for enumName, id in pairs(Enum.ItemClass) do
            addClass(id, enumName)
        end
    else
        for id = 0, 25 do addClass(id) end
    end

    table.sort(classes, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)

    local entries, byKey = {}, {}
    for _, c in ipairs(classes) do
        local classEntry = { key = c.id, classID = c.id, name = c.name, label = c.name }
        entries[#entries + 1] = classEntry
        byKey[c.id] = classEntry

        local seenSub, subs = {}, {}
        local function addSub(subID, enumName)
            if type(subID) ~= "number" or subID < 0 or seenSub[subID] then return end
            local subName = getItemSubClassInfo(c.id, subID)
            if subName and subName ~= c.name and not isObsolete(subName, enumName) then
                seenSub[subID] = true
                subs[#subs + 1] = { subID = subID, name = subName }
            end
        end

        local enumKey = SUBCLASS_ENUMS[c.id]
        local subEnum = enumKey and type(Enum) == "table" and Enum[enumKey]
        if type(subEnum) == "table" then
            for enumName, subID in pairs(subEnum) do
                addSub(subID, enumName)
            end
        else
            for subID = 0, 25 do
                addSub(subID)
            end
        end

        table.sort(subs, function(a, b)
            if a.name ~= b.name then return a.name < b.name end
            return a.subID < b.subID
        end)

        for _, s in ipairs(subs) do
            local key = c.id .. ":" .. s.subID
            local fullName = c.name .. " - " .. s.name
            local subEntry = {
                key = key,
                classID = c.id,
                subClassID = s.subID,
                name = fullName,
                subName = s.name,
                label = "  - " .. s.name,
            }
            entries[#entries + 1] = subEntry
            byKey[key] = subEntry
        end
    end

    cachedEntries = entries
    cachedByKey = byKey
    return cachedEntries, cachedByKey
end

local ARMOR_SLOT_TOKENS = {
    "INVTYPE_HEAD",
    "INVTYPE_NECK",
    "INVTYPE_SHOULDER",
    "INVTYPE_CLOAK",
    "INVTYPE_CHEST",
    "INVTYPE_WRIST",
    "INVTYPE_HAND",
    "INVTYPE_WAIST",
    "INVTYPE_LEGS",
    "INVTYPE_FEET",
    "INVTYPE_FINGER",
    "INVTYPE_TRINKET",
    "INVTYPE_SHIELD",
    "INVTYPE_HOLDABLE",
    "INVTYPE_BODY",
    "INVTYPE_TABARD",
}

local cachedSlots
local function getArmorSlots()
    if cachedSlots then return cachedSlots end
    local list = {}
    for _, token in ipairs(ARMOR_SLOT_TOKENS) do
        local locName = _G[token]
        if type(locName) == "string" and locName ~= "" then
            list[#list + 1] = {
                key = "slot:" .. token,
                token = token,
                name = locName,
                displayName = L.PREFIX_SLOT .. ": " .. locName,
                label = "  - " .. locName,
            }
        end
    end
    cachedSlots = list
    return cachedSlots
end

local function getEquipmentSets()
    local seen, sets = {}, {}
    local function addSet(name)
        if type(name) == "string" and name ~= "" and not seen[name] then
            seen[name] = true
            sets[#sets + 1] = name
        end
    end

    if C_EquipmentSet and type(C_EquipmentSet.GetEquipmentSetIDs) == "function" and type(C_EquipmentSet.GetEquipmentSetInfo) == "function" then
        local ok, ids = pcall(C_EquipmentSet.GetEquipmentSetIDs)
        if ok and type(ids) == "table" then
            for _, setID in ipairs(ids) do
                local okInfo, name = pcall(C_EquipmentSet.GetEquipmentSetInfo, setID)
                if okInfo then addSet(name) end
            end
        end
    elseif type(_G.GetNumEquipmentSets) == "function" and type(_G.GetEquipmentSetInfo) == "function" then
        local okN, num = pcall(_G.GetNumEquipmentSets)
        if okN and type(num) == "number" then
            for i = 1, num do
                local okInfo, name = pcall(_G.GetEquipmentSetInfo, i)
                if okInfo then addSet(name) end
            end
        end
    end

    table.sort(sets)
    return sets
end

local function matchesAttached(attached, f)
    if type(attached) ~= "table" then return false end
    if f.classID ~= nil then
        if attached[f.classID] == true then return true end
        if f.subClassID ~= nil and attached[f.classID .. ":" .. f.subClassID] == true then return true end
    end
    if type(f.equipLoc) == "string" and f.equipLoc ~= "" then
        local slotLoc = (f.equipLoc == "INVTYPE_ROBE") and "INVTYPE_CHEST" or f.equipLoc
        if attached["slot:" .. slotLoc] == true then return true end
    end
    if f.inSet == true then
        if attached["eqset:*"] == true then return true end
        if type(f.setNames) == "string" then
            for part in string.gmatch(f.setNames, "[^,]+") do
                local setName = string.match(part, "^%s*(.-)%s*$")
                if setName and setName ~= "" and attached["eqset:" .. setName] == true then
                    return true
                end
            end
        end
    end
    return false
end

local function getModuleDB()
    local mod = DaylightUI.GetModule and DaylightUI:GetModule("ExtendedBags")
    return mod and mod.db or nil
end

local function getAssignments()
    local db = getModuleDB()
    if db then
        if type(db.assignments) ~= "table" then db.assignments = {} end
        return db.assignments
    end
    local tbl = API.GetSetting("ExtendedBags", "assignments")
    return type(tbl) == "table" and tbl or {}
end

local function getAttachedList(key)
    local attached = getAssignments()[key]
    if type(attached) ~= "table" then return {} end
    local names = {}

    if attached["eqset:*"] == true then
        names[#names + 1] = L.EQSET_ANY
    end
    local seenSets = {}
    for _, setName in ipairs(getEquipmentSets()) do
        local sKey = "eqset:" .. setName
        if attached[sKey] == true then
            seenSets[sKey] = true
            names[#names + 1] = L.PREFIX_SET .. ": " .. setName
        end
    end
    local missingSets = {}
    for k, v in pairs(attached) do
        if v == true and type(k) == "string" and string.sub(k, 1, 6) == "eqset:" and k ~= "eqset:*" and not seenSets[k] then
            missingSets[#missingSets + 1] = string.sub(k, 7)
        end
    end
    table.sort(missingSets)
    for _, setName in ipairs(missingSets) do
        names[#names + 1] = L.PREFIX_SET .. ": " .. setName
    end

    for _, slot in ipairs(getArmorSlots()) do
        if attached[slot.key] == true then
            names[#names + 1] = slot.displayName
        end
    end

    local entries = getBlizzardCategories()
    for _, entry in ipairs(entries) do
        if attached[entry.key] == true then
            names[#names + 1] = entry.name
        end
    end
    return names
end

local function accentHex()
    if type(API.Accent) == "function" then
        local r, g, b = API.Accent()
        if type(r) == "number" and type(g) == "number" and type(b) == "number" then
            return string.format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
        end
    end
    return "|cff66cc99"
end

local parsedCache = {}
local function parsedSearch(Search, text)
    if type(Search) ~= "table" or type(Search.Parse) ~= "function" then return nil end
    if type(text) ~= "string" or text == "" then return nil end
    local m = parsedCache[text]
    if m == nil then
        m = Search.Parse(text) or false
        parsedCache[text] = m
    end
    return m or nil
end

local function updateLineButton(line)
    local btn = line and line.ebCatBtn
    if not btn then return end
    local names = getAttachedList(line.key)
    if #names == 0 then
        btn.label:SetText(L.BTN_NONE)
        local c = API.Colors and API.Colors()
        if c and c.LABEL then
            btn.label:SetTextColor(c.LABEL[1], c.LABEL[2], c.LABEL[3])
        else
            btn.label:SetTextColor(0.68, 0.68, 0.68)
        end
    elseif #names == 1 then
        btn.label:SetText(names[1])
        local r, g, b = API.Accent()
        btn.label:SetTextColor(r or 0.4, g or 0.8, b or 0.6)
    else
        btn.label:SetText(string.format(L.BTN_COUNT, #names))
        local r, g, b = API.Accent()
        btn.label:SetTextColor(r or 0.4, g or 0.8, b or 0.6)
    end
end

local function showButtonTooltip(btn, line)
    if not GameTooltip then return end
    GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L.TIP_TITLE, 1, 1, 1)
    GameTooltip:AddLine(L.TIP_DESC, 0.8, 0.8, 0.8, true)
    local names = getAttachedList(line.key)
    GameTooltip:AddLine(" ")
    if #names > 0 then
        GameTooltip:AddLine(L.TIP_ATTACHED .. " " .. table.concat(names, ", "), 0.4, 0.85, 0.6, true)
    else
        GameTooltip:AddLine(L.TIP_NONE, 0.6, 0.6, 0.6)
    end
    GameTooltip:Show()
end

local function openCategoryMenu(btn, line, focusKey)
    local key = line.key
    if not key then return end
    local assignments = getAssignments()
    local attached = type(assignments[key]) == "table" and assignments[key] or {}
    local keys, values = {}, {}
    local hex = accentHex()
    local hasAny = false

    local function addRuleRow(ruleKey, label)
        keys[#keys + 1] = ruleKey
        if attached[ruleKey] == true then
            hasAny = true
            values[ruleKey] = hex .. "[x]|r " .. label
        else
            values[ruleKey] = "    " .. label
        end
    end

    local function addHeader(hdrKey, title)
        keys[#keys + 1] = hdrKey
        values[hdrKey] = "|cffffd100" .. title .. "|r"
    end

    addHeader("__hdr_eqsets", L.HDR_EQSETS)
    addRuleRow("eqset:*", "  - " .. L.EQSET_ANY)
    local seenSets = {}
    for _, setName in ipairs(getEquipmentSets()) do
        local sKey = "eqset:" .. setName
        seenSets[sKey] = true
        addRuleRow(sKey, "  - " .. setName)
    end
    local missingSets = {}
    for k, v in pairs(attached) do
        if v == true and type(k) == "string" and string.sub(k, 1, 6) == "eqset:" and k ~= "eqset:*" and not seenSets[k] then
            missingSets[#missingSets + 1] = string.sub(k, 7)
        end
    end
    table.sort(missingSets)
    for _, setName in ipairs(missingSets) do
        addRuleRow("eqset:" .. setName, "  - " .. setName)
    end

    addHeader("__hdr_slots", L.HDR_ARMOR_SLOTS)
    for _, slot in ipairs(getArmorSlots()) do
        addRuleRow(slot.key, slot.label)
    end

    addHeader("__hdr_classes", L.HDR_ITEM_CLASSES)
    for _, entry in ipairs(getBlizzardCategories()) do
        addRuleRow(entry.key, entry.label)
    end

    if hasAny then
        keys[#keys + 1] = "clear"
        values["clear"] = "|cffff6666" .. L.MENU_CLEAR .. "|r"
    end

    API.Menu(btn, keys, values, focusKey, function(picked)
        if type(picked) == "string" and string.sub(picked, 1, 6) == "__hdr_" then
            if btn:IsVisible() then
                C_Timer.After(0, function()
                    if btn:IsVisible() and line.key == key then
                        openCategoryMenu(btn, line, picked)
                    end
                end)
            end
            return
        end
        local map = getAssignments()
        if picked == "clear" then
            map[key] = nil
        elseif picked ~= nil then
            if type(map[key]) ~= "table" then map[key] = {} end
            if map[key][picked] then
                map[key][picked] = nil
                if not next(map[key]) then map[key] = nil end
            else
                map[key][picked] = true
            end
        end
        updateLineButton(line)
        if type(API.RefreshBags) == "function" then
            API.RefreshBags()
        end
        if picked ~= nil and picked ~= "clear" and btn:IsVisible() then
            C_Timer.After(0, function()
                if btn:IsVisible() and line.key == key then
                    openCategoryMenu(btn, line, picked)
                end
            end)
        end
    end, nil, { rows = 20 })
end

local function ensureLineButton(line)
    if line.ebCatBtn then return end
    if line.search and type(line.search.SetWidth) == "function" then
        line.search:SetWidth(95)
    end

    local btn = CreateFrame("Button", nil, line)
    btn:SetHeight(22)
    btn:SetWidth(150)
    if line.search then
        btn:SetPoint("LEFT", line.search, "RIGHT", 6, 0)
    else
        btn:SetPoint("LEFT", line, "LEFT", 315, 0)
    end
    if type(API.Skin) == "function" then
        API.Skin(btn)
    end

    local label = API.Text(btn, "small", "LEFT")
    label:SetPoint("LEFT", btn, "LEFT", 6, 0)
    label:SetPoint("RIGHT", btn, "RIGHT", -16, 0)
    label:SetWordWrap(false)
    btn.label = label

    local arrow = API.Text(btn, "tiny", "RIGHT")
    arrow:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
    arrow:SetText("v")
    local c = API.Colors and API.Colors()
    if c and c.LABEL then
        arrow:SetTextColor(c.LABEL[1], c.LABEL[2], c.LABEL[3])
    end
    btn.arrow = arrow

    btn:SetScript("OnClick", function() openCategoryMenu(btn, line) end)
    btn:SetScript("OnEnter", function() showButtonTooltip(btn, line) end)
    btn:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    line.ebCatBtn = btn
end

local function findGroupList(bagsMod)
    local opts = bagsMod and bagsMod.options
    if type(opts) ~= "table" or type(opts.pages) ~= "table" then return nil end
    for _, page in ipairs(opts.pages) do
        if page.id == "bags_categories" and type(page.groups) == "table" then
            for _, grp in ipairs(page.groups) do
                for _, item in ipairs(grp.items or {}) do
                    if item.type == "custom" and type(item.build) == "function" and type(item.update) == "function" and item.label == "Groups" then
                        return item
                    end
                end
            end
        end
    end
    return nil
end

local hookedBags = false
local function hookBagsModule()
    if hookedBags then return end
    local bagsMod = DaylightUI.GetModule and DaylightUI:GetModule("Bags")
    local bagsNS = bagsMod and bagsMod.ns
    local Cat = bagsNS and bagsNS.Categories
    local Search = bagsNS and bagsNS.Search
    if not Cat or not Search then return end
    hookedBags = true

    my.Wrap(Cat, "Assign", function(original, f, section, noRecent)
        if API.GetSetting("ExtendedBags", "enabled") ~= true then
            return original(f, section, noRecent)
        end
        if section == "keyring" then
            return original(f, section, noRecent)
        end
        local pinned = Cat.PinOf(f.itemID)
        if pinned and Cat.Get(pinned) then
            return original(f, section, noRecent)
        end

        local matchMode = API.GetSetting("ExtendedBags", "matchMode") or "or"
        local assignments = getAssignments()
        for _, g in ipairs(Cat.Custom()) do
            local hasSearch = type(g.search) == "string" and g.search ~= ""
            local searchMatch = hasSearch and parsedSearch(Search, g.search)
            if searchMatch and searchMatch(f) then
                return g.key
            end
            if not hasSearch or matchMode == "or" then
                if matchesAttached(assignments[g.key], f) then
                    return g.key
                end
            end
        end

        return original(f, section, noRecent)
    end)

    my.Hook(Cat, "DeleteCustom", function(key)
        local assignments = getAssignments()
        if assignments[key] ~= nil then
            assignments[key] = nil
        end
    end)

    local groupList = findGroupList(bagsMod)
    if groupList and not groupList.ebHooked then
        groupList.ebHooked = true
        local origUpdate = groupList.update
        groupList.update = function(row)
            origUpdate(row)
            if type(row.lines) ~= "table" then return end
            for _, line in ipairs(row.lines) do
                if line:IsShown() then
                    ensureLineButton(line)
                    local g = line.key and Cat.Get(line.key)
                    local isCustom = g and g.custom == true
                    line.ebCatBtn:SetShown(isCustom)
                    if isCustom then
                        updateLineButton(line)
                    end
                end
            end
        end
    end
end

my.On("SettingChanged", function(scope)
    if scope == "ExtendedBags" and type(API.RefreshBags) == "function" then
        API.RefreshBags()
    end
end)

my.On("StyleChanged", function()
    local bagsMod = DaylightUI.GetModule and DaylightUI:GetModule("Bags")
    local groupList = findGroupList(bagsMod)
    if groupList and groupList.ebHooked and type(DaylightUI.OptionsPanel) == "table" and DaylightUI.OptionsPanel.IsShown and DaylightUI.OptionsPanel.IsShown() then
        DaylightUI.OptionsPanel.Refresh()
    end
end)

DaylightUI:RegisterModule("ExtendedBags", {
    plugin = "ExtendedBags",
    label = L.PLUGIN_NAME,
    defaults = {
        enabled = true,
        matchMode = "or",
        assignments = {},
    },
    options = {
        pages = {
            {
                id = "main",
                label = L.PLUGIN_NAME,
                desc = L.PLUGIN_DESC,
                groups = {
                    {
                        label = L.GROUP_GENERAL,
                        items = {
                            {
                                type = "toggle",
                                key = "enabled",
                                label = L.OPT_ENABLE,
                                desc = L.OPT_ENABLE_DESC,
                            },
                            {
                                type = "dropdown",
                                key = "matchMode",
                                label = L.OPT_MATCH_MODE,
                                desc = L.OPT_MATCH_MODE_DESC,
                                values = {
                                    ["or"] = L.OPT_MODE_OR,
                                    ["emptySearchOnly"] = L.OPT_MODE_EMPTY_ONLY,
                                },
                                order = { "or", "emptySearchOnly" },
                                disabled = function(get) return get("enabled") ~= true end,
                            },
                        },
                    },
                    {
                        label = L.OPT_HOWTO_GROUP,
                        items = {
                            {
                                type = "text",
                                label = L.OPT_HOWTO_TEXT,
                            },
                        },
                    },
                },
            },
        },
    },
    OnEnable = function()
        hookBagsModule()
    end,
})

my.On("Login", hookBagsModule)

local setEvents = CreateFrame("Frame")
setEvents:RegisterEvent("EQUIPMENT_SETS_CHANGED")
setEvents:SetScript("OnEvent", function()
    if type(API.RefreshBags) == "function" then
        API.RefreshBags()
    end
end)

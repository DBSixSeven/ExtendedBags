---@type string, ExtendedBagsNS
local _, ns = ...
local L = ns.L

local type = type
local pairs = pairs
local ipairs = ipairs
local next = next
local pcall = pcall
local tonumber = tonumber
local setmetatable = setmetatable
local math_floor = math.floor
local string_find = string.find
local string_format = string.format
local string_gmatch = string.gmatch
local string_lower = string.lower
local string_match = string.match
local string_sub = string.sub
local table_concat = table.concat
local table_sort = table.sort

local _G = _G
local C_Item = C_Item
local C_EquipmentSet = C_EquipmentSet
local C_Timer = C_Timer
local CreateFrame = CreateFrame
local Enum = Enum
local GameTooltip = GameTooltip

---@diagnostic disable-next-line: deprecated
local GetItemInfo = (C_Item and type(C_Item.GetItemInfo) == "function" and C_Item.GetItemInfo) or _G.GetItemInfo
---@diagnostic disable-next-line: deprecated
local GetItemClassInfo = (C_Item and type(C_Item.GetItemClassInfo) == "function" and C_Item.GetItemClassInfo) or _G.GetItemClassInfo
---@diagnostic disable-next-line: deprecated
local GetItemSubClassInfo = (C_Item and type(C_Item.GetItemSubClassInfo) == "function" and C_Item.GetItemSubClassInfo) or _G.GetItemSubClassInfo
local GetEquipmentSetIDs = C_EquipmentSet and type(C_EquipmentSet.GetEquipmentSetIDs) == "function" and C_EquipmentSet.GetEquipmentSetIDs or nil
local GetEquipmentSetInfoByID = C_EquipmentSet and type(C_EquipmentSet.GetEquipmentSetInfo) == "function" and C_EquipmentSet.GetEquipmentSetInfo or nil
---@diagnostic disable-next-line: deprecated
local GetNumEquipmentSets = type(_G.GetNumEquipmentSets) == "function" and _G.GetNumEquipmentSets or nil
---@diagnostic disable-next-line: deprecated
local GetEquipmentSetInfoByIndex = type(_G.GetEquipmentSetInfo) == "function" and _G.GetEquipmentSetInfo or nil

if type(DaylightUI) ~= "table" or type(DaylightUI.RegisterPlugin) ~= "function" then return end

DaylightUI:RegisterPlugin("ExtendedBags", {
    addon = "ExtendedBags",
    needs = { 1, 7 },
    icon = "Interface\\AddOns\\ExtendedBags\\Media\\icon.png",
    color = "66cc99",
    short = L.PLUGIN_NAME,
})

local API = DaylightUI.API
if type(API) ~= "table" or type(API.For) ~= "function" then return end

local my = API.For("ExtendedBags")
if not my then return end

---@class ExtendedBagsCatButton: Button
---@field label FontString
---@field arrow FontString

---@class ExtendedBagsLine: Frame
---@field key? string
---@field search? Frame

---@class ExtendedBagsGroupList
---@field type string
---@field label string
---@field build fun(row: Frame)
---@field update fun(row: Frame)

---@class ExtendedBagsCompiledRules
---@field byClass? table<number, boolean>
---@field bySubClass? table<number, table<number, boolean>>
---@field bySlot? table<string, boolean>
---@field anySet? boolean
---@field bySetName? table<string, boolean>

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
    [17] = "ItemBattlepetSubclass",
    [18] = "ItemWoWTokenSubclass",
    [19] = "ItemProfessionSubclass",
    [20] = "ItemHousingSubclass",
}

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

local PARSED_CACHE_MAX = 128
local EXPAC_CACHE_MAX = 1024
local MAX_EXPANSION = (type(_G.GetExpansionLevel) == "function" and tonumber(_G.GetExpansionLevel())) or 0
local HAS_EXPANSIONS = MAX_EXPANSION > 0

local EXPAC_SKIP_GROUPS = {
    recent = true,
    hearthstone = true,
    sets = true,
    quest = true,
    junk = true,
    key = true,
    keyring = true,
    empty = true,
}

local function returnFalse()
    return false
end

local itemExpacCache = {}
local itemExpacCacheCount = 0

---@param f DaylightUIBagItemFacts
---@return number?
local function getItemExpansion(f)
    if type(GetItemInfo) ~= "function" then return nil end
    local itemID = f.itemID
    local ref = f.link or itemID
    if not ref then return nil end
    if itemID ~= nil then
        local cached = itemExpacCache[itemID]
        if cached ~= nil then
            return cached ~= false and cached or nil
        end
    end
    local ok, _, _, _, _, _, _, _, _, _, _, _, _, _, _, expacID = pcall(GetItemInfo, ref)
    if not ok then return nil end
    if type(expacID) == "number" then
        if itemID ~= nil then
            if itemExpacCacheCount >= EXPAC_CACHE_MAX then
                itemExpacCache = {}
                itemExpacCacheCount = 0
            end
            itemExpacCache[itemID] = expacID
            itemExpacCacheCount = itemExpacCacheCount + 1
        end
        return expacID
    end
    return nil
end

local registeredExpacGroups = {}
local registeredExpacMode = nil

---@param shortKey string
---@param label string
local function ensureExpacGroup(shortKey, label)
    if registeredExpacGroups[shortKey] then return end
    if type(my.AddBagGroup) ~= "function" then return end
    registeredExpacGroups[shortKey] = true
    -- Matching is handled inside Cat.Assign after Recent/Sets/Quest/Junk/Keys.
    my.AddBagGroup(shortKey, { label = label, match = returnFalse })
end

local function clearExpacGroups()
    if type(my.RemoveBagGroup) ~= "function" then
        registeredExpacGroups = {}
        registeredExpacMode = nil
        return
    end
    for shortKey in pairs(registeredExpacGroups) do
        registeredExpacGroups[shortKey] = nil
        my.RemoveBagGroup(shortKey)
    end
    registeredExpacMode = nil
end

local function syncExpansionGroups()
    if not HAS_EXPANSIONS then
        clearExpacGroups()
        return
    end
    local db = nil
    local mod = DaylightUI.GetModule and DaylightUI:GetModule("ExtendedBags")
    if mod then db = mod.db end
    local enabled = db and (db.enabled == true) or (not db and API.GetSetting("ExtendedBags", "enabled") == true)
    local byExpac = db and (db.categorizeByExpansion == true) or (not db and API.GetSetting("ExtendedBags", "categorizeByExpansion") == true)
    local withCats = db and (db.categoriesInExpansion == true) or (not db and API.GetSetting("ExtendedBags", "categoriesInExpansion") == true)

    if not enabled or not byExpac then
        clearExpacGroups()
        return
    end

    local desiredMode = withCats and "cats" or "flat"
    if registeredExpacMode ~= desiredMode then
        clearExpacGroups()
        registeredExpacMode = desiredMode
    end

    if desiredMode == "flat" then
        for id = MAX_EXPANSION, 0, -1 do
            local expacName = _G["EXPANSION_NAME" .. id]
            if type(expacName) == "string" and expacName ~= "" then
                ensureExpacGroup("expac_" .. id, expacName)
            end
        end
    end
end

---@param classID number
---@return string?
local function getItemClassName(classID)
    if type(GetItemClassInfo) ~= "function" then return nil end
    local ok, name = pcall(GetItemClassInfo, classID)
    if ok and type(name) == "string" and name ~= "" then return name end
    return nil
end

---@param classID number
---@param subClassID number
---@return string?
local function getItemSubClassName(classID, subClassID)
    if type(GetItemSubClassInfo) ~= "function" then return nil end
    local ok, name, hidden = pcall(GetItemSubClassInfo, classID, subClassID)
    if ok and type(name) == "string" and name ~= "" and hidden ~= true then return name end
    return nil
end

local IGNORED_PATTERNS = {
    "obsolete",
    "reserved",
    "unused",
    "deprecated",
    "placeholder",
    "do not use",
    "nyi",
}

---@param text? string
---@return boolean
local function hasIgnoredPattern(text)
    if type(text) ~= "string" then return false end
    local lower = string_lower(text)
    for i = 1, #IGNORED_PATTERNS do
        if string_find(lower, IGNORED_PATTERNS[i], 1, true) then
            return true
        end
    end
    return false
end

---@param name? string
---@param enumName? string
---@return boolean
local function isIgnoredCategory(name, enumName)
    return hasIgnoredPattern(enumName) or hasIgnoredPattern(name)
end

local cachedEntries
local function getBlizzardCategories()
    if cachedEntries then return cachedEntries end

    local seenClass, classes = {}, {}
    local function addClass(id, enumName)
        if type(id) ~= "number" or id < 0 or SKIP_CLASSES[id] or seenClass[id] then return end
        local name = getItemClassName(id)
        if name and not isIgnoredCategory(name, enumName) then
            seenClass[id] = true
            classes[#classes + 1] = { id = id, name = name }
        end
    end

    if type(Enum) == "table" and type(Enum.ItemClass) == "table" then
        for enumName, id in pairs(Enum.ItemClass) do
            addClass(id, enumName)
        end
    else
        for id = 0, 25 do
            addClass(id)
        end
    end

    table_sort(classes, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)

    local entries = {}
    for _, c in ipairs(classes) do
        entries[#entries + 1] = { key = c.id, classID = c.id, name = c.name, label = c.name }

        local seenSub, seenSubName, subs = {}, {}, {}
        local function addSub(subID, enumName)
            if type(subID) ~= "number" or subID < 0 or seenSub[subID] then return end
            local subName = getItemSubClassName(c.id, subID)
            if subName and subName ~= c.name and not isIgnoredCategory(subName, enumName) and not seenSubName[subName] then
                seenSub[subID] = true
                seenSubName[subName] = true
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

        table_sort(subs, function(a, b)
            if a.name ~= b.name then return a.name < b.name end
            return a.subID < b.subID
        end)

        for _, s in ipairs(subs) do
            entries[#entries + 1] = {
                key = c.id .. ":" .. s.subID,
                classID = c.id,
                subClassID = s.subID,
                name = c.name .. " - " .. s.name,
                label = "  - " .. s.name,
            }
        end
    end

    cachedEntries = entries
    return cachedEntries
end

local cachedSlots
local function getArmorSlots()
    if cachedSlots then return cachedSlots end
    local list = {}
    local prefix = L.PREFIX_SLOT .. ": "
    for _, token in ipairs(ARMOR_SLOT_TOKENS) do
        local locName = _G[token]
        if type(locName) == "string" and locName ~= "" then
            list[#list + 1] = {
                key = "slot:" .. token,
                name = locName,
                displayName = prefix .. locName,
                label = "  - " .. locName,
            }
        end
    end
    cachedSlots = list
    return cachedSlots
end

ns.OnLocaleUpdated = function()
    cachedSlots = nil
end

---@return string[]
local function getEquipmentSets()
    local seen, sets = {}, {}
    local function addSet(name)
        if type(name) == "string" and name ~= "" and not seen[name] then
            seen[name] = true
            sets[#sets + 1] = name
        end
    end

    if GetEquipmentSetIDs and GetEquipmentSetInfoByID then
        local ok, ids = pcall(GetEquipmentSetIDs)
        if ok and type(ids) == "table" then
            for _, setID in ipairs(ids) do
                local okInfo, name = pcall(GetEquipmentSetInfoByID, setID)
                if okInfo then addSet(name) end
            end
        end
    elseif GetNumEquipmentSets and GetEquipmentSetInfoByIndex then
        local okN, num = pcall(GetNumEquipmentSets)
        if okN and type(num) == "number" then
            for i = 1, num do
                local okInfo, name = pcall(GetEquipmentSetInfoByIndex, i)
                if okInfo then addSet(name) end
            end
        end
    end

    table_sort(sets)
    return sets
end

-- Weak-keyed compiled index per rule table so Cat.Assign never allocates strings on hot paths.
---@type table<table, ExtendedBagsCompiledRules>
local compiledRules = setmetatable({}, { __mode = "k" })

---@param attached table
---@return ExtendedBagsCompiledRules
local function compileAttached(attached)
    local compiled = {}
    for k, enabled in pairs(attached) do
        if enabled == true then
            local kt = type(k)
            if kt == "number" then
                local byClass = compiled.byClass
                if not byClass then
                    byClass = {}
                    compiled.byClass = byClass
                end
                byClass[k] = true
            elseif kt == "string" then
                if k == "eqset:*" then
                    compiled.anySet = true
                elseif string_sub(k, 1, 6) == "eqset:" then
                    local setName = string_sub(k, 7)
                    if setName ~= "" then
                        local bySetName = compiled.bySetName
                        if not bySetName then
                            bySetName = {}
                            compiled.bySetName = bySetName
                        end
                        bySetName[setName] = true
                    end
                elseif string_sub(k, 1, 5) == "slot:" then
                    local slotTok = string_sub(k, 6)
                    if slotTok ~= "" then
                        local bySlot = compiled.bySlot
                        if not bySlot then
                            bySlot = {}
                            compiled.bySlot = bySlot
                        end
                        bySlot[slotTok] = true
                        if slotTok == "INVTYPE_CHEST" then
                            bySlot["INVTYPE_ROBE"] = true
                        end
                    end
                else
                    local cStr, sStr = string_match(k, "^(%d+):(%d+)$")
                    local cID = cStr and tonumber(cStr)
                    local sID = sStr and tonumber(sStr)
                    if cID and sID then
                        local bySubClass = compiled.bySubClass
                        if not bySubClass then
                            bySubClass = {}
                            compiled.bySubClass = bySubClass
                        end
                        local subMap = bySubClass[cID]
                        if not subMap then
                            subMap = {}
                            bySubClass[cID] = subMap
                        end
                        subMap[sID] = true
                    end
                end
            end
        end
    end
    compiledRules[attached] = compiled
    return compiled
end

---@param attached? table
---@param f DaylightUIBagItemFacts
---@return boolean
local function matchesAttached(attached, f)
    if type(attached) ~= "table" then return false end
    local compiled = compiledRules[attached] or compileAttached(attached)

    local classID = f.classID
    if classID ~= nil then
        local byClass = compiled.byClass
        if byClass and byClass[classID] then return true end
        local bySubClass = compiled.bySubClass
        local subClassID = f.subClassID
        if bySubClass and subClassID ~= nil then
            local subMap = bySubClass[classID]
            if subMap and subMap[subClassID] then return true end
        end
    end

    local bySlot = compiled.bySlot
    local equipLoc = f.equipLoc
    if bySlot and type(equipLoc) == "string" and equipLoc ~= "" and bySlot[equipLoc] then
        return true
    end

    if f.inSet == true then
        if compiled.anySet then return true end
        local bySetName = compiled.bySetName
        local setNames = f.setNames
        if bySetName and type(setNames) == "string" then
            for part in string_gmatch(setNames, "[^,]+") do
                local setName = string_match(part, "^%s*(.-)%s*$")
                if setName and setName ~= "" and bySetName[setName] then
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

---@param key? string
---@return string[]
local function getAttachedList(key)
    local attached = key and getAssignments()[key]
    if type(attached) ~= "table" then return {} end
    local names = {}
    local setPrefix = L.PREFIX_SET .. ": "

    if attached["eqset:*"] == true then
        names[#names + 1] = L.EQSET_ANY
    end
    local seenSets = {}
    for _, setName in ipairs(getEquipmentSets()) do
        local sKey = "eqset:" .. setName
        if attached[sKey] == true then
            seenSets[sKey] = true
            names[#names + 1] = setPrefix .. setName
        end
    end
    local missingSets = {}
    for k, v in pairs(attached) do
        if v == true and type(k) == "string" and string_sub(k, 1, 6) == "eqset:" and k ~= "eqset:*" and not seenSets[k] then
            missingSets[#missingSets + 1] = string_sub(k, 7)
        end
    end
    table_sort(missingSets)
    for _, setName in ipairs(missingSets) do
        names[#names + 1] = setPrefix .. setName
    end

    for _, slot in ipairs(getArmorSlots()) do
        if attached[slot.key] == true then
            names[#names + 1] = slot.displayName
        end
    end

    for _, entry in ipairs(getBlizzardCategories()) do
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
            return string_format("|cff%02x%02x%02x", math_floor(r * 255 + 0.5), math_floor(g * 255 + 0.5), math_floor(b * 255 + 0.5))
        end
    end
    return "|cff66cc99"
end

local parsedCache = {}
local parsedCacheCount = 0

---@param Search DaylightUIBagsSearch
---@param text? string
---@return (fun(f: DaylightUIBagItemFacts): boolean)?
local function parsedSearch(Search, text)
    if type(Search) ~= "table" or type(Search.Parse) ~= "function" then return nil end
    if type(text) ~= "string" or text == "" then return nil end
    local m = parsedCache[text]
    if m == nil then
        if parsedCacheCount >= PARSED_CACHE_MAX then
            parsedCache = {}
            parsedCacheCount = 0
        end
        m = Search.Parse(text) or false
        parsedCache[text] = m
        parsedCacheCount = parsedCacheCount + 1
    end
    return m or nil
end

---@type table<ExtendedBagsLine, ExtendedBagsCatButton>
local lineButtons = setmetatable({}, { __mode = "k" })

---@param line ExtendedBagsLine
local function updateLineButton(line)
    local btn = lineButtons[line]
    if not btn then return end
    local c = API.Colors and API.Colors()
    if c and c.LABEL then
        btn.arrow:SetTextColor(c.LABEL[1], c.LABEL[2], c.LABEL[3])
    end

    local names = getAttachedList(line.key)
    if #names == 0 then
        btn.label:SetText(L.BTN_NONE)
        if c and c.LABEL then
            btn.label:SetTextColor(c.LABEL[1], c.LABEL[2], c.LABEL[3])
        else
            btn.label:SetTextColor(0.68, 0.68, 0.68)
        end
    else
        btn.label:SetText(#names == 1 and names[1] or string_format(L.BTN_COUNT, #names))
        local r, g, b = API.Accent()
        btn.label:SetTextColor(r or 0.4, g or 0.8, b or 0.6)
    end
end

---@param btn ExtendedBagsCatButton
---@param line ExtendedBagsLine
local function showButtonTooltip(btn, line)
    if not GameTooltip then return end
    GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L.TIP_TITLE, 1, 1, 1)
    GameTooltip:AddLine(L.TIP_DESC, 0.8, 0.8, 0.8, true)
    local names = getAttachedList(line.key)
    GameTooltip:AddLine(" ")
    if #names > 0 then
        GameTooltip:AddLine(L.TIP_ATTACHED .. " " .. table_concat(names, ", "), 0.4, 0.85, 0.6, true)
    else
        GameTooltip:AddLine(L.TIP_NONE, 0.6, 0.6, 0.6)
    end
    GameTooltip:Show()
end

---@param btn ExtendedBagsCatButton
---@param line ExtendedBagsLine
---@param focusKey? any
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
        if v == true and type(k) == "string" and string_sub(k, 1, 6) == "eqset:" and k ~= "eqset:*" and not seenSets[k] then
            missingSets[#missingSets + 1] = string_sub(k, 7)
        end
    end
    table_sort(missingSets)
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
        if type(picked) == "string" and string_sub(picked, 1, 6) == "__hdr_" then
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
        local currentTbl = map[key]
        if picked == "clear" then
            if currentTbl then compiledRules[currentTbl] = nil end
            map[key] = nil
        elseif picked ~= nil then
            if type(currentTbl) ~= "table" then
                currentTbl = {}
                map[key] = currentTbl
            end
            compiledRules[currentTbl] = nil
            if currentTbl[picked] then
                currentTbl[picked] = nil
                if not next(currentTbl) then map[key] = nil end
            else
                currentTbl[picked] = true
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

---@param line ExtendedBagsLine
---@return ExtendedBagsCatButton
local function ensureLineButton(line)
    local existing = lineButtons[line]
    if existing then return existing end

    if line.search and type(line.search.SetWidth) == "function" then
        line.search:SetWidth(95)
    end

    ---@type ExtendedBagsCatButton
    local btn = CreateFrame("Button", nil, line) --[[@as ExtendedBagsCatButton]]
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
        if GameTooltip and GameTooltip:IsOwned(btn) then GameTooltip:Hide() end
    end)

    lineButtons[line] = btn
    return btn
end

---@param bagsMod? DaylightUIModule
---@return ExtendedBagsGroupList?
local function findGroupList(bagsMod)
    local opts = bagsMod and bagsMod.options
    if type(opts) ~= "table" or type(opts.pages) ~= "table" then return nil end
    for _, page in ipairs(opts.pages) do
        if page.id == "bags_categories" and type(page.groups) == "table" then
            for _, grp in ipairs(page.groups) do
                for _, item in ipairs(grp.items or {}) do
                    if item.type == "custom" and type(item.build) == "function" and type(item.update) == "function" and item.label == "Groups" then
                        return item --[[@as ExtendedBagsGroupList]]
                    end
                end
            end
        end
    end
    return nil
end

---@type table<ExtendedBagsGroupList, boolean>
local hookedGroupLists = setmetatable({}, { __mode = "k" })

local hookedBags = false
local function hookBagsModule()
    if hookedBags then return end
    local bagsMod = DaylightUI.GetModule and DaylightUI:GetModule("Bags")
    local bagsNS = bagsMod and bagsMod.ns
    ---@type DaylightUIBagsCategories?
    local Cat = bagsNS and bagsNS.Categories
    ---@type DaylightUIBagsSearch?
    local Search = bagsNS and bagsNS.Search
    if not Cat or not Search then return end
    hookedBags = true

    my.Wrap(Cat, "Assign", function(original, f, section, noRecent)
        if section == "keyring" or type(f) ~= "table" then
            return original(f, section, noRecent)
        end

        local db = getModuleDB()
        local enabled = db and (db.enabled == true) or (not db and API.GetSetting("ExtendedBags", "enabled") == true)
        if not enabled then
            return original(f, section, noRecent)
        end

        local assignments = db and db.assignments
        if type(assignments) ~= "table" then
            assignments = getAssignments()
        end

        local pinned = Cat.PinOf(f.itemID)
        if pinned and Cat.Get(pinned) then
            return original(f, section, noRecent)
        end

        local matchedKey
        if next(assignments) then
            local matchMode = (db and db.matchMode) or API.GetSetting("ExtendedBags", "matchMode") or "or"
            for _, g in ipairs(Cat.Custom()) do
                local hasSearch = type(g.search) == "string" and g.search ~= ""
                local searchMatch = hasSearch and parsedSearch(Search, g.search)
                if searchMatch and searchMatch(f) then
                    matchedKey = g.key
                    break
                end
                if not hasSearch or matchMode == "or" then
                    if matchesAttached(assignments[g.key], f) then
                        matchedKey = g.key
                        break
                    end
                end
            end
        end

        local result = matchedKey or original(f, section, noRecent)

        if HAS_EXPANSIONS and result and not EXPAC_SKIP_GROUPS[result] and not string_find(result, ":", 1, true) then
            local byExpac = db and (db.categorizeByExpansion == true) or (not db and API.GetSetting("ExtendedBags", "categorizeByExpansion") == true)
            if byExpac then
                local withCats = db and (db.categoriesInExpansion == true) or (not db and API.GetSetting("ExtendedBags", "categoriesInExpansion") == true)
                local catInfo = Cat.Get(result)
                local isCustom = matchedKey ~= nil or (catInfo ~= nil and catInfo.custom == true)
                if withCats or not isCustom then
                    local expacID = getItemExpansion(f)
                    local expacName = expacID ~= nil and _G["EXPANSION_NAME" .. expacID] or nil
                    if type(expacName) == "string" and expacName ~= "" then
                        if withCats then
                            local shortKey = "expac_" .. expacID .. "_" .. result
                            local catName = (catInfo and catInfo.name) or (Cat.BY_KEY and Cat.BY_KEY[result] and Cat.BY_KEY[result].name) or result
                            ensureExpacGroup(shortKey, expacName .. " - " .. catName)
                            return "ExtendedBags:" .. shortKey
                        else
                            local shortKey = "expac_" .. expacID
                            ensureExpacGroup(shortKey, expacName)
                            return "ExtendedBags:" .. shortKey
                        end
                    end
                end
            end
        end

        return result
    end)

    my.Hook(Cat, "DeleteCustom", function(key)
        local assignments = getAssignments()
        local tbl = assignments[key]
        if tbl ~= nil then
            if type(tbl) == "table" then compiledRules[tbl] = nil end
            assignments[key] = nil
        end
    end)

    local groupList = findGroupList(bagsMod)
    if groupList and not hookedGroupLists[groupList] then
        hookedGroupLists[groupList] = true
        local origUpdate = groupList.update
        groupList.update = function(row)
            origUpdate(row)
            if type(row.lines) ~= "table" then return end
            for _, line in ipairs(row.lines) do
                if line:IsShown() then
                    local btn = ensureLineButton(line)
                    local g = line.key and Cat.Get(line.key)
                    local isCustom = g and g.custom == true or false
                    btn:SetShown(isCustom)
                    if isCustom then
                        updateLineButton(line)
                    end
                end
            end
        end
    end
end

my.On("SettingChanged", function(scope)
    if scope == "ExtendedBags" then
        syncExpansionGroups()
        if type(API.RefreshBags) == "function" then
            API.RefreshBags()
        end
    end
end)

my.On("StyleChanged", function()
    local bagsMod = DaylightUI.GetModule and DaylightUI:GetModule("Bags")
    local groupList = findGroupList(bagsMod)
    if groupList and hookedGroupLists[groupList] and type(DaylightUI.OptionsPanel) == "table" and DaylightUI.OptionsPanel.IsShown and DaylightUI.OptionsPanel.IsShown() then
        if type(DaylightUI.OptionsPanel.Refresh) == "function" then
            DaylightUI.OptionsPanel.Refresh()
        end
    end
end)

DaylightUI:RegisterModule("ExtendedBags", {
    plugin = "ExtendedBags",
    label = L.PLUGIN_NAME,
    defaults = {
        enabled = true,
        matchMode = "or",
        categorizeByExpansion = false,
        categoriesInExpansion = false,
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
                        label = L.GROUP_EXPANSIONS,
                        hidden = function() return not HAS_EXPANSIONS end,
                        items = {
                            {
                                type = "toggle",
                                key = "categorizeByExpansion",
                                label = L.OPT_EXPAC,
                                desc = L.OPT_EXPAC_DESC,
                                disabled = function(get) return get("enabled") ~= true end,
                            },
                            {
                                type = "toggle",
                                key = "categoriesInExpansion",
                                label = L.OPT_EXPAC_CATS,
                                desc = L.OPT_EXPAC_CATS_DESC,
                                disabled = function(get) return get("enabled") ~= true or get("categorizeByExpansion") ~= true end,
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
        syncExpansionGroups()
    end,
})

my.On("Login", hookBagsModule)

if GetEquipmentSetIDs or GetNumEquipmentSets then
    local setEvents = CreateFrame("Frame")
    local ok = pcall(setEvents.RegisterEvent, setEvents, "EQUIPMENT_SETS_CHANGED")
    if ok then
        setEvents:SetScript("OnEvent", function()
            if type(API.RefreshBags) == "function" then
                API.RefreshBags()
            end
        end)
    end
end

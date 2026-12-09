---@type string, ExtendedBagsNS
local _, ns = ...

local type = type
local pairs = pairs
local rawget = rawget
local setmetatable = setmetatable

---@type ExtendedBagsLocale
local L = {}
ns.L = L

local function resolveLocale()
    if type(DaylightUI) == "table" and type(DaylightUI.LOCALE) == "string" and DaylightUI.LOCALE ~= "" then
        return DaylightUI.LOCALE
    end
    return (type(GetLocale) == "function" and GetLocale()) or "enUS"
end

local function applyTable(tbl)
    if type(tbl) ~= "table" then return end
    for k, v in pairs(tbl) do
        L[k] = v
    end
end

local function applyLocale(target)
    local locales = ns.locales
    if type(locales) ~= "table" then return end

    local en = locales["enUS"]
    applyTable(en)

    local chosen = locales[target]
    if type(chosen) ~= "table" and type(DaylightUI) == "table" and type(DaylightUI.LANGUAGE_FILE) == "table" then
        local alias = DaylightUI.LANGUAGE_FILE[target]
        if type(alias) == "string" then
            chosen = locales[alias]
        end
    end

    if type(chosen) == "table" and chosen ~= en then
        applyTable(chosen)
    end

    ns.locale = target
end

ns.locale = resolveLocale()

local deferred = false
if type(DaylightUI) == "table" and type(DaylightUI.WithLanguage) == "function" then
    local ranSync = false
    deferred = true
    ns.locales = {}
    DaylightUI.WithLanguage(function()
        ranSync = true
        if not deferred then return end
        deferred = false
        local target = resolveLocale()
        if target ~= ns.locale then
            applyLocale(target)
            if type(ns.OnLocaleUpdated) == "function" then
                ns.OnLocaleUpdated()
            end
        end
        ns.locales = nil
    end)
    if ranSync then
        deferred = false
        ns.locales = nil
    end
end

---@param loc string
---@param tbl table<string, string>
function ns.RegisterLocale(loc, tbl)
    if type(loc) ~= "string" or type(tbl) ~= "table" then return end
    if deferred and type(ns.locales) == "table" then
        ns.locales[loc] = tbl
    end

    local current = resolveLocale()
    if loc == "enUS" then
        for k, v in pairs(tbl) do
            if rawget(L, k) == nil then L[k] = v end
        end
    elseif loc == current then
        applyTable(tbl)
    elseif type(DaylightUI) == "table" and type(DaylightUI.LANGUAGE_FILE) == "table"
        and DaylightUI.LANGUAGE_FILE[current] == loc then
        local hasExact = type(ns.locales) == "table" and ns.locales[current] ~= nil
        if not hasExact then
            applyTable(tbl)
        end
    end
end

setmetatable(L, {
    __index = function(_, key) return key end,
})

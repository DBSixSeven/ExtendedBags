local _, ns = ...

local L = {}
ns.L = L
ns.locales = {}

local function resolveLocale()
    if type(DaylightUI) == "table" and type(DaylightUI.LOCALE) == "string" and DaylightUI.LOCALE ~= "" then
        return DaylightUI.LOCALE
    end
    return (type(GetLocale) == "function" and GetLocale()) or "enUS"
end

local function applyLocale(target)
    local locales = ns.locales
    local en = locales["enUS"]
    if type(en) == "table" then
        for k, v in pairs(en) do
            L[k] = v
        end
    end

    local chosen = locales[target]
    if type(chosen) ~= "table" and type(DaylightUI) == "table" and type(DaylightUI.LANGUAGE_FILE) == "table" then
        local alias = DaylightUI.LANGUAGE_FILE[target]
        if type(alias) == "string" then
            chosen = locales[alias]
        end
    end

    if type(chosen) == "table" and chosen ~= en then
        for k, v in pairs(chosen) do
            L[k] = v
        end
    end

    ns.locale = target
end

ns.locale = resolveLocale()

function ns.RegisterLocale(loc, tbl)
    if type(loc) ~= "string" or type(tbl) ~= "table" then return end
    ns.locales[loc] = tbl

    local current = resolveLocale()
    if loc == "enUS" then
        for k, v in pairs(tbl) do
            if rawget(L, k) == nil then L[k] = v end
        end
    elseif loc == current then
        for k, v in pairs(tbl) do
            L[k] = v
        end
    elseif type(DaylightUI) == "table" and type(DaylightUI.LANGUAGE_FILE) == "table"
        and DaylightUI.LANGUAGE_FILE[current] == loc and ns.locales[current] == nil then
        for k, v in pairs(tbl) do
            L[k] = v
        end
    end
end

if type(DaylightUI) == "table" and type(DaylightUI.WithLanguage) == "function" then
    DaylightUI.WithLanguage(function()
        local target = resolveLocale()
        if target ~= ns.locale then
            applyLocale(target)
        end
    end)
end

setmetatable(L, {
    __index = function(_, key) return key end,
})

local _, ns = ...

local L = {}
ns.L = L

local locale = (type(GetLocale) == "function" and GetLocale()) or "enUS"
ns.locale = locale

function ns.RegisterLocale(loc, tbl)
    if loc == "enUS" then
        for k, v in pairs(tbl) do
            if rawget(L, k) == nil then L[k] = v end
        end
    elseif loc == locale then
        for k, v in pairs(tbl) do
            L[k] = v
        end
    end
end

setmetatable(L, {
    __index = function(_, key) return key end,
})

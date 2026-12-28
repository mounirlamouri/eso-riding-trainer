-- The game's text functions, as far as the addon uses them. GetCVar gives the language.
function GetCVar(name) return name == "language.2" and (LANGUAGE or "en") or "" end
function ZO_CommaDelimitNumber(amount)
    local s = tostring(amount):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return s
end
function zo_strformat(text, ...)
    local values, language = { ... }, GetCVar("language.2")
    local separator = (language == "fr" or language == "es") and "\194\160" or ","
    local function value(i) return assert(values[tonumber(i)], "no value " .. i .. " for: " .. tostring(text)) end
    text = text:gsub("<<(%d)%[([^/%]]*)/([^%]]*)%]>>", function(i, one, many)
        local n = value(i)
        assert(type(n) == "number", "a plural needs a number")
        return (n == 1 or language == "fr" and n == 0) and one or many
    end)
    text = text:gsub("<<F:(%d)>>", function(i) return (value(i):gsub(",", separator)) end)
    text = text:gsub("<<%a?:?(%d)>>", function(i) return tostring(value(i)) end)
    assert(not text:find("<<", 1, true), "left over: " .. text)
    return text
end

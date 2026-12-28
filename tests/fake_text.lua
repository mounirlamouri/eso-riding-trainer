-- The game's text functions, as far as the addon uses them. GetCVar gives the language.
function GetCVar(name) return name == "language.2" and (LANGUAGE or "en") or "" end
function ZO_CommaDelimitNumber(amount)
    local s = tostring(amount):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return s
end
function zo_strformat(text, ...)
    local values, language = { ... }, GetCVar("language.2")
    local separator = ({ fr = "\194\160", es = "\194\160", ru = "\194\160", de = "." })[language] or ","
    local function value(i) return assert(values[tonumber(i)], "no value " .. i .. " for: " .. tostring(text)) end
    text = text:gsub("<<(%d)%[([^%]]*)%]>>", function(i, choices)
        local n, forms = value(i), {}
        assert(type(n) == "number", "a plural needs a number")
        for form in (choices .. "/"):gmatch("([^/]*)/") do forms[#forms + 1] = form end
        assert(#forms == (language == "ru" and 3 or 2), "plural forms: " .. choices)
        if language == "ru" then
            local ten, hundred = n % 10, n % 100
            if ten == 1 and hundred ~= 11 then return forms[1] end
            return ten >= 2 and ten <= 4 and (hundred < 12 or hundred > 14) and forms[2] or forms[3]
        end
        return (n == 1 or language == "fr" and n == 0) and forms[1] or forms[2]
    end)
    text = text:gsub("<<F:(%d)>>", function(i) return (value(i):gsub(",", separator)) end)
    text = text:gsub("<<%a?:?(%d)>>", function(i) return tostring(value(i)) end)
    assert(not text:find("<<", 1, true), "left over: " .. text)
    return text
end

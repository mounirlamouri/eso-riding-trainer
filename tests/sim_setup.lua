-- The riding, stablemaster, bank and character calls, on top of core/testing/fake_eso.lua.
RIDE = { carry = 60, speed = 60, stamina = 44, wait = 0, gold = 100, bank = 5000, id = "1", step = 3, scene = nil }

for i, name in ipairs({ "EVENT_MOUNT_INFO_UPDATED", "EVENT_MONEY_UPDATE", "EVENT_RIDING_SKILL_IMPROVEMENT",
    "EVENT_CHATTER_BEGIN", "EVENT_STABLE_INTERACT_START", "EVENT_STABLE_INTERACT_END" }) do _G[name] = 9000 + i end
RIDING_TRAIN_SPEED, RIDING_TRAIN_CARRYING_CAPACITY, RIDING_TRAIN_STAMINA = 1, 2, 3
RIDING_TRAIN_SOURCE_STABLES, RIDING_TRAIN_SOURCE_ITEM = 1, 2
CURT_MONEY, CURRENCY_LOCATION_CHARACTER, CURRENCY_LOCATION_BANK = 1, 0, 1
CHATTER_START_STABLE, INTERACTION_STABLE = 77, 16
CT_BACKDROP, CT_TEXTURE, TOP, LEFT, RIGHT = 2, 3, 1, 2, 8

local NAMES = { "Speed", "Carry Capacity", "Stamina" }
local KEYS = { "speed", "carry", "stamina" }
function GetString(_, i) return NAMES[i] or "" end
function GetRidingStats() return RIDE.carry, 60, RIDE.stamina, 60, RIDE.speed, 60 end
function GetTimeUntilCanBeTrained() return RIDE.wait, 72000000 end
function GetTrainingCost() return 250 end
function GetNumUpgradesPerStablemasterTraining() return RIDE.step end
function GetWorldName() return "NA Megaserver" end
function GetDisplayName() return "@tester" end
function GetCurrentCharacterId() return RIDE.id end
CHARS = { { "Runner", "1" }, { "Fresh", "2" }, { "Done", "3" }, { "Unknown", "4" } }
function GetNumCharacters() return #CHARS end
function GetCharacterInfo(i) return CHARS[i][1], 1, 50, 1, 1, 1, CHARS[i][2], 1 end
CraftStore_Account = { Default = { ["@tester"] = { ["$AccountWide"] = { ["NA Megaserver"] = { player = {
    Fresh = { mount = { speed = "0/60", stamina = "0/60", space = "0/60", time = 0 } },
    Done = { mount = { speed = "60/60", stamina = "60/60", space = "60/60", time = 0, complete = true } },
} } } } } }

ZO_SavedVars.NewAccountWide = function(_, name, _, _, defaults)
    _G[name] = _G[name] or {}
    for k, v in pairs(defaults) do if _G[name][k] == nil then _G[name][k] = type(v) == "table" and {} or v end end
    return _G[name]
end
function EVENT_MANAGER:RegisterForUpdate(_, _, fn) RIDE.tick = fn end

-- Banner: hidden or shown with its fragment.
RIDE.hidden = nil
ZO_HUDFadeSceneFragment = { New = function() return { SetHiddenForReason = function(_, _, hidden) RIDE.hidden = hidden end } end }
HUD_SCENE = { AddFragment = function() end }
HUD_UI_SCENE = HUD_SCENE
local makeControl = WINDOW_MANAGER.CreateControl
WINDOW_MANAGER.CreateControl = function(...)
    local c = makeControl(...)
    rawset(c, "GetTextWidth", function() return 200 end)
    return c
end

-- Gold
function GetCurrencyAmount(_, where) return where == CURRENCY_LOCATION_BANK and RIDE.bank or RIDE.gold end
function RIDE.SetGold(new) local old = RIDE.gold RIDE.gold = new FAKE.Fire(EVENT_MONEY_UPDATE, new, old) end
function GetMaxCurrencyTransfer() return RIDE.bank end
function IsBankOpen() return RIDE.bankOpen end
function GetBankingBag() return RIDE.bankBag or BAG_BANK end
RIDE.transfers = {}
function TransferCurrency(_, amount, from, to)
    assert(RIDE.bankOpen and from == CURRENCY_LOCATION_BANK and to == CURRENCY_LOCATION_CHARACTER, "bad transfer")
    RIDE.transfers[#RIDE.transfers + 1] = amount
    if RIDE.bankSilent then return end
    zo_callLater(function() RIDE.bank = RIDE.bank - amount RIDE.SetGold(RIDE.gold + amount) end, 100)
end
function RIDE.VisitBank(scene)
    -- As in the game: the interaction ends once the scene is hidden, so it is still open while hiding.
    RIDE.bankOpen = true
    for _, fn in ipairs(FAKE.scenes[scene or "bank"].callbacks) do fn(SCENE_SHOWN, SCENE_HIDING) end
    RIDE.bankOpen = false
    FAKE.HideScene(scene or "bank")
    FAKE.Drain()
end

-- Stablemaster: dialogue, then the stable, then the lesson; the points arrive one event each.
RIDE.trained, RIDE.closed, RIDE.selected = {}, 0, 0
function GetChatterOptionCount() return 2 end
function GetChatterOption(i) return "", i == 2 and CHATTER_START_STABLE or 1 end
function SelectChatterOption(i)
    assert(i == 2, "wrong option")
    RIDE.selected, RIDE.interaction = RIDE.selected + 1, INTERACTION_STABLE
    zo_callLater(function() FAKE.Fire(EVENT_STABLE_INTERACT_START) end, 100)
end
function GetInteractionType() return RIDE.interaction or 0 end
function TrainRiding(t)
    assert(RIDE.wait == 0 and RIDE.gold >= 250, "lesson refused")
    RIDE.trained[#RIDE.trained + 1] = t
    zo_callLater(function()
        RIDE.wait = 72000000
        RIDE.SetGold(RIDE.gold - 250)
        for _ = 1, RIDE.step do
            local old = RIDE[KEYS[t]]
            if old < 60 then
                RIDE[KEYS[t]] = old + 1
                FAKE.Fire(EVENT_RIDING_SKILL_IMPROVEMENT, t, old, old + 1, RIDING_TRAIN_SOURCE_STABLES)
            end
        end
    end, 100)
end
SCENE_MANAGER.ShowBaseScene = function()
    RIDE.closed, RIDE.interaction = RIDE.closed + 1, nil
    FAKE.Fire(EVENT_STABLE_INTERACT_END)
end
function RIDE.Talk() FAKE.Fire(EVENT_CHATTER_BEGIN, 2, 0) FAKE.Drain() end
function RIDE.Last() return (FAKE.printed[#FAKE.printed] or ""):gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "") .. "" end

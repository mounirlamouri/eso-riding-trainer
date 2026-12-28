-- The riding, stablemaster, bank and character calls, on top of core/testing/fake_eso.lua.
RIDE = { carry = 60, speed = 60, stamina = 44, wait = 0, gold = 100, bank = 5000, id = "1", step = 3, scene = nil }

for i, name in ipairs({ "EVENT_MOUNT_INFO_UPDATED", "EVENT_MONEY_UPDATE", "EVENT_RIDING_SKILL_IMPROVEMENT",
    "EVENT_CHATTER_BEGIN", "EVENT_STABLE_INTERACT_START", "EVENT_STABLE_INTERACT_END",
    "EVENT_PLAYER_COMBAT_STATE", "EVENT_ALL_GUI_SCREENS_RESIZED" }) do _G[name] = 9000 + i end
RIDING_TRAIN_SPEED, RIDING_TRAIN_CARRYING_CAPACITY, RIDING_TRAIN_STAMINA = 1, 2, 3
RIDING_TRAIN_SOURCE_STABLES, RIDING_TRAIN_SOURCE_ITEM = 1, 2
CURT_MONEY, CURRENCY_LOCATION_CHARACTER, CURRENCY_LOCATION_BANK = 1, 0, 1
CHATTER_START_STABLE, INTERACTION_STABLE = 77, 16
CT_BACKDROP, CT_TEXTURE, TOP, LEFT, RIGHT = 2, 3, 1, 2, 8

dofile("tests/fake_text.lua") -- run.py runs from the repository's root
local NAMES = ({ fr = { "Vitesse", "Capacité de port", "Vigueur" }, es = { "Velocidad", "Capacidad de carga", "Aguante" },
    ru = { "Скорость", "Грузоподъемность", "Запас сил" }, zh = { "速度", "载重", "耐力" },
    de = { "Geschwindigkeit", "Tragekapazität", "Ausdauer" }, jp = { "スピード", "運搬能力", "スタミナ" } })[LANGUAGE]
    or { "Speed", "Carry Capacity", "Stamina" }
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

-- Banner: hidden or shown with its fragment, for any of the reasons given.
RIDE.hidden, RIDE.window = nil, nil
ZO_HUDFadeSceneFragment = { New = function()
    local reasons = {}
    return { SetHiddenForReason = function(_, reason, hidden)
        assert(type(hidden) == "boolean", "hidden for " .. reason .. " is not a boolean")
        reasons[reason] = hidden or nil
        RIDE.hidden = next(reasons) ~= nil
    end }
end }
DT_MEDIUM, DT_HIGH = 1, 2
rawset(GuiRoot, "GetWidth", function() return 1920 end)
rawset(GuiRoot, "GetHeight", function() return 1080 end)
local makeWindow = WINDOW_MANAGER.CreateTopLevelWindow
WINDOW_MANAGER.CreateTopLevelWindow = function(...)
    local w = makeWindow(...)
    rawset(w, "SetWidth", function(self, width) rawset(self, "width", width) end)
    rawset(w, "GetWidth", function(self) return rawget(self, "width") end)
    rawset(w, "SetAnchor", function(self, _, _, _, x, y) rawset(self, "x", x) rawset(self, "y", y) end)
    rawset(w, "tier", DT_MEDIUM)
    rawset(w, "GetDrawTier", function(self) return rawget(self, "tier") end)
    rawset(w, "SetDrawTier", function(self, tier) rawset(self, "tier", tier) end)
    RIDE.window = w
    return w
end
function IsUnitInCombat() return RIDE.combat == true end
function RIDE.Fight(on) RIDE.combat = on FAKE.Fire(EVENT_PLAYER_COMBAT_STATE, on) end
-- The settings' scene, which the banner's preview joins for a while.
RIDE.previews = 0
RIDE.menu = {
    AddTemporaryFragment = function(_, fragment) assert(fragment) RIDE.previews = RIDE.previews + 1 end,
    RemoveTemporaryFragment = function(_, fragment) assert(fragment) RIDE.previews = RIDE.previews - 1 end,
}
SCENE_MANAGER.GetCurrentScene = function() return RIDE.menu end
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

-- Gamepad Options menu and its dialogs, as in zo_options_gamepad.lua and zo_genericdialog_gamepad.lua.
RIDE.categories, RIDE.dialogs = {}, {}
GAMEPAD_OPTIONS = { RegisterCustomCategory = function(_, entry) table.insert(RIDE.categories, entry) end }
SETTING_PANEL_ACCOUNT, ZO_GAMEPAD_OPTIONS_CATEGORY_SORT_ORDER = 9, { [9] = 100 }
SI_GAMEPAD_SELECT_OPTION, SI_GAMEPAD_BACK_OPTION, GAMEPAD_LEFT_DIALOG_TOOLTIP = 11, 12, 1
GAMEPAD_DIALOGS = { PARAMETRIC = 2 }
local color = { UnpackRGB = function() return 1, 1, 1 end }
ZO_GAMEPAD_COMPONENT_COLORS = { UNSELECTED_INACTIVE = color, SELECTED_ACTIVE = color }
ZO_GamepadEntryData = { New = function(_, text, icon)
    return { text = text, icon = icon, SetIconTintOnSelection = function() end }
end }
SCREEN_NARRATION_MANAGER = { RegisterDialogDropdown = function() end }
function ZO_GetDefaultParametricListDropdownNarrationText() end
GAMEPAD_TOOLTIPS = { LayoutTextBlockTooltip = function(_, _, text) RIDE.tooltip = text end }
function ZO_GenericGamepadDialog_ShowTooltip() end
function ZO_GenericGamepadDialog_HideTooltip() RIDE.tooltip = nil end
function ZO_Dialogs_RegisterCustomDialog(name, info) RIDE.dialogs[name] = info end
function ZO_Dialogs_ReleaseDialogOnButtonPress(name)
    assert(RIDE.dialog and RIDE.dialog.name == name, "not open")
    RIDE.dialog.info.onHidingCallback(RIDE.dialog)
    RIDE.dialog = nil
end
local function fakeDropdown()
    local d = { items = {}, active = false }
    for _, name in ipairs({ "SetNormalColor", "SetHighlightedColor", "SetSelectedItemTextColor", "SetSortsItems", "UpdateItems" }) do
        d[name] = function() end
    end
    function d:ClearItems() self.items = {} end
    function d:CreateItemEntry(name, callback) return { name = name, callback = callback } end
    function d:AddItem(item) table.insert(self.items, item) end
    function d:SelectItemByIndex(i, ignoreCallback)
        local item = assert(self.items[i], "no such item")
        self.shown = item.name
        if not ignoreCallback then item.callback(self, item.name, item) end
    end
    function d:Activate() self.active = true end
    function d:Deactivate() self.active = false end
    return d
end
function ZO_Dialogs_ShowGamepadDialog(name)
    local dialog = { name = name, info = assert(RIDE.dialogs[name], "unknown dialog"), rows = {}, target = 1 }
    dialog.entryList = {
        GetTargetData = function() return dialog.rows[dialog.target].data end,
        GetTargetControl = function() return dialog.rows[dialog.target].control end,
    }
    function dialog:setupFunc()
        for i, row in ipairs(self.info.parametricList) do
            local data = { dialog = self, text = row.text }
            for k, v in pairs(row.templateData) do data[k] = v end
            self.rows[i] = { data = data, control = { dropdown = fakeDropdown(), checkBox = {} } }
        end
        self:Select(1)
    end
    function dialog:Select(i) -- moving in the list sets the rows up again
        self.target = i
        for j, row in ipairs(self.rows) do row.data.setup(row.control, row.data, i == j) end
        self.info.parametricListOnSelectionChangedCallback(self, self.entryList, self.rows[i].data)
    end
    function dialog:Press(keybind)
        for _, button in ipairs(self.info.buttons) do if button.keybind == keybind then button.callback(self) end end
    end
    RIDE.dialog = dialog
    dialog.info.setup(dialog)
end
-- Checkbox rows of a gamepad dialog.
function SCREEN_NARRATION_MANAGER:QueueDialog(dialog) assert(dialog, "no dialog to narrate") end
function ZO_GetDefaultParametricListToggleNarrationText() end
function ZO_GamepadCheckBoxTemplate_Setup(control, data)
    control.text, control.checkBox.checked, control.checkBox.toggleFunction = data.text, data.checked(data), data.setChecked
end
function ZO_GamepadCheckBoxTemplate_OnClicked(control)
    local box = control.checkBox
    box.checked = not box.checked
    box:toggleFunction(box.checked)
end

-- Centre screen announcements.
CSA_CATEGORY_LARGE_TEXT, CENTER_SCREEN_ANNOUNCE_TYPE_DISPLAY_ANNOUNCEMENT = 2, 30
SOUNDS = { DISPLAY_ANNOUNCEMENT = "Display_Announcement" }
RIDE.alerts = {}
CENTER_SCREEN_ANNOUNCE = {
    CreateMessageParams = function(_, category, sound)
        assert(category == CSA_CATEGORY_LARGE_TEXT and sound, "category and sound")
        return { SetText = function(self, large, small) self.large, self.small = large, small end,
            SetCSAType = function(self, t) self.type = t end, SetLifespanMS = function(self, ms) self.ms = ms end }
    end,
    AddMessageWithParams = function(_, params)
        assert(params.type, "no type")
        RIDE.alerts[#RIDE.alerts + 1] = (params.large .. " / " .. params.small):gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")
    end,
}
-- Logs in: the addon loads again, keeping its saved data. Returns the alert shown, or nil.
function RIDE.Login(id)
    RIDE.id, RIDE.alerts = id, {}
    FAKE.timers, FAKE.handlers = {}, {}
    for line in io.lines("RidingTrainer.txt") do -- run.py runs from the repository's root
        if line:match("%.lua%s*$") then dofile((line:gsub("%s+$", ""))) end
    end
    FAKE.Boot("RidingTrainer")
    FAKE.Fire(EVENT_PLAYER_ACTIVATED)
    assert(#RIDE.alerts == 0, "not before the loading screen is gone")
    FAKE.Drain()
    FAKE.Fire(EVENT_PLAYER_ACTIVATED) FAKE.Drain() -- another zone
    assert(#RIDE.alerts <= 1, "once per login")
    return RIDE.alerts[1]
end

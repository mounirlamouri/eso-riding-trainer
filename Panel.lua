-- Settings > Addons > Riding Trainer.

local NS = RidingTrainer
NS.Panel = {}
local Panel = NS.Panel
local Logic = NS.Logic

NS.DEFAULTS = {
    order = "carry-speed-stamina",
    bankGold = "all",
    loginAlert = true,
    banner = true,
    bannerHideInCombat = false,
    bannerX = 50, -- percent, from the left
    bannerY = 0,  -- percent, from the top
    characters = {}, -- [server][character id] = { stats, readyAt }
}

-- A dropdown shows about 20 characters (a third of the panel, fixed by LibAddonMenu).
local SHORT_NAMES = { carry = "Carry", speed = "Speed", stamina = "Stamina" }

-- A setting of the banner, applied at once.
local function bannerSetting(key, control)
    control.getFunc = function() return NS.settings[key] end
    control.setFunc = function(v) NS.settings[key] = v NS.Banner.Refresh() end
    control.default = NS.DEFAULTS[key]
    if key ~= "banner" then control.disabled = function() return not NS.settings.banner end end
    return control
end

function Panel.Controls()
    local orders = {}
    for i, order in ipairs(Logic.ORDERS) do
        local names = {}
        for skill in order:gmatch("%a+") do names[#names + 1] = SHORT_NAMES[skill] end
        orders[i] = table.concat(names, ", ")
    end
    return {
        { type = "dropdown", name = "Train in this order",
          tooltip = "Carry is Carry Capacity. Each skill is trained to its maximum before the next one.",
          choices = orders, choicesValues = Logic.ORDERS,
          getFunc = function() return NS.settings.order end,
          setFunc = function(v) NS.settings.order = v NS.Game.Refresh() end,
          default = NS.DEFAULTS.order },
        { type = "dropdown", name = "Gold to carry when leaving the bank",
          tooltip = "Takes only what the character is missing. Gold is never put into the bank.",
          choices = { "Every lesson left", "One lesson", "Do not carry gold" },
          choicesValues = { "all", "one", "none" },
          getFunc = function() return NS.settings.bankGold end,
          setFunc = function(v) NS.settings.bankGold = v end,
          default = NS.DEFAULTS.bankGold },
        { type = "checkbox", name = "Alert at login",
          tooltip = "When you log in, shows in the middle of the screen which characters have a riding lesson ready. The banner is not affected.",
          getFunc = function() return NS.settings.loginAlert end,
          setFunc = function(v) NS.settings.loginAlert = v end,
          default = NS.DEFAULTS.loginAlert },
        bannerSetting("banner", { type = "checkbox", name = "Show the banner",
          tooltip = "The line that stays on screen until the character has trained." }),
        bannerSetting("bannerHideInCombat", { type = "checkbox", name = "Hide the banner in combat",
          tooltip = "The banner comes back when the fight is over." }),
        bannerSetting("bannerX", { type = "slider", name = "Banner, left to right (%)", min = 0, max = 100, step = 1,
          tooltip = "0 is the left edge of the screen, 50 the middle, 100 the right edge. The banner shows while these settings are open." }),
        bannerSetting("bannerY", { type = "slider", name = "Banner, top to bottom (%)", min = 0, max = 100, step = 1,
          tooltip = "0 is the top of the screen, above the compass, 100 the bottom. The banner shows while these settings are open." }),
    }
end

function Panel.Init()
    local panelName = NS.name .. "Panel"
    local panel = LibAddonMenu2:RegisterAddonPanel(panelName, {
        type = "panel", name = NS.title, displayName = NS.title, author = "mawneer",
        registerForRefresh = true, registerForDefaults = true,
    })
    LibAddonMenu2:RegisterOptionControls(panelName, Panel.Controls())
    local function preview(on)
        return function(which) if which == panel then NS.Banner.SetPreview(on) end end
    end
    CALLBACK_MANAGER:RegisterCallback("LAM-PanelOpened", preview(true))
    CALLBACK_MANAGER:RegisterCallback("LAM-PanelClosed", preview(false))
end

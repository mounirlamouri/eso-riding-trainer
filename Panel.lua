-- Settings > Addons > Riding Trainer.

local NS = RidingTrainer
NS.Panel = {}
local Panel = NS.Panel
local Logic = NS.Logic

NS.DEFAULTS = {
    order = "carry-speed-stamina",
    bankGold = "all",
    characters = {}, -- [server][character id] = { stats, readyAt }
}

function Panel.Controls()
    local orders = {}
    for i, order in ipairs(Logic.ORDERS) do
        local names = {}
        for skill in order:gmatch("%a+") do names[#names + 1] = NS.Game.SkillName(skill) end
        orders[i] = table.concat(names, ", ")
    end
    return {
        { type = "dropdown", name = "Train in this order",
          tooltip = "Each skill is trained to its maximum before the next one.",
          choices = orders, choicesValues = Logic.ORDERS,
          getFunc = function() return NS.settings.order end,
          setFunc = function(v) NS.settings.order = v NS.Game.Refresh() end,
          default = NS.DEFAULTS.order },
        { type = "dropdown", name = "Gold to carry when leaving the bank",
          tooltip = "Takes only what the character is missing. Gold is never put into the bank.",
          choices = { "Enough for every lesson left", "Enough for one lesson", "Do not carry gold" },
          choicesValues = { "all", "one", "none" },
          getFunc = function() return NS.settings.bankGold end,
          setFunc = function(v) NS.settings.bankGold = v end,
          default = NS.DEFAULTS.bankGold },
    }
end

function Panel.Init()
    local panelName = NS.name .. "Panel"
    LibAddonMenu2:RegisterAddonPanel(panelName, {
        type = "panel", name = NS.title, displayName = NS.title, author = "mawneer",
        registerForRefresh = true, registerForDefaults = true,
    })
    LibAddonMenu2:RegisterOptionControls(panelName, Panel.Controls())
end

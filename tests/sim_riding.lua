local NS = RidingTrainer
local function says(text, msg) check(RIDE.Last():find(text, 1, true), (msg or "") .. ": " .. RIDE.Last()) end

FAKE.Boot("RidingTrainer")
eq(RIDE.hidden, true, "no banner before the character is in the world")
FAKE.Fire(EVENT_PLAYER_ACTIVATED)

-- Banner: short of gold, then ready.
eq(RIDE.hidden, false, "banner shown")
check(NS.Banner.text:find("bring |cE08A5A250g|r (you have 100g)", 1, true), "asks for gold: " .. NS.Banner.text)
RIDE.Talk()
eq(RIDE.selected, 0, "cannot pay: the dialogue is left alone")

-- The bank: every lesson left (6 x 250g), minus what is carried.
NS.settings.bankGold = "none" RIDE.VisitBank()
eq(#RIDE.transfers, 0, "none: takes nothing")
NS.settings.bankGold = "one" RIDE.VisitBank()
eq(RIDE.transfers[1], 150, "one lesson")
NS.settings.bankGold = "all" RIDE.VisitBank()
eq(RIDE.transfers[2], 1250, "every lesson")
eq(RIDE.gold, 1500, "carried")
says("Took 1,250g from the bank", "reported when it arrives")
RIDE.VisitBank()
eq(#RIDE.transfers, 2, "enough already: takes nothing")
check(NS.Banner.text:find("Stamina |cE6C65C44 to 47|r", 1, true), "ready: " .. NS.Banner.text)

-- The stablemaster: opens the stable, trains, closes, reports.
RIDE.Talk()
eq(#RIDE.trained, 1, "one lesson")
eq(RIDE.trained[1], RIDING_TRAIN_STAMINA, "the only skill left")
eq(RIDE.closed, 1, "window closed")
says("Stamina 44 to 47 for 250g. 5 lessons left.", "lesson reported")
eq(RIDE.hidden, true, "banner gone")
RIDE.Talk()
eq(RIDE.selected, 1, "on cooldown: the dialogue is left alone")

-- The user opening the stable on cooldown keeps it open.
FAKE.Fire(EVENT_STABLE_INTERACT_START) FAKE.Drain()
eq(#RIDE.trained, 1, "no second lesson") eq(RIDE.closed, 1, "left open")

-- A Crown lesson is not reported as ours.
local before = #FAKE.printed
RIDE.stamina = 48 FAKE.Fire(EVENT_RIDING_SKILL_IMPROVEMENT, RIDING_TRAIN_STAMINA, 47, 48, RIDING_TRAIN_SOURCE_ITEM) FAKE.Drain()
eq(#FAKE.printed, before, "silent")

-- The daily reset has no event: the timer brings the banner back.
RIDE.wait = 0 RIDE.tick()
eq(RIDE.hidden, false, "banner back after the reset")

-- Default order: Carry Capacity first.
RIDE.carry, RIDE.speed, RIDE.stamina = 0, 0, 0
RIDE.Talk()
eq(RIDE.trained[2], RIDING_TRAIN_CARRYING_CAPACITY, "carry first")
eq(RIDE.carry, 3, "three points")

-- A poor bank gives what it has and says what is missing; house banks hold no gold.
RIDE.bank, RIDE.gold = 500, 0
RIDE.bankBag = 99 RIDE.VisitBank() eq(#RIDE.transfers, 2, "not the character's bank") RIDE.bankBag = nil
RIDE.VisitBank("gamepad_banking")
eq(RIDE.transfers[3], 500, "all the bank has")
says("14,250g more", "what is missing")

-- An empty bank says so, only when gold is missing.
eq(RIDE.bank, 0, "emptied")
RIDE.VisitBank()
eq(#RIDE.transfers, 3, "nothing to take")
says("No gold in the bank for riding lessons: 14,250g missing.", "empty bank")
local said = #FAKE.printed
NS.settings.bankGold = "none" RIDE.VisitBank()
NS.settings.bankGold = "one" RIDE.VisitBank()
eq(#FAKE.printed, said, "empty bank, nothing missing: silent")
NS.settings.bankGold = "all"

-- The bank not answering is said, not claimed as done.
RIDE.bank, RIDE.gold, RIDE.bankSilent = 90000, 0, true
RIDE.VisitBank()
says("The bank closed before giving", "no answer")

-- /ridetrain: own data, CraftStore's, and an unknown character.
local from = #FAKE.printed
SLASH_COMMANDS["/ridetrain"]("")
local text = table.concat(FAKE.printed, "\n", from + 1):gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")
check(text:find("Runner: Carry Capacity 3, Speed 0, Stamina 0. 59 lessons left (14,750g), trained today.", 1, true), text)
check(text:find("Fresh: Carry Capacity 0, Speed 0, Stamina 0. 60 lessons left (15,000g), ready now.", 1, true), text)
check(text:find("Unknown: not known yet, log in once.", 1, true), text)
check(text:find("1 character fully trained.", 1, true), text)

-- Fully trained: nothing at all.
RIDE.carry, RIDE.speed, RIDE.stamina, RIDE.wait, RIDE.bankSilent = 60, 60, 60, 0, false
RIDE.tick() eq(RIDE.hidden, true, "no banner")
local n = #RIDE.transfers RIDE.VisitBank() eq(#RIDE.transfers, n, "no gold")

-- Settings.
local c = FAKE.lam.controls
eq(c[1].default .. " " .. c[2].default, "carry speed", "default order")
eq(table.concat(c[1].choices, ", "), "Carry Capacity, Speed, Stamina", "the game's names")
for _, order in ipairs({ "speed-stamina-carry", "stamina-carry-speed", "speed-carry-stamina" }) do
    NS.settings.order = order -- "Reset to defaults" sets every control to its default
    c[1].setFunc(c[1].default) c[2].setFunc(c[2].default)
    eq(NS.settings.order, "carry-speed-stamina", "defaults from " .. order)
end
eq(c[3].default, "all", "default gold") eq(#c[3].choicesValues, 3, "three choices")
eq(FAKE.lam.panel.data.author, "mawneer", "author")

-- Gamepad mode: an entry in the Options menu opens the same settings.
eq(#RIDE.categories, 1, "one entry")
eq(RIDE.categories[1].text, "Riding Trainer", "entry name") eq(RIDE.categories[1].sortOrder, 102, "after Add-Ons")
NS.settings.order, NS.settings.bankGold = "speed-carry-stamina", "all"
RIDE.categories[1].callback()
local dialog = RIDE.dialog
eq(#dialog.rows, 8, "every setting")
local order, second, gold = dialog.rows[1].control.dropdown, dialog.rows[2].control.dropdown, dialog.rows[3].control.dropdown
eq(#order.items, 3, "three skills") eq(order.shown .. ", " .. second.shown, "Speed, Carry Capacity", "current order shown")
eq(gold.shown, "Every lesson left", "current gold shown")
check(RIDE.tooltip:find("before the next one", 1, true), "tooltip of the order")
dialog:Press("DIALOG_PRIMARY") eq(order.active, true, "opens the dropdown") eq(gold.active, false, "only that one")
order:SelectItemByIndex(1) eq(NS.settings.order, "carry-speed-stamina", "order saved")
order:Deactivate()
dialog:Select(2) eq(order.shown, "Carry Capacity", "kept while moving") eq(second.shown, "Speed", "the other one swapped")
dialog:Select(3)
check(RIDE.tooltip:find("never put into the bank", 1, true), "tooltip of the gold")
dialog:Press("DIALOG_PRIMARY") gold:SelectItemByIndex(3) eq(NS.settings.bankGold, "none", "gold saved")
eq(NS.settings.order, "carry-speed-stamina", "the other is untouched")
local box = dialog.rows[4].control
dialog:Select(4) eq(box.text, "Alert at login", "checkbox text") eq(box.checkBox.checked, true, "alert on by default")
dialog:Press("DIALOG_PRIMARY") eq(NS.settings.loginAlert, false, "alert off")
dialog:Select(4) eq(box.checkBox.checked, false, "still off")
dialog:Press("DIALOG_PRIMARY") eq(NS.settings.loginAlert, true, "alert on again")
dialog:Select(3)
dialog:Press("DIALOG_NEGATIVE") eq(RIDE.dialog, nil, "back closes") eq(gold.active, false, "dropdown closed too")

-- Banner options, with a lesson due (Stamina).
local function near1(actual, expected, msg) near(actual, expected, 0.01, msg) end
RIDE.carry, RIDE.speed, RIDE.stamina, RIDE.wait, RIDE.gold = 60, 60, 44, 0, 1000
RIDE.tick()
local w, controls = RIDE.window, {}
for _, control in ipairs(FAKE.lam.controls) do controls[control.name] = control end
local show, combat = controls["Show the banner"], controls["Hide the banner in combat"]
local across, down = controls["Banner, left to right (%)"], controls["Banner, top to bottom (%)"]
eq(RIDE.hidden, false, "shown") near1(w.x, 0, "centred by default") near1(w.y, 6, "at the top by default")
RIDE.Fight(true) eq(RIDE.hidden, false, "stays in combat by default")
combat.setFunc(true) eq(RIDE.hidden, true, "hidden in combat")
RIDE.Fight(false) eq(RIDE.hidden, false, "back after the fight")
RIDE.Fight(true) RIDE.tick() eq(RIDE.hidden, true, "the timer does not bring it back")
RIDE.Fight(false) combat.setFunc(false)
across.setFunc(0) near1(w.x - w.width / 2, -960, "left edge")
across.setFunc(100) near1(w.x + w.width / 2, 960, "right edge")
down.setFunc(100) near1(w.y + 28, 1080 - 6, "bottom edge")
across.setFunc(across.default) down.setFunc(down.default) near1(w.x, 0, "default place") near1(w.y, 6, "default place")
show.setFunc(false) eq(RIDE.hidden, true, "turned off") eq(across.disabled(), true, "place greyed out")
RIDE.tick() eq(RIDE.hidden, true, "stays off")
show.setFunc(true) eq(RIDE.hidden, false, "on again") eq(show.disabled, nil, "can always be turned on")

-- The preview: over the settings, even without a lesson and in combat; gone when they close.
RIDE.wait = 1000 RIDE.tick() eq(RIDE.hidden, true, "no lesson due")
combat.setFunc(true) RIDE.Fight(true)
CALLBACK_MANAGER:FireCallbacks("LAM-PanelOpened", { "another addon's panel" })
eq(RIDE.previews, 0, "another addon's settings")
CALLBACK_MANAGER:FireCallbacks("LAM-PanelOpened", FAKE.lam.panel)
eq(RIDE.previews, 1, "in the settings' scene") eq(RIDE.hidden, false, "previewed") eq(w.tier, DT_HIGH, "above the settings")
show.setFunc(false) eq(RIDE.hidden, true, "turned off in the settings") show.setFunc(true)
CALLBACK_MANAGER:FireCallbacks("LAM-PanelClosed", FAKE.lam.panel)
eq(RIDE.previews, 0, "left") eq(RIDE.hidden, true, "no preview left") eq(w.tier, DT_MEDIUM, "back to its place")
RIDE.Fight(false) combat.setFunc(false)
RIDE.categories[1].callback()
dialog = RIDE.dialog
eq(RIDE.previews, 1, "gamepad preview") eq(RIDE.hidden, false, "gamepad preview shown")
local place = dialog.rows[8].control.dropdown
dialog:Select(8) eq(#place.items, 11, "steps of 10") eq(place.shown, "0", "at the top")
place:SelectItemByIndex(3) eq(NS.settings.bannerY, 20, "moved with a controller") near1(w.y, 6 + 0.2 * 1040, "moved at once")
down.setFunc(37) dialog:Select(8) eq(#place.items, 12, "a value set with the slider") eq(place.shown, "37", "is shown and kept")
eq(place.items[4].name .. place.items[5].name .. place.items[6].name, "303740", "in order")
dialog:Press("DIALOG_NEGATIVE") eq(RIDE.previews, 0, "gamepad preview left") eq(RIDE.hidden, true, "gamepad preview gone")
down.setFunc(0)

-- The alert at login. Characters: Runner (1), Fresh (2, CraftStore: ready), Done (3), Unknown (4).
local function save(id, stamina, readyAt)
    local full = { cur = 60, max = 60 }
    RidingTrainer_SV.characters["NA Megaserver"][id] = { stats = { carry = full, speed = full, stamina = { cur = stamina, max = 60 } }, readyAt = readyAt }
end
local function current(stamina, wait, gold) RIDE.carry, RIDE.speed, RIDE.stamina, RIDE.wait, RIDE.gold = 60, 60, stamina, wait, gold end
RidingTrainer_SV.order = "carry-speed-stamina"
local HOUR = 3600
current(44, 0, 1000) save("2", 0, GetTimeStamp() + HOUR)
eq(RIDE.Login("1"), "Riding lesson ready for this character / Stamina 44 to 47", "only this one")
current(44, 0, 100)
eq(RIDE.Login("1"), "Riding lesson ready for this character / bring 250g (you have 100g)", "short of gold")
current(44, 0, 1000) save("2", 0, 0)
eq(RIDE.Login("1"), "Riding lesson ready for this character / Also ready: Fresh", "this one and another")
current(44, HOUR * 1000, 1000)
eq(RIDE.Login("1"), "Riding lesson ready on another character / Fresh", "trained today, another is ready")
current(60, 0, 1000)
eq(RIDE.Login("3"), "Riding lesson ready on another character / Fresh", "fully trained, another is ready")
save("1", 44, 0)
eq(RIDE.Login("3"), "Riding lessons ready on 2 other characters / Runner and Fresh", "two others")
RidingTrainer_SV.loginAlert = false
eq(RIDE.Login("3"), nil, "turned off")
RidingTrainer_SV.loginAlert = nil
check(RIDE.Login("3"), "on for players updating from 1.0.0")
save("1", 60, 0) save("2", 0, GetTimeStamp() + HOUR)
eq(RIDE.Login("3"), nil, "nothing ready")

-- Every text a player can meet, in German. The game's names come from the game.
local NS = RidingTrainer
local function plain(s) return (s:gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function said(text, msg)
    local last = plain(RIDE.Last())
    check(last:find(text, 1, true), (msg or "") .. ": " .. last)
end

FAKE.Boot("RidingTrainer") FAKE.Fire(EVENT_PLAYER_ACTIVATED)
eq(plain(NS.Banner.text), "Reitstunde bereit: bringt 250 Gold mit (Ihr habt 100 Gold)", "short of gold")
RIDE.VisitBank()
said("1.400 Gold für Reitstunden aus der Bank entnommen.", "bank")
eq(plain(NS.Banner.text), "Reitstunde bereit: Ausdauer von 44 auf 47", "ready")
RIDE.Talk()
said("Ausdauer von 44 auf 47 für 250 Gold. Noch 5 Reitstunden.", "trained")
RIDE.stamina, RIDE.wait = 54, 0 RIDE.tick() RIDE.Talk()
said("Noch 1 Reitstunde.", "one left")
RIDE.stamina, RIDE.wait = 59, 0 RIDE.tick() RIDE.Talk()
said("Ausdauer von 59 auf 60 für 250 Gold. Dieser Charakter hat alle Reitfähigkeiten vollständig verbessert.", "the last one")
RIDE.stamina, RIDE.wait, RIDE.gold, RIDE.bank = 54, 0, 0, 250 RIDE.VisitBank()
said("aus der Bank entnommen. Für den Rest fehlen noch 250 Gold.", "poor bank")
RIDE.VisitBank()
said("Kein Gold für Reitstunden in der Bank: Es fehlen 250 Gold.", "empty bank")
RIDE.bank, RIDE.bankSilent = 9000, true RIDE.VisitBank()
said("Die Bank wurde geschlossen, bevor 250 Gold für Reitstunden entnommen werden konnten.", "no answer")

local from = #FAKE.printed
SLASH_COMMANDS["/ridetrain"]("")
local text = plain(table.concat(FAKE.printed, "\n", from + 1))
for _, line in ipairs({
    "Runner: Tragekapazität 60, Geschwindigkeit 60, Ausdauer 54. Noch 2 Reitstunden (500 Gold), Reitstunde bereit.",
    "Fresh: Tragekapazität 0, Geschwindigkeit 0, Ausdauer 0. Noch 60 Reitstunden (15.000 Gold), Reitstunde bereit.",
    "Unknown: noch nicht bekannt, loggt Euch einmal mit diesem Charakter ein.",
    "1 Charakter vollständig ausgebildet.",
}) do check(text:find(line, 1, true), line .. " <> " .. text) end

local c = FAKE.lam.controls
eq(c[1].name, "Als Erstes ausbilden", "setting") eq(table.concat(c[1].choices, ", "), "Tragekapazität, Geschwindigkeit, Ausdauer", "the game's names")
RIDE.categories[1].callback()
eq(#RIDE.dialog.rows, 8, "every setting") eq(RIDE.dialog.rows[2].control.dropdown.shown, "Geschwindigkeit", "gamepad")

RIDE.gold, RIDE.wait = 5000, 0
eq(RIDE.Login("1"), "Reitstunde für diesen Charakter bereit / Auch bereit für: Fresh", "alert")
CHARS[#CHARS + 1] = { "Élodie", "5" } CHARS[#CHARS + 1] = { "Third", "6" } CHARS[#CHARS + 1] = { "Fourth", "7" }
local mounts = CraftStore_Account.Default["@tester"]["$AccountWide"]["NA Megaserver"].player
mounts["Élodie"], mounts.Third, mounts.Fourth = mounts.Fresh, mounts.Fresh, mounts.Fresh
RIDE.carry, RIDE.speed, RIDE.stamina = 60, 60, 60
eq(RIDE.Login("3"), "Reitstunden für 5 andere Charaktere bereit / Runner, Fresh, Élodie und 2 weitere", "many")

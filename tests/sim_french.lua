-- Every text a player can meet, in French. The game's names come from the game.
local NS = RidingTrainer
local NB = "\194\160"
local function plain(s) return (s:gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function said(text, msg) check(RIDE.Last():find(text, 1, true), (msg or "") .. ": " .. RIDE.Last()) end

FAKE.Boot("RidingTrainer") FAKE.Fire(EVENT_PLAYER_ACTIVATED)
eq(plain(NS.Banner.text), "Entraînement de monture prêt" .. NB .. ": apportez 250 pièces d'or (vous avez 100 pièces d'or)", "short of gold")
RIDE.VisitBank()
said("Retrait de 1" .. NB .. "400 pièces d'or à la banque pour l'entraînement de monture.", "bank")
eq(plain(NS.Banner.text), "Entraînement de monture prêt" .. NB .. ": Vigueur de 44 à 47", "ready")
RIDE.Talk()
said("Vigueur de 44 à 47 pour 250 pièces d'or. Encore 5 entraînements.", "trained")
RIDE.stamina, RIDE.wait = 59, 0 RIDE.tick() RIDE.Talk()
said("Vigueur de 59 à 60 pour 250 pièces d'or. Les compétences de monture de ce personnage sont au niveau maximum.", "the last one")
RIDE.stamina, RIDE.wait, RIDE.gold, RIDE.bank = 54, 0, 0, 250 RIDE.VisitBank()
said("à la banque pour l'entraînement de monture. Il manquera encore 250 pièces d'or pour la suite.", "poor bank")
RIDE.VisitBank()
said("Pas d'or en banque pour l'entraînement de monture" .. NB .. ": il manque 250 pièces d'or.", "empty bank")
RIDE.bank, RIDE.bankSilent = 9000, true RIDE.VisitBank()
said("La banque s'est fermée avant le retrait de 250 pièces d'or", "no answer")

local from = #FAKE.printed
SLASH_COMMANDS["/ridetrain"]("")
local text = plain(table.concat(FAKE.printed, "\n", from + 1))
for _, line in ipairs({
    "Runner" .. NB .. ": Capacité de port 60, Vitesse 60, Vigueur 54. Encore 2 entraînements (500 pièces d'or), entraînement prêt.",
    "Fresh" .. NB .. ": Capacité de port 0, Vitesse 0, Vigueur 0. Encore 60 entraînements (15" .. NB .. "000 pièces d'or), entraînement prêt.",
    "Unknown" .. NB .. ": pas encore connu, connectez-vous une fois à ce personnage.",
    "1 personnage au niveau maximum.",
}) do check(text:find(line, 1, true), line .. " <> " .. text) end

local c = FAKE.lam.controls
eq(c[1].name, "Entraîner en premier", "setting") eq(table.concat(c[1].choices, ", "), "Capacité de port, Vitesse, Vigueur", "the game's names")
RIDE.categories[1].callback()
eq(#RIDE.dialog.rows, 8, "every setting") eq(RIDE.dialog.rows[2].control.dropdown.shown, "Vitesse", "gamepad")

RIDE.gold, RIDE.wait = 5000, 0
eq(RIDE.Login("1"), "Entraînement de monture prêt pour ce personnage / Prêt aussi pour" .. NB .. ": Fresh", "alert")
CHARS[#CHARS + 1] = { "Élodie", "5" } CHARS[#CHARS + 1] = { "Third", "6" } CHARS[#CHARS + 1] = { "Fourth", "7" }
local mounts = CraftStore_Account.Default["@tester"]["$AccountWide"]["NA Megaserver"].player
mounts["Élodie"], mounts.Third, mounts.Fourth = mounts.Fresh, mounts.Fresh, mounts.Fresh
RIDE.carry, RIDE.speed, RIDE.stamina = 60, 60, 60
eq(RIDE.Login("3"), "Entraînement de monture prêt pour 5 autres personnages / Runner, Fresh, Élodie et 2 autres", "many")

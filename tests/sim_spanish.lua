-- Every text a player can meet, in Spanish. The game's names come from the game.
local NS = RidingTrainer
local NB = "\194\160"
local function plain(s) return (s:gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function said(text, msg) check(RIDE.Last():find(text, 1, true), (msg or "") .. ": " .. RIDE.Last()) end

FAKE.Boot("RidingTrainer") FAKE.Fire(EVENT_PLAYER_ACTIVATED)
eq(plain(NS.Banner.text), "Lección de montar lista: trae 250 de oro (tienes 100 de oro)", "short of gold")
RIDE.VisitBank()
said("Retirada de 1" .. NB .. "400 de oro del banco para las lecciones de montar.", "bank")
eq(plain(NS.Banner.text), "Lección de montar lista: Aguante de 44 a 47", "ready")
RIDE.Talk()
said("Aguante de 44 a 47 por 250 de oro. Quedan 5 lecciones.", "trained")
RIDE.stamina, RIDE.wait = 54, 0 RIDE.tick() RIDE.Talk()
said("Aguante de 54 a 57 por 250 de oro. Queda 1 lección.", "one left")
RIDE.stamina, RIDE.wait = 59, 0 RIDE.tick() RIDE.Talk()
said("Aguante de 59 a 60 por 250 de oro. Este personaje tiene al máximo sus habilidades de montar.", "the last one")
RIDE.stamina, RIDE.wait, RIDE.gold, RIDE.bank = 54, 0, 0, 250 RIDE.VisitBank()
said("del banco para las lecciones de montar. Para el resto harán falta 250 de oro más.", "poor bank")
RIDE.VisitBank()
said("No hay oro en el banco para las lecciones de montar: faltan 250 de oro.", "empty bank")
RIDE.bank, RIDE.bankSilent = 9000, true RIDE.VisitBank()
said("El banco se ha cerrado antes de la retirada de 250 de oro", "no answer")

local from = #FAKE.printed
SLASH_COMMANDS["/ridetrain"]("")
local text = plain(table.concat(FAKE.printed, "\n", from + 1))
for _, line in ipairs({
    "Runner: Capacidad de carga 60, Velocidad 60, Aguante 54. Quedan 2 lecciones (500 de oro), lección lista.",
    "Fresh: Capacidad de carga 0, Velocidad 0, Aguante 0. Quedan 60 lecciones (15" .. NB .. "000 de oro), lección lista.",
    "Unknown: aún sin datos, inicia sesión una vez con este personaje.",
    "1 personaje con todo al máximo.",
}) do check(text:find(line, 1, true), line .. " <> " .. text) end

local c = FAKE.lam.controls
eq(c[1].name, "Entrenar en primer lugar", "setting") eq(table.concat(c[1].choices, ", "), "Capacidad de carga, Velocidad, Aguante", "the game's names")
RIDE.categories[1].callback()
eq(#RIDE.dialog.rows, 8, "every setting") eq(RIDE.dialog.rows[2].control.dropdown.shown, "Velocidad", "gamepad")

RIDE.gold, RIDE.wait = 5000, 0
eq(RIDE.Login("1"), "Lección de montar lista para este personaje / Lista también para: Fresh", "alert")
CHARS[#CHARS + 1] = { "Élodie", "5" } CHARS[#CHARS + 1] = { "Third", "6" } CHARS[#CHARS + 1] = { "Fourth", "7" }
local mounts = CraftStore_Account.Default["@tester"]["$AccountWide"]["NA Megaserver"].player
mounts["Élodie"], mounts.Third, mounts.Fourth = mounts.Fresh, mounts.Fresh, mounts.Fresh
RIDE.carry, RIDE.speed, RIDE.stamina = 60, 60, 60
eq(RIDE.Login("3"), "Lecciones de montar listas para otros 5 personajes / Runner, Fresh, Élodie y 2 más", "many")

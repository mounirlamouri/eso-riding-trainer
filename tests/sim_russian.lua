-- Every text a player can meet, in Russian. The game's names come from the game.
local NS = RidingTrainer
local NB = "\194\160"
local function plain(s) return (s:gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function said(text, msg)
    local last = plain(RIDE.Last())
    check(last:find(text, 1, true), (msg or "") .. ": " .. last)
    check(not last:find("..", 1, true), "two full stops: " .. last)
end

FAKE.Boot("RidingTrainer") FAKE.Fire(EVENT_PLAYER_ACTIVATED)
eq(plain(NS.Banner.text), "Доступен урок верховой езды: возьмите с собой 250 зол. (у вас 100 зол.)", "short of gold")
RIDE.VisitBank()
said("Из банка взято 1" .. NB .. "400 зол. на уроки верховой езды.", "bank")
eq(plain(NS.Banner.text), "Доступен урок верховой езды: Запас сил с 44 до 47", "ready")
RIDE.Talk()
said("Запас сил с 44 до 47 за 250 зол. Осталось 5 уроков.", "five left")
RIDE.stamina, RIDE.wait = 51, 0 RIDE.tick() RIDE.Talk()
said("Запас сил с 51 до 54 за 250 зол. Осталось 2 урока.", "two left")
RIDE.stamina, RIDE.wait = 54, 0 RIDE.tick() RIDE.Talk()
said("Запас сил с 54 до 57 за 250 зол. Остался 1 урок.", "one left")
RIDE.stamina, RIDE.wait = 59, 0 RIDE.tick() RIDE.Talk()
said("Запас сил с 59 до 60 за 250 зол. Навыки верховой езды этого персонажа полностью улучшены.", "the last one")
RIDE.stamina, RIDE.wait, RIDE.gold, RIDE.bank = 54, 0, 0, 250 RIDE.VisitBank()
said("на уроки верховой езды. На остальные нужно еще 250 зол.", "poor bank")
RIDE.VisitBank()
said("В банке нет золота на уроки верховой езды: не хватает 250 зол.", "empty bank")
RIDE.bank, RIDE.bankSilent = 9000, true RIDE.VisitBank()
said("Банк закрылся раньше, чем удалось снять 250 зол. на уроки верховой езды.", "no answer")

for n, text in pairs({ [1] = "Остался 1 урок", [4] = "Осталось 4 урока", [11] = "Осталось 11 уроков", [12] = "Осталось 12 уроков",
    [21] = "Остался 21 урок", [22] = "Осталось 22 урока", [60] = "Осталось 60 уроков" }) do eq(NS.Say("lessonsLeft", n), text, "plural") end

local from = #FAKE.printed
SLASH_COMMANDS["/ridetrain"]("")
local text = plain(table.concat(FAKE.printed, "\n", from + 1))
for _, line in ipairs({
    "Runner: Грузоподъемность 60, Скорость 60, Запас сил 54. Осталось 2 урока (500 зол.), урок доступен.",
    "Fresh: Грузоподъемность 0, Скорость 0, Запас сил 0. Осталось 60 уроков (15" .. NB .. "000 зол.), урок доступен.",
    "Unknown: данных пока нет, войдите в игру за этого персонажа хотя бы раз.",
    "Полностью улучшены навыки: 1 персонаж.",
}) do check(text:find(line, 1, true), line .. " <> " .. text) end

local c = FAKE.lam.controls
eq(c[1].name, "Улучшать первым", "setting") eq(table.concat(c[1].choices, ", "), "Грузоподъемность, Скорость, Запас сил", "the game's names")
RIDE.categories[1].callback()
eq(#RIDE.dialog.rows, 8, "every setting") eq(RIDE.dialog.rows[2].control.dropdown.shown, "Скорость", "gamepad")

RIDE.gold, RIDE.wait = 5000, 0
eq(RIDE.Login("1"), "Этому персонажу доступен урок верховой езды / Также доступен для: Fresh", "alert")
CHARS[#CHARS + 1] = { "Élodie", "5" } CHARS[#CHARS + 1] = { "Third", "6" } CHARS[#CHARS + 1] = { "Fourth", "7" }
local mounts = CraftStore_Account.Default["@tester"]["$AccountWide"]["NA Megaserver"].player
mounts["Élodie"], mounts.Third, mounts.Fourth = mounts.Fresh, mounts.Fresh, mounts.Fresh
RIDE.carry, RIDE.speed, RIDE.stamina = 60, 60, 60
eq(RIDE.Login("3"), "Урок верховой езды доступен другим персонажам (5) / Runner, Fresh, Élodie и еще 2", "many")

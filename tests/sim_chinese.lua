-- Every text a player can meet, in Chinese. The game's names come from the game.
local NS = RidingTrainer
local function plain(s) return (s:gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function said(text, msg)
    local last = plain(RIDE.Last())
    check(last:find(text, 1, true), (msg or "") .. ": " .. last)
end

FAKE.Boot("RidingTrainer") FAKE.Fire(EVENT_PLAYER_ACTIVATED)
eq(plain(NS.Banner.text), "骑术课程准备完毕：请携带250金币（现有100金币）", "short of gold")
RIDE.VisitBank()
said("已从银行取出1,400金币，用于骑术课程。", "bank")
eq(plain(NS.Banner.text), "骑术课程准备完毕：耐力 从44到47", "ready")
RIDE.Talk()
said("耐力 从44到47，花费250金币。还剩5节课程。", "trained")
RIDE.stamina, RIDE.wait = 59, 0 RIDE.tick() RIDE.Talk()
said("耐力 从59到60，花费250金币。该角色的骑术技能已全部升级到上限。", "the last one")
RIDE.stamina, RIDE.wait, RIDE.gold, RIDE.bank = 54, 0, 0, 250 RIDE.VisitBank()
said("用于骑术课程。 其余课程还需要250金币。", "poor bank")
RIDE.VisitBank()
said("银行里没有金币用于骑术课程：还缺250金币。", "empty bank")
RIDE.bank, RIDE.bankSilent = 9000, true RIDE.VisitBank()
said("银行已关闭，未能取出用于骑术课程的250金币。", "no answer")

local from = #FAKE.printed
SLASH_COMMANDS["/ridetrain"]("")
local text = plain(table.concat(FAKE.printed, "\n", from + 1))
for _, line in ipairs({
    "Runner：载重 60、速度 60、耐力 54。还剩2节课程（500金币），课程准备完毕。",
    "Fresh：载重 0、速度 0、耐力 0。还剩60节课程（15,000金币），课程准备完毕。",
    "Unknown：暂无数据，请用该角色登录一次。",
    "1个角色的骑术技能已全部升级到上限。",
}) do check(text:find(line, 1, true), line .. " <> " .. text) end

local c = FAKE.lam.controls
eq(c[1].name, "首先训练", "setting") eq(table.concat(c[1].choices, ", "), "载重, 速度, 耐力", "the game's names")
RIDE.categories[1].callback()
eq(#RIDE.dialog.rows, 8, "every setting") eq(RIDE.dialog.rows[2].control.dropdown.shown, "速度", "gamepad")

RIDE.gold, RIDE.wait = 5000, 0
eq(RIDE.Login("1"), "该角色的骑术课程准备完毕 / 其他准备完毕的角色：Fresh", "alert")
CHARS[#CHARS + 1] = { "Élodie", "5" } CHARS[#CHARS + 1] = { "Third", "6" } CHARS[#CHARS + 1] = { "Fourth", "7" }
local mounts = CraftStore_Account.Default["@tester"]["$AccountWide"]["NA Megaserver"].player
mounts["Élodie"], mounts.Third, mounts.Fourth = mounts.Fresh, mounts.Fresh, mounts.Fresh
RIDE.carry, RIDE.speed, RIDE.stamina = 60, 60, 60
eq(RIDE.Login("3"), "另外5个角色的骑术课程准备完毕 / Runner、Fresh、Élodie和另外2个", "many")

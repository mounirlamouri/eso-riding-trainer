-- Every text a player can meet, in Japanese. The game's names come from the game.
local NS = RidingTrainer
local function plain(s) return (s:gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function said(text, msg)
    local last = plain(RIDE.Last())
    check(last:find(text, 1, true), (msg or "") .. ": " .. last)
end

FAKE.Boot("RidingTrainer") FAKE.Fire(EVENT_PLAYER_ACTIVATED)
eq(plain(NS.Banner.text), "騎乗レッスン準備完了: 250ゴールドを持参してください(所持金100ゴールド)", "short of gold")
RIDE.VisitBank()
said("騎乗レッスン用に銀行から1,400ゴールドを引き出しました。", "bank")
eq(plain(NS.Banner.text), "騎乗レッスン準備完了: スタミナ 44から47", "ready")
RIDE.Talk()
said("スタミナ 44から47、費用250ゴールド。レッスン残り5回。", "trained")
RIDE.stamina, RIDE.wait = 59, 0 RIDE.tick() RIDE.Talk()
said("スタミナ 59から60、費用250ゴールド。このキャラクターの騎乗スキルは最大限にアップグレード済みです。", "the last one")
RIDE.stamina, RIDE.wait, RIDE.gold, RIDE.bank = 54, 0, 0, 250 RIDE.VisitBank()
said("引き出しました。 残りのレッスンにはあと250ゴールド必要です。", "poor bank")
RIDE.VisitBank()
said("銀行に騎乗レッスン用のゴールドがありません。250ゴールド不足しています。", "empty bank")
RIDE.bank, RIDE.bankSilent = 9000, true RIDE.VisitBank()
said("騎乗レッスン用の250ゴールドを引き出す前に銀行が閉じました。", "no answer")

local from = #FAKE.printed
SLASH_COMMANDS["/ridetrain"]("")
local text = plain(table.concat(FAKE.printed, "\n", from + 1))
for _, line in ipairs({
    "Runner: 運搬能力 60, スピード 60, スタミナ 54。レッスン残り2回(500ゴールド)、レッスン準備完了。",
    "Fresh: 運搬能力 0, スピード 0, スタミナ 0。レッスン残り60回(15,000ゴールド)、レッスン準備完了。",
    "Unknown: まだ情報がありません。このキャラクターで一度ログインしてください。",
    "1人のキャラクターが最大限にアップグレード済みです。",
}) do check(text:find(line, 1, true), line .. " <> " .. text) end

local c = FAKE.lam.controls
eq(c[1].name, "最初に訓練", "setting") eq(table.concat(c[1].choices, ", "), "運搬能力, スピード, スタミナ", "the game's names")
RIDE.categories[1].callback()
eq(#RIDE.dialog.rows, 8, "every setting") eq(RIDE.dialog.rows[2].control.dropdown.shown, "スピード", "gamepad")

RIDE.gold, RIDE.wait = 5000, 0
eq(RIDE.Login("1"), "このキャラクターは騎乗レッスンを受けられます / 他に受けられるキャラクター: Fresh", "alert")
CHARS[#CHARS + 1] = { "Élodie", "5" } CHARS[#CHARS + 1] = { "Third", "6" } CHARS[#CHARS + 1] = { "Fourth", "7" }
local mounts = CraftStore_Account.Default["@tester"]["$AccountWide"]["NA Megaserver"].player
mounts["Élodie"], mounts.Third, mounts.Fourth = mounts.Fresh, mounts.Fresh, mounts.Fresh
RIDE.carry, RIDE.speed, RIDE.stamina = 60, 60, 60
eq(RIDE.Login("3"), "他の5人のキャラクターが騎乗レッスンを受けられます / Runner, Fresh, Élodie, 他2人", "many")

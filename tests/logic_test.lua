local L = RidingTrainer.Logic
local function stats(c, sp, st)
    return { carry = { cur = c, max = 60 }, speed = { cur = sp, max = 60 }, stamina = { cur = st, max = 60 } }
end

eq(L.Next(stats(0, 0, 0), "carry-speed-stamina"), "carry", "first of the order")
eq(L.Next(stats(60, 0, 0), "carry-speed-stamina"), "speed", "skips a maxed skill")
eq(L.Next(stats(60, 60, 44), "carry-speed-stamina"), "stamina", "last skill")
eq(L.Next(stats(0, 0, 0), "stamina-speed-carry"), "stamina", "another order")
eq(L.Next(stats(60, 60, 60), "carry-speed-stamina"), nil, "fully trained")

eq(L.Lessons(stats(0, 0, 0), 3), 60, "new character")
eq(L.Lessons(stats(60, 60, 44), 3), 6, "16 points take 6 lessons")
eq(L.Lessons(stats(59, 59, 59), 3), 3, "points do not spill into another skill")
eq(L.Lessons(stats(60, 60, 60), 3), 0, "none left")

eq(L.GoldWanted("all", 6, 250), 1500, "every lesson")
eq(L.GoldWanted("one", 6, 250), 250, "one lesson")
eq(L.GoldWanted("one", 0, 250), 0, "one lesson, fully trained")
eq(L.GoldWanted("none", 6, 250), 0, "no gold")

eq(L.Withdrawal(1500, 200, 99999), 1300, "only what is missing")
eq(L.Withdrawal(1500, 2000, 99999), 0, "never deposits")
eq(L.Withdrawal(1500, 0, 400), 400, "a poor bank gives what it has")
eq(#L.ORDERS, 6, "all orders offered")

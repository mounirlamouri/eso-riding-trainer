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

-- The skill order: a skill put in a place swaps with the one that was there.
eq(L.At("carry-speed-stamina", 1) .. L.At("carry-speed-stamina", 2), "carryspeed", "skills by place")
eq(L.Place("carry-speed-stamina", 1, "stamina"), "stamina-speed-carry", "last to first")
eq(L.Place("carry-speed-stamina", 1, "speed"), "speed-carry-stamina", "second to first")
eq(L.Place("carry-speed-stamina", 2, "stamina"), "carry-stamina-speed", "last to second")
eq(L.Place("carry-speed-stamina", 2, "carry"), "speed-carry-stamina", "first to second")
eq(L.Place("carry-speed-stamina", 2, "speed"), "carry-speed-stamina", "no change")

local function alert(lesson, ...) return table.concat({ L.Alert(lesson, { ... }) }, " / ") end
eq(alert(nil), "", "nothing ready: no alert")
eq(alert("Speed 0 to 3"), "Riding lesson ready for this character / Speed 0 to 3", "only this one")
eq(alert("Speed 0 to 3", "A"), "Riding lesson ready for this character / Also ready: A", "this one and another")
eq(alert("Speed 0 to 3", "A", "B"), "Riding lesson ready for this character / Also ready: A and B", "this one and two")
eq(alert(nil, "A"), "Riding lesson ready on another character / A", "one other")
eq(alert(nil, "A", "B"), "Riding lessons ready on 2 other characters / A and B", "two others")
eq(alert(nil, "A", "B", "C"), "Riding lessons ready on 3 other characters / A, B and C", "three names fit")
eq(alert(nil, "A", "B", "C", "D"), "Riding lessons ready on 4 other characters / A, B, C and 1 more", "the rest is counted")

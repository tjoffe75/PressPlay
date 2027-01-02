-- class: PALADIN
-- The small buttons of a paladin: the two Seals, Divine Shield and Lay on Hands.
for _, id in ipairs({ 465, 19740, 21084, 20375, 1020, 633 }) do known[id] = true end
auras[465] = true
world("paladin", 0.3)
caption("Seals, Divine Shield and Lay on Hands", "A small button for each, also in a fight.")
look("circle")
card("seal", -735, 180, false, "Two Seals", BLUE, { { "Left-click", "The first one" }, { "Right-click", "The second one" }, last = "You pick which two" })
another() look("circle")
card("shield", -355, 180, false, "Divine Shield", BLUE, { { "Left-click", "On yourself" }, { "Not learned yet?", "Divine Protection" }, last = "Grey until it is ready" })
another() look("circle")
card("hands", 25, 180, false, "Lay on Hands", BLUE, { { "Left-click", "On yourself" }, last = "Grey until it is ready" })

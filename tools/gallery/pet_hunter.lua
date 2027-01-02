-- class: HUNTER
-- The small buttons for the pet and for the aspects.
for _, id in ipairs({ 13165, 5118, 883, 982 }) do known[id] = true end
auras[13165], pet = true, true
world("hunter", 0.2, 0.66)
caption("Your pet and your aspects", "A small button for each, also in a fight.")
look("circle")
card("pet", -665, 270, false, "Your pet", BLUE, { { "Left-click", "Calls it, or revives it" }, { "Right-click", "Always revives it" }, last = "Lit: it is with you" })
another() look("circle")
card("aspects", -105, 270, false, "Two aspects", BLUE, { { "Left-click", "Such as the Hawk" }, { "Right-click", "Such as the Cheetah" }, last = "You pick which two" })

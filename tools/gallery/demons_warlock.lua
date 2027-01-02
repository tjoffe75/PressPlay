-- class: WARLOCK
-- The small button for the demon, three times: what is out, the next one, and that one called.
for _, id in ipairs({ 706, 688, 697, 712, 691 }) do known[id] = true end
auras[706], pet, bags[6265] = true, true, 7
world("warlock", 0.22)
caption("Change demon in two clicks", "One small button for all your demons. It remembers the one you had last.")
ns.Choices.Cast(688) look("circle")
card("pet", -735, 180, false, "Now", BLUE, { { "Imp", "Your demon is out" }, last = "Lit: it is with you" })
another()
ns.DB.char.choice.pet = "void" look("circle")
card("pet", -355, 180, true, "Right-click", GOLD, { { "Voidwalker", "Shows the next demon" }, { "Once more", "The one after that" }, last = "Grey: not called yet" })
another()
ns.Choices.Cast(697) look("circle")
card("pet", 25, 180, false, "Left-click", BLUE, { { "Voidwalker", "Calls the one shown" }, last = "Lit: it is with you" })

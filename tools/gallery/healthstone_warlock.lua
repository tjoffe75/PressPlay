-- class: WARLOCK
-- The small buttons for the Healthstone and the Soulstone, and who has the Soulstone.
for _, id in ipairs({ 706, 688, 6201, 6202, 5699, 11729, 11730, 693, 20752, 20755, 20756, 20757 }) do known[id] = true end
auras[706], pet, bags[9421], bags[16896], bags[6265] = true, true, 1, 1, 7
world("warlock", 0.22)
caption("Healthstone and Soulstone", "Left-click to use, right-click to make.")
look("circle")
card("health", -620, 280, false, "Healthstone", BLUE, { { "Left-click", "Use it" }, { "Right-click", "Make a new one" }, last = "Always your best" })
another()
look("circle")
ns.CastTarget.Sent("Anna") ns.Given.Cast(20707) refresh()
card("soul", -20, 280, false, "Soulstone", BLUE, { { "Left-click", "On your target, or on you" }, { "Right-click", "Make a new one" },
  last = "See who has it, and how long" })

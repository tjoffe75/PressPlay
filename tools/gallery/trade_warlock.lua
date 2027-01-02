-- class: WARLOCK
-- The button for the Healthstone, drawn large: for the player, and in a trade with somebody of a lower level.
for _, id in ipairs({ 706, 688, 6201, 6202, 5699, 11729, 11730 }) do known[id] = true end
auras[706], pet, bags[9421], bags[6265] = true, true, 1, 7
world("warlock", 0.22)
caption("A Healthstone for everyone", "Open a trade, and the same button serves the other player.")
look("circle")
card("health", -620, 280, false, "For you", BLUE, { { "Left-click", "Use it" }, { "Right-click", "Make a new one" }, last = "Always your best" })
another()
bags[9421], bags[5509] = 0, 1
trading, partner = true, 25
look("circle")
card("health", -20, 280, true, "In a trade with a level 25", GOLD, { { "Left-click", "Puts it in the trade" }, { "Right-click", "Makes one for them" },
  last = "Always the best for their level" })

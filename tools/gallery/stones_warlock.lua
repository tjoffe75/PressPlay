-- class: WARLOCK
-- The small button for the stone on the weapon: one click for each of the two.
for _, id in ipairs({ 706, 688, 2362, 6366 }) do known[id] = true end
auras[706], pet, bags[6265] = true, true, 7
world("warlock", 0.22)
caption("Spellstone or Firestone", "One small button for both. PressPlay tells you when your weapon has none.")
weapons[16], marks[16] = true, 8059 ns.Choices.Cast(2362) look("circle")
card("stone", -620, 280, false, "Left-click: Spellstone", BLUE, { { "First click", "Makes it, if you have none" }, { "Next click", "Puts it on your weapon" },
  last = "Lit while it is on" })
another()
marks[16] = 1803 ns.Choices.Cast(6366) look("circle")
card("stone", -20, 280, false, "Right-click: Firestone", BLUE, { { "First click", "Makes it, if you have none" }, { "Next click", "Puts it on your weapon" },
  last = "Lit while it is on" })

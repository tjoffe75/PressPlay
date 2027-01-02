-- class: PRIEST
-- The small buttons of a priest: Fear Ward and Desperate Prayer.
for _, id in ipairs({ 1243, 588, 6346, 13908 }) do known[id] = true end
auras[1243] = true
world("priest", 0.2)
caption("Fear Ward and Desperate Prayer", "A small button for each, also in a fight.")
look("circle")
card("ward", -620, 280, false, "Fear Ward", BLUE, { { "Left-click", "On your target, or on you" }, { "Right-click", "On you" }, last = "Grey until it is ready again" })
another() look("circle")
card("prayer", -20, 280, false, "Desperate Prayer", BLUE, { { "Left-click", "Heals you" }, last = "Grey until it is ready again" })

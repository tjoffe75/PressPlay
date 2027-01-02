-- class: PRIEST
-- The same picture as buttons.lua, for a priest.
for _, id in ipairs({ 1243, 588, 14752, 6346, 13908 }) do known[id] = true end
auras[1243] = true
look("circle")
world("priest", 0.2)
caption("One button for the next thing", "It sees what is missing. Press until everything is lit.")
place(ns.BigButton.holder, -450, -40, 3.3)
mark(ns.SmallButtons.extras[1], "Fear Ward", "On your target, or on you")
mark(ns.SmallButtons.extras[2], "Desperate Prayer", "Grey until it is ready again")
colors(-450)

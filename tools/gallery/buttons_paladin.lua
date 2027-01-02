-- class: PALADIN
-- The same picture as buttons.lua, for a paladin.
for _, id in ipairs({ 465, 19740, 19742, 20217, 21084, 20375, 1020, 633 }) do known[id] = true end
auras[465] = true
look("circle")
world("paladin", 0.3)
caption("One button for the next thing", "It sees what is missing. Press until everything is lit.")
place(ns.BigButton.holder, -450, -40, 3)
mark(ns.SmallButtons.extras[1], "Two Seals", "Left-click for one, right-click for another")
mark(ns.SmallButtons.extras[2], "Divine Shield", "Grey until it is ready again")
mark(ns.SmallButtons.extras[3], "Lay on Hands", "On yourself")
colors(-450)

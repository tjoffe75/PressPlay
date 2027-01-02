-- class: WARRIOR
-- The stances in each of the looks.
for _, id in ipairs({ 6673, 2457, 71, 2458 }) do known[id] = true end
auras[6673] = true
world("far", 0.33, 0.44)
caption("Your stances", "A small button for each, in every look. The ring shows the one you are in.")
ns.DB.ui.y = 0
local stance ns.Game.InForm = function(id) return id == stance end
stance = 2457 look("circle") refresh() local circle = ns.BigButton.holder another()
stance = 2458 look("bar") refresh() local bar = ns.BigButton.holder another()
stance = 71 look("free") refresh()
place(circle, -610, -10, 3) place(ns.BigButton.holder, 260, 130, 2) place(bar, 400, -205, 2)
local function point(x, y, title, line) text(36, x, y, title, BLUE) text(27, x, y - 48, line, SOFT) end
point(-560, -330, "Circle", "In Battle Stance") point(400, -15, "Free", "In Defensive Stance") point(400, -330, "Bar", "In Berserker Stance")

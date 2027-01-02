-- class: WARRIOR
-- The stances in each of the looks.
for _, id in ipairs({ 6673, 2457, 71, 2458 }) do known[id] = true end
auras[6673] = true
world("warrior", 0.1, 0.7)
caption("Your stances", "A small button for each, in every look. The ring shows the one you are in.")
ns.DB.ui.y = 0
local stance ns.Game.InForm = function(id) return id == stance end
stance = 2457 look("circle") refresh() local circle = ns.BigButton.holder another()
stance = 2458 look("bar") refresh() local bar = ns.BigButton.holder another()
stance = 71 look("free") refresh()
place(circle, -720, -10, 2.2) place(ns.BigButton.holder, -230, 130, 1.7) place(bar, -110, -190, 1.5)
local function point(x, y, title, line) text(36, x, y, title, BLUE) text(27, x, y - 48, line, SOFT) end
point(-680, -270, "Circle", "In Battle Stance") point(-110, -25, "Free", "In Defensive Stance") point(-110, -290, "Bar", "In Berserker Stance")

-- class: DRUID
-- The forms in each of the looks.
for _, list in ipairs({ ns.Class.needs, ns.Class.extras }) do for _, x in ipairs(list) do known[x.spells[1]] = true end end
auras[1126], auras[467] = true, true
world("druid", 0.1, 0.7)
caption("Your forms", "A small button for each, in every look. The ring shows the one you are in.")
ns.DB.ui.y = 0
local form ns.Game.InForm = function(id) return id == form end
form = 5487 look("circle") refresh() local circle = ns.BigButton.holder another()
form = 24858 look("bar") refresh() local bar = ns.BigButton.holder another()
form = 768 look("free") refresh()
place(circle, -740, -10, 2) place(ns.BigButton.holder, -330, 150, 1.5) place(bar, -130, -190, 1.35)
local function point(x, y, title, line) text(36, x, y, title, BLUE) text(27, x, y - 48, line, SOFT) end
point(-740, -270, "Circle", "In Bear Form") point(-130, 0, "Free", "In Cat Form") point(-130, -290, "Bar", "In Moonkin Form")

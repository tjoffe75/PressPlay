-- class: DRUID
-- The same picture as hero.lua, for a druid.
for _, list in ipairs({ ns.Class.needs, ns.Class.extras, ns.Class.holds }) do for _, x in ipairs(list) do known[x.spells[1]] = true end end
for _, x in ipairs(ns.Class.procs) do known[x.talent[1]] = true end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local clear, roots = ns.Alerts.Spot(ns.Class.procs[1], 1).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("druid")
caption("Less to remember, more time to play", "PressPlay for druids, in WoW: Forever.")
place(clear, -590, -60, 1.9)
place(roots, 40, 268, 1.7)
place(ns.BigButton.holder, 590, -75, 1.7)
local function point(x, title, line) text(38, x, -315, title, BLUE) text(27, x, -363, line, SOFT) end
point(-590, "See when to strike", "Clearcasting and Eclipse")
point(0, "See how long it holds", "Entangling Roots, Hibernate and Bash")
point(590, "Stay prepared", "Mark of the Wild, Thorns and your forms")

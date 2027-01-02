-- class: PRIEST
-- The same picture as hero.lua, for a priest: a proc, the shield round the priest and the button, side by side.
for _, need in ipairs(ns.Class.needs) do known[need.spells[1]] = true end
known[15473], known[14909], known[17] = nil, true, true
for _, need in ipairs(ns.Class.needs) do auras[need.spells[1]] = true end
local shield = ns.Class.reminders[1]
ns.DB.Proc(shield.key).gauge = "arcs"
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview()
local purpose = ns.Alerts.Spot(ns.Class.procs[1], 1).Example
local arcs = ns.ShieldGauge.Example(shield, "arcs")
PressPlaySettings:Hide()
world("priest")
caption("Less to remember, more time to play", "PressPlay for priests, in WoW: Forever.")
place(purpose, -590, -60, 1.9)
place(arcs, -32, -50, 2.2) -- the number stands below the feet
place(ns.BigButton.holder, 550, -75, 1.7)
local function point(x, title, line) text(38, x, -315, title, BLUE) text(27, x, -363, line, SOFT) end
point(-590, "See your procs", "The spell to press, and the time left")
point(-32, "See your shield", "How much it can still take")
point(550, "Stay prepared", "One button for the next thing to do")

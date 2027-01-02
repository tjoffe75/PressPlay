-- class: PALADIN
-- The same picture as hero.lua, for a paladin: a proc, the timer for Repentance and the button, side by side.
for _, id in ipairs({ 465, 19740, 19742, 20217, 21084, 20375, 1020, 633, 20066, 426065 }) do known[id] = true end
auras[465], auras[19740] = true, true
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local infusion, repentance = ns.Alerts.Spot(ns.Class.procs[2], 1).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("paladin")
caption("Less to remember, more time to play", "PressPlay for paladins, in WoW: Forever.")
place(infusion, -590, -60, 1.9)
place(repentance, -32, 150, 1.7)
place(ns.BigButton.holder, 550, -75, 1.7)
local function point(x, title, line) text(38, x, -315, title, BLUE) text(27, x, -363, line, SOFT) end
point(-590, "See your procs", "The spell to press, and the time left")
point(-32, "See how long it holds", "A timer for Repentance and Turn Undead")
point(550, "Stay prepared", "One button for the next thing to do")

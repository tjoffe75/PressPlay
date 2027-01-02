-- class: WARLOCK
-- The same picture as hero.lua, for a warlock: a proc, the timer for Fear and the button, side by side.
for _, id in ipairs({ 706, 688, 697, 6201, 2362, 6366, 693, 5782, 18094 }) do known[id] = true end
auras[706], pet, bags[5512], bags[5232], weapons[16], marks[16] = true, true, 1, 1, true, 8059
ns.Choices.Cast(688)
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local nightfall, fear = ns.Alerts.Spot(ns.Class.procs[1], 1).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("warlock")
caption("Less to remember, more time to play", "PressPlay for warlocks, in WoW: Forever.")
place(nightfall, -590, -60, 1.9)
place(fear, -70, 95, 1.7)
place(ns.BigButton.holder, 550, -75, 1.7)
local function point(x, title, line) text(38, x, -315, title, BLUE) text(27, x, -363, line, SOFT) end
point(-590, "See your procs", "The spell to press, and the time left")
point(-70, "See how long it holds", "A timer for Fear and Banish")
point(550, "Stay prepared", "One button for the next thing to do")

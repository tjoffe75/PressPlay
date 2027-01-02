-- class: WARRIOR
-- The same picture as hero.lua, for a warrior. Behind it is a land where nobody stands.
for _, id in ipairs({ 6673, 2457, 71, 2458, 7384, 5246 }) do known[id] = true end
ns.Game.InForm = function(id) return id == 2457 end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local overpower, fear = ns.Alerts.Spot(ns.Class.openings[1], 1).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("far", 0.33, 0.44)
caption("Less to remember, more time to play", "PressPlay for warriors, in WoW: Forever.")
place(overpower, -590, -60, 1.9)
place(fear, 0, 225, 1.7)
place(ns.BigButton.holder, 590, -75, 1.7)
local function point(x, title, line) text(38, x, -315, title, BLUE) text(27, x, -363, line, SOFT) end
point(-590, "See when to strike", "Overpower after a dodge")
point(0, "See how long it holds", "Intimidating Shout, and Disarm")
point(590, "Stay prepared", "Battle Shout and your stances")

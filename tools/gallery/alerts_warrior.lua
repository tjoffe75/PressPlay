-- class: WARRIOR
-- The same picture as alerts.lua, for a warrior.
for _, id in ipairs({ 7384, 5308, 871, 5246 }) do known[id] = true end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local function of(list, key) for _, item in ipairs(list) do if item.key == key then return item end end end
local overpower, execute = ns.Alerts.Spot(of(ns.Class.openings, "overpower"), 1).Example, ns.Alerts.Spot(of(ns.Class.openings, "execute"), 1).Example
local wall, fear = ns.Alerts.Spot(of(ns.Class.procs, "wall"), 3).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("warrior", 0.1, 0.7)
caption("See it when it counts", "Lights up in the fight, above your character.")
column(overpower, -740, "You can use it now", "Overpower", "after a dodge")
column(execute, -370, "Finish it", "Execute, when your", "target is nearly dead")
column(wall, 0, "How long it lasts", "Shield Wall, Last Stand,", "Recklessness and more")
timer(fear, "How long they run", "And Concussion Blow and Disarm")

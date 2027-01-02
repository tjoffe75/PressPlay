-- class: HUNTER
-- The same picture as alerts.lua, for a hunter.
for _, id in ipairs({ 883, 19552, 1495, 1499 }) do known[id] = true end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local quick, bite = ns.Alerts.Spot(ns.Class.procs[1], 1).Example, ns.Alerts.Spot(ns.Class.openings[1], 1).Example
local growl, trap = ns.Alerts.Spot(ns.Class.warnings[1], 2).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("hunter", 0.2, 0.66)
caption("See it when it counts", "Lights up in the fight, above your character.")
column(quick, -740, "You have a proc", "You shoot faster,", "and the time left")
column(bite, -370, "You can use it now", "Mongoose Bite", "after a dodge")
column(growl, 0, "With a group", "Your pet pulls", "the enemies to it", GOLD)
timer(trap, "How long the trap holds", "And Scare Beast and Wyvern Sting")

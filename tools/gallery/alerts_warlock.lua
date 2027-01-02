-- class: WARLOCK
-- The same picture as alerts.lua, for a warlock.
for _, id in ipairs({ 697, 6229, 18094, 5782 }) do known[id] = true end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local nightfall = ns.Alerts.Spot(ns.Class.procs[1], 1).Example
local ring = ns.ShieldGauge.Example(ns.Class.reminders[1], "ring", 2)
local torment, fear = ns.Alerts.Spot(ns.Class.warnings[1], 2).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("warlock", 0.22)
caption("See it when it counts", "Lights up in the fight, above your character.")
column(nightfall, -740, "You have a proc", "Shadow Bolt is instant,", "and the time left")
column(ring, -370, "Your shield holds", "What is left of Sacrifice", "or Shadow Ward")
column(torment, 0, "With a group", "Your demon pulls", "the enemies to it", GOLD)
timer(fear, "How long Fear holds", "And Banish")

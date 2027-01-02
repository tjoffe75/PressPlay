-- class: PRIEST
-- The same picture as alerts.lua, for a priest.
known[17], known[14909], known[9484] = true, true, true
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local shield, purpose = ns.Class.reminders[1], ns.Alerts.Spot(ns.Class.procs[1], 1).Example
local spot = ns.Alerts.Spot(shield, 2)
local ring = ns.ShieldGauge.Example(shield, "ring", 2)
ns.DB.Proc(shield.key).gauge = "off" ns.Alerts.Preview()
local missing, shackle = spot.Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("priest", 0.2)
caption("See it when it counts", "Lights up in the fight, above your character.")
column(purpose, -740, "You have a proc", "Holy Nova is free,", "and the time left")
column(ring, -370, "Your shield holds", "The ring empties", "as it takes damage")
column(missing, 0, "Your shield is gone", "When you can", "cast it again", GOLD)
timer(shackle, "How long Shackle Undead holds", "And Mind Control")

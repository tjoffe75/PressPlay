-- What lights up in a fight: a proc, the shield while it holds and when it is gone, and the time of Polymorph.
known[11426], known[400647], known[118] = true, true, true
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local barrier, fingers = ns.Class.reminders[1]
for _, proc in ipairs(ns.Class.procs) do if proc.key == "fingers" then fingers = ns.Alerts.Spot(proc, 1).Example end end
local spot = ns.Alerts.Spot(barrier, 2)
local ring = ns.ShieldGauge.Example(barrier, "ring", 2)
ns.DB.Proc(barrier.key).gauge = "off" ns.Alerts.Preview()
local missing, sheep = spot.Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("mage_right")
caption("See it when it counts", "Lights up in the fight, above your character.")
column(fingers, -740, "You have a proc", "Time left,", "and how many", BLUE)
column(ring, -370, "Your shield holds", "The ring empties", "as it takes damage", BLUE)
column(missing, 0, "Your shield is gone", "Time to cast", "it again", GOLD)
timer(sheep, "How long Polymorph holds", "Gone at once when the enemy wakes up")

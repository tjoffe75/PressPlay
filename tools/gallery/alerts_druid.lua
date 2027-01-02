-- class: DRUID
-- The same picture as alerts.lua, for a druid.
for _, x in ipairs(ns.Class.procs) do known[x.talent[1]] = true end for _, x in ipairs(ns.Class.holds) do known[x.spells[1]] = true end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local function spot(key, group) for _, item in ipairs(ns.Class.procs) do if item.key == key then return ns.Alerts.Spot(item, group).Example end end end
local clear, eclipse, bark, roots = spot("clearcasting", 1), spot("eclipse", 1), spot("barkskin", 3), ns.Holds.looks[1]
PressPlaySettings:Hide()
world("druid", 0.1, 0.7)
caption("See it when it counts", "Lights up in the fight, above your character.")
column(clear, -740, "The next one is free", "Clearcasting, and", "Nature's Swiftness")
column(eclipse, -370, "Use it now", "Eclipse, and how many", "times it still works")
column(bark, 0, "How long it lasts", "Barkskin, Tiger's Fury,", "Innervate and more")
timer(roots, "How long they hold", "And Hibernate and Bash")

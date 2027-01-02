-- class: PALADIN
-- The same picture as alerts.lua, for a paladin.
for _, id in ipairs({ 1310735, 426065, 20216, 20066 }) do known[id] = true end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local procs, repentance = {}, ns.Holds.looks[1]
for i, proc in ipairs(ns.Class.procs) do procs[i] = ns.Alerts.Spot(proc, 1).Example end
PressPlaySettings:Hide()
world("paladin", 0.3)
caption("See it when it counts", "Lights up in the fight, above your character.")
column(procs[1], -740, "Unsealed Wrath", "Change your Seal,", "and how many are stored")
column(procs[2], -370, "Infusion of Light", "The heal to press,", "and the time left")
column(procs[3], 0, "Divine Favor", "Lit until", "you use it")
timer(repentance, "How long Repentance holds", "And Turn Undead")

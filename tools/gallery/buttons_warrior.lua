-- class: WARRIOR
-- The same picture as buttons.lua, for a warrior.
for _, id in ipairs({ 6673, 2457, 71, 2458 }) do known[id] = true end
ns.Game.InForm = function(id) return id == 2457 end
look("circle")
world("far", 0.33, 0.44)
caption("Battle Shout, also in a fight", "The button tells you when the shout is over. Press it when you have the rage.")
place(ns.BigButton.holder, -180, -40, 3.3)
local function of(key) for _, b in ipairs(ns.SmallButtons.column) do if b.need.key == key then return b end end end
mark(of("battle"), "Battle Stance", "The ring: you are in it")
mark(of("defensive"), "Defensive Stance", "One click away")
mark(of("berserker"), "Berserker Stance", "Also in a fight")
colors(-20)

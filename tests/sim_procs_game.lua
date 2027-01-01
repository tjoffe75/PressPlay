-- The game's own frame shows real buffs with our pictures. What it shows is secret, as in a real fight, so
-- look at the picture: Clearcasting, Arcane Blast with 3 and Heating Up with 2, each with its time. Missile Barrage
-- has a place but is not there. The time has one decimal.
for _, id in ipairs({ 1459, 11213, 400588, 400624, 400574 }) do known[id] = true end
auras[1459] = true ns.Button.Dress()
A_Admin.AddBuff(12536, "Clearcasting", 136170, 15, 1)
A_Admin.AddBuff(400625, "Heating Up", 135812, 20, 2)
A_Admin.AddDebuff(400573, "Arcane Blast", 135735, 18, 3)
local c = ns.Procs.containers[1]
c:SetAuraSlotFilterString("blast", "HARMFUL") -- the simulator says that somebody else has put it there
c:UpdateAllAuras()
check("the frames are made", #ns.Procs.looks[1], 6)
report()

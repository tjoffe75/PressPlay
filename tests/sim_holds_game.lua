-- The game's own frame shows our bar. The simulator can only put effects on the player, so the frame for the
-- target is made to look at the player. All else is as in the game. The picture shows the result.
local H = ns.Holds
known[118], auras[1459], auras[168] = true, true, true
ns.BigButton.Dress()
check("the frames are made", #H.slots, 42)
A_Admin.AddBuff(12825, "Polymorph", 136071, 40, 1)
local c = H.containers.target
c:SetAuraSlotFilterString("polymorph", "HELPFUL") c:SetUnit("player") c:UpdateAllAuras()

report()

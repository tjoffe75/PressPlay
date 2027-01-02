-- The game's own row shows real buffs with our pictures, without gaps. Where they end up is secret, as in a real fight,
-- so the test sees what we ask of the game, and the picture shows the rest: Clearcasting, Arcane Blast with 3, Heating
-- Up with 2, and last the missing Ice Barrier, together in the middle. Missile Barrage is not there, and leaves no hole.
for _, id in ipairs({ 1459, 11213, 400588, 400624, 400574, 11426 }) do known[id] = true end
local L, P, DB = ns.Alerts, ns.Procs, ns.DB
auras[1459] = true local barrier = ns.Class.reminders[1] L.Put(barrier, 1) L.Take(barrier, 2) ns.BigButton.Dress()
local c, asked, number = P.containers[1], {}, {}
for i, proc in ipairs(ns.Class.procs) do number[proc.key] = i end
local set = c.SetAuraGroupLayout c.SetAuraGroupLayout = function(s, key, o) asked[key] = o.layoutIndex .. ": " .. o.elementWidth .. "x" .. o.elementHeight return set(s, key, o) end
local function point(f) local _, to, edge, x, y = f:GetPoint() return edge .. " " .. math.floor(x + 0.5) .. " " .. math.floor(y + 0.5), to end
check("it flows from side to side", c:GetFlowLayoutAxis(), AnchorUtil.FlowLayoutAxis.Horizontal)
local where, to = point(c) check("half a room to the left, for the reminder", where, "CENTER -56 0") check("of the middle of the group", to, L.Place(1))
where, to = point(L.End(barrier, 1)) check("the reminder is at its end", where, "RIGHT 56 0") check("and follows it", to, c)
-- Under each other.
DB.class.columns[1] = true ns.BigButton.Dress()
check("downwards", c:GetFlowLayoutAxis(), AnchorUtil.FlowLayoutAxis.Vertical) check("up, for the reminder", point(c), "CENTER 0 56") check("the reminder is below", point(L.End(barrier, 1)), "BOTTOM 0 -56")
DB.class.columns[1] = nil
-- The size of the group and of one of them: the small one has less room, but stands in line with the others.
DB.class.groupSizes[1] = 1.5 DB.Proc("clearcasting").size = 0.8 ns.BigButton.Dress()
check("more room", asked.heating, number.heating .. ": 168x168") check("less room, as high", asked.clearcasting, number.clearcasting .. ": " .. 112 * 1.5 * 0.8 .. "x168")
DB.class.groupSizes[1] = nil DB.Proc("clearcasting").size = 1
-- Without the reminder, and with nothing but it.
DB.Proc("barrier").off = true ns.BigButton.Dress() check("without it: in the middle", point(c), "CENTER 0 0") DB.Proc("barrier").off = nil
for _, proc in ipairs(ns.Class.procs) do DB.Proc(proc.key).off = true end ns.BigButton.Dress()
where, to = point(L.End(barrier, 1)) check("alone: in the middle", where, "CENTER 0 0") check("of the group", to, L.Place(1)) check("the row is off", c:IsEnabled(), false)
for _, proc in ipairs(ns.Class.procs) do DB.Proc(proc.key).off = nil end ns.BigButton.Dress()
-- For the picture: a fight without a shield.
ns.Game.Shield = function() return 0 end ns.Game.Cooling = function() return nil end
A_Admin.AddBuff(12536, "Clearcasting", 136170, 15, 1)
A_Admin.AddBuff(400625, "Heating Up", 135812, 20, 2)
A_Admin.AddDebuff(400573, "Arcane Blast", 135735, 18, 3)
c:SetAuraGroupFilterString("blast", "HARMFUL") -- the simulator says that somebody else has put it there
c:UpdateAllAuras() ns.BigButton.EnterCombat() ns.Reminders.Update()
report()

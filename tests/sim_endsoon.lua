-- A buff of your own is cast again five minutes before it ends, and the button finds out by itself.
local N, B = ns.Needs, ns.BigButton
local now, left = 1000, {} -- seconds left of each buff
GetTime = function() return now end
local function aura(left_, long, from) return { expirationTime = now + left_, duration = long, sourceUnit = from or "player" } end
check("half an hour: five minutes before", ns.Game.Renew(aura(400, 1800)), 100) check("now", ns.Game.Renew(aura(300, 1800)), 0)
check("a short one: not half of its time", ns.Game.Renew(aura(60, 120)), 40) check("one without an end", ns.Game.Renew(aura(0, 0)), nil)
check("somebody else cast it: left alone", ns.Game.Renew(aura(10, 1800, "party1")), nil) check("no buff", ns.Game.Renew(nil), nil)
ns.Game.HasAura = function(id) if not left[id] then return auras[id] == true end return left[id] > 0, ns.Game.Renew(aura(left[id], 1800)) end
local timers = {} C_Timer.NewTimer = function(s, fn) local t = { s = s, fn = fn } t.Cancel = function() t.off = true end timers[#timers + 1] = t return t end
local function waiting() local n, last = 0, nil for _, t in ipairs(timers) do if not t.off and not t.done then n, last = n + 1, t end end return n, last end
bags[2288], bags[1113], bags[5514] = 20, 20, 1
left[1460], left[6117] = 1000, 1800 refresh()
check("all is well", B.label, "Ready") local n, t = waiting() check("one timer", n, 1) check("for the first one that ends", t.s, 700.5)
refresh() refresh() check("still one", #timers, 1)
left[1460], t.done = 299, true t.fn()
check("it lights up by itself", B.label, "Arcane Intellect") check("and casts it", armed(), 1460)
check("it says why", B.looks.circle.frame.Note:GetText(), "Ends soon")
bags[1113] = nil refresh() check("what is missing comes first", B.label, "Food") bags[1113] = 20
left[1460] = 1800 refresh() check("cast again: done", B.label, "Ready")
left[6117] = 100 refresh() check("armor too", B.label, "Armor") left[6117] = 1800 refresh()
-- In a group: one whose buff ends soon is next, as if it were missing.
IsInGroup = function() return true end
group = { { unit = "party1", name = "Thrynn", class = "PRIEST", level = 20, has = {} } }
local AI = C_Spell.GetSpellName(1459) local theirs = 1000
ns.Game.UnitHas = function(_, name) if name ~= AI then return false end return true, ns.Game.Renew(aura(theirs, 1800)) end
refresh() check("a friend has it", B.label, "Ready") theirs = 200 refresh() check("a friend's ends soon", B.action:GetAttribute("unit1"), "party1")
theirs = 1000 left[1460] = 100 ns.DB.ui.look = "bar" B.Dress()
check("the bar says it too", B.looks.bar.frame.Action.Over:GetText(), "Ends soon")
report()

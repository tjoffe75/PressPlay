-- class: WARLOCK
-- What costs something that no vendor sells is not asked for without it, but it is still shown as missing.
local N, B = ns.Needs, ns.BigButton
local a = B.action
known = { [687] = true, [697] = true, [6201] = true } auras[687] = true refresh()
check("nothing to pay with: nothing to click", a:GetAttribute("type1"), nil)
check("it says what is missing", B.label, "Demon") check("and why", B.looks.circle.frame.Note:GetText(), "Needs a Soul Shard")
local states = N.Read(ns.Class.needs)
check("still missing", states[2].met, false) check("the next one too", states[3].met, false)
auras[687] = nil refresh() check("what can be done comes first", armed(), 687) auras[687] = true
bags[6265] = 1 refresh() check("with one: asked for", armed(), 697) check("as always", B.looks.circle.frame.Note:GetText(), "Press to cast")
bags[6265] = nil known[688] = true ns.DB.char.choice.pet = "imp" refresh() check("the free one needs none", armed(), 688)
ns.DB.char.choice.pet = "void" usable[697] = true refresh() check("the game says it can be cast: then it can", armed(), 697) usable = {}
ns.DB.ui.look = "bar" B.Dress() check("the bar: nothing to click", a:GetAttribute("type1"), nil)
local over = B.looks.bar.frame.Action.Over check("the bar says it", over:GetText(), "No Soul Shard")
check("and it fits " .. over:GetUnboundedStringWidth() .. " in " .. over:GetWidth(), over:GetUnboundedStringWidth() <= over:GetWidth() + 0.5, true)
check("the tip has all of it", B.tip, "Demon\nNeeds a Soul Shard")
report()

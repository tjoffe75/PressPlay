-- class: WARLOCK
-- A pet: the last one called is called again, and an effect that it would take away counts as one.
local DB, N = ns.DB, ns.Needs
known = { [688] = true, [697] = true, [712] = true, [19028] = true } bags[6265] = 5 refresh()
check("from the start: the first one", armed(), 688)
ns.Choices.Cast(697) refresh() check("called another: that one from now on", armed(), 697) check("saved for the character", DB.char.choice.pet, "void")
ns.Choices.Cast(686) ns.Choices.Cast(nil) refresh() check("any other spell changes nothing", armed(), 697)
known[697] = nil refresh() check("no longer known: the first one", armed(), 688) known[697] = true
auras[18790] = true refresh() check("given up for an effect: not called", armed(), nil)
check("what needs a pet is not asked for without one", #N.Read(ns.Class.needs), 1)
auras[18790] = nil pet = true refresh() check("with a pet: what needs one", armed(), 19028)
auras[25228] = true refresh() check("the buff has another number", armed(), nil)
pet = false riding = true refresh() check("not while riding", armed(), nil) riding = false refresh() check("and after it", armed(), 697)
local taxi, mounted = UnitOnTaxi, IsMounted UnitOnTaxi = function() return true end IsMounted = function() return false end
check("on a flight it is as on a mount", realMounted(), true) UnitOnTaxi = function() return false end check("and not after it", realMounted(), false) UnitOnTaxi, IsMounted = taxi, mounted
local events = {} for _, e in ipairs(N.kinds.pet.events) do events[e] = true end check("it looks again when a flight is over", events.PLAYER_CONTROL_GAINED, true)
report()

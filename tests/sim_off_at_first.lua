-- A need that is off from the start, for what only some players want.
local N, DB, B = ns.Needs, ns.DB, ns.BigButton
local need = ns.Class.needs[1] need.offAtFirst = true
known = { [1459] = true } refresh()
check("off from the start", DB.IsOff(need), true) check("the button does not ask for it", armed(), nil)
check("nothing is saved for that", DB.class.off[need.key], nil)
DB.Turn(need) refresh() check("turned on: asked for", armed(), 1459) check("that is saved", DB.class.off[need.key], false)
DB.Turn(need) refresh() check("turned off again", armed(), nil) check("as from the start: nothing saved", DB.class.off[need.key], nil)
need.offAtFirst = nil
check("any other is on from the start", DB.IsOff(need), false) DB.Turn(need) check("turned off: saved as before", DB.class.off[need.key], true)
DB.Turn(need) check("on again: nothing saved", DB.class.off[need.key], nil) report()

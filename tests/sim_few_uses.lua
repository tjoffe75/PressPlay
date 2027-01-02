-- class: PRIEST
-- A buff that is used up bit by bit, such as Inner Fire: cast again when little is left, after all that is missing.
local N, B = ns.Needs, ns.BigButton
check("the number of a buff", ns.Game.Uses({ applications = 7 }), 7) check("or its charges", ns.Game.Uses({ applications = 0, charges = 4 }), 4) check("one without", ns.Game.Uses({ applications = 0 }), nil) check("no buff", ns.Game.Uses(nil), nil)
known = { [1243] = true, [588] = true } auras[1243] = true local uses = 20
ns.Game.HasAura = function(id) if id == 588 and uses then return true, 500, uses end return auras[id] == true end
refresh() check("full: ready", B.label, "Ready") uses = 6 refresh() check("six left: still", B.label, "Ready")
uses = 5 refresh() check("five left: cast again", armed(), 588) check("it says how many", B.looks.circle.frame.Note:GetText(), "5 left")
auras[1243] = nil refresh() check("what is missing comes first", armed(), 1243) auras[1243] = true uses = nil
ns.Game.HasAura = function(id) return id == 588 or auras[id] == true end refresh() check("the game does not tell how many: left alone", B.label, "Ready")
known[2652] = true refresh() check("Touch of Weakness is not asked for", B.label, "Ready") for _, n in ipairs(ns.Class.needs) do if n.key == "touch" then ns.DB.Turn(n) end end
refresh() check("turned on: it is", armed(), 2652) ns.Settings.Toggle()
report()

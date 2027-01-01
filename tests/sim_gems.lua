-- Which mana gems are made, from the first one learned to the last.
local AGATE, JADE, CITRINE, RUBY = 759, 3552, 10053, 10054
local gem = ns.Class.needs[5]
auras[1459], auras[168] = true, true bags[2288], bags[1113] = 20, 20
known[AGATE] = nil refresh()
check("no gem learned: ready without one", armed(), nil)
check("no gem learned: no part in the ring", #ns.Needs.Read(ns.Class.needs, {}), 4)
known[AGATE] = true refresh()
check("first gem learned", armed(), AGATE)
check("its name is shown", ns.Button.label, "Agate")
bags[5514] = 1 refresh()
check("agate made", armed(), nil)
known[JADE] = true refresh()
check("best follows the level", armed(), JADE)
ns.Settings.Toggle()
ns.Needs.Pick(gem, AGATE) refresh()
check("only agate picked: ready", armed(), nil)
ns.Needs.Pick(gem, JADE) ns.Needs.Pick(gem, RUBY) refresh()
check("agate and jade: jade is missing", armed(), JADE)
check("ruby is not learned, so 1 of 2", select(2, ns.Needs.Read(ns.Class.needs, {})).progress, "1 / 2")
known[CITRINE], known[RUBY] = true, true refresh()
check("ruby learned: made first", armed(), RUBY)
bags[8008] = 1 refresh()
check("then jade", armed(), JADE)
bags[5513] = 1 refresh()
check("citrine was not picked: ready", armed(), nil)
ns.Needs.Pick(gem) refresh()
check("back to best", ns.DB.char.picks.gem, nil)
check("best is ruby", ns.Needs.Picked(gem)[1], 4)
ns.Needs.Pick(gem, JADE) ns.Needs.Pick(gem, JADE)
check("the last pick taken away: best again", ns.DB.char.picks.gem, nil)
-- The tiles: 5 needs first, then Best, Agate, Jade, Citrine, Ruby.
known[RUBY] = nil
local tiles = {}
for _, t in ipairs({ ns.Settings.frame:GetChildren() }) do if t.Label then tiles[t.Label:GetText()] = t end end
ns.Settings.Refresh()
check("ruby tile is locked", tiles.Ruby:IsEnabled(), false)
check("citrine tile is open", tiles.Citrine:IsEnabled(), true)
tiles.Citrine:Click()
check("a click picks", ns.DB.char.picks.gem[CITRINE], true)
check("and the button follows", armed(), CITRINE)
tiles.Best:Click()
check("Best clears the picks", ns.DB.char.picks.gem, nil)
local first
for _, c in ipairs({ ns.Settings.frame:GetChildren() }) do if c.text == "Use first" then first = c end end
first.Buttons[2]:Click() check("the switch: weakest", ns.DB.class.weakest.gem, true)
first.Buttons[1]:Click() check("the switch: strongest", ns.DB.class.weakest.gem, nil)
tiles.Gem:Click()
check("gems off: the row is locked", tiles.Citrine:IsEnabled(), false)
check("gems off: nothing to cast", armed(), nil)
tiles.Gem:Click()
PressPlayCharDB = { picks = { gem = "rubbish" } } ns.DB.Load()
check("bad saved picks are replaced", ns.DB.char.picks.gem, nil)
report()

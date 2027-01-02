-- Which mana gems are made, from the first one learned to the last.
local AGATE, JADE, CITRINE, RUBY = 759, 3552, 10053, 10054
local gem = ns.Class.needs[5]
auras[1459], auras[168] = true, true bags[2288], bags[1113] = 20, 20
known[AGATE] = nil refresh()
check("no gem learned: ready without one", armed(), nil)
check("no gem learned: no part in the ring", #ns.Needs.Read(ns.Class.needs), 4)
known[AGATE] = true refresh()
check("first gem learned", armed(), AGATE)
check("its name is shown", ns.BigButton.label, "Mana Agate")
bags[5514] = 1 refresh()
check("agate made", armed(), nil)
known[JADE] = true refresh()
check("best follows the level", armed(), JADE)
ns.Settings.Toggle()
local function picked() return table.concat(ns.Needs.Picked(gem), " ") end
local function pick(rank) ns.Needs.Pick(gem, rank) refresh() end
check("from the start: the best one", picked(), "2")
pick(1)
check("best and agate: jade is missing", armed(), JADE)
check("best and agate: 1 of 2", select(2, ns.Needs.Read(ns.Class.needs)).progress, "1 / 2")
known[CITRINE] = true
check("the best one moves up, agate stays", picked(), "3 1")
known[CITRINE] = nil
pick(2)
check("only agate picked: ready", armed(), nil)
known[CITRINE], known[RUBY] = true, true
check("only agate: a new gem is not added", picked(), "1")
pick(4) pick(2)
check("ruby is made first", armed(), RUBY)
bags[8008] = 1 refresh()
check("then jade", armed(), JADE)
bags[5513] = 1 refresh()
check("citrine was not picked: ready", armed(), nil)
pick(3)
check("all four", picked(), "4 3 2 1")
pick(1) pick(2)
check("best and second best", picked(), "4 3")
pick(3)
check("only the best: nothing is saved", ns.DB.char.picks.gem, nil)
pick(4)
check("the last one cannot be taken away", picked(), "4")
-- Picks saved by the first version: only spells.
ns.DB.char.picks.gem = { [RUBY] = true, [AGATE] = true }
check("old picks still count", picked(), "4 1")
pick(4)
check("and can be taken away", picked(), "1")
ns.DB.char.picks.gem = nil
-- The tiles: 5 needs first, then Agate, Jade, Citrine, Ruby.
known[RUBY] = nil refresh()
local tiles = {}
for _, t in ipairs(settingsParts()) do if (t.Label or t.SetOn) and not t.hides and t:IsVisible() then tiles[t.Label and t.Label:GetText() or t.text] = t end end
ns.Settings.Refresh()
check("no tile called Best", tiles.Best, nil)
check("the strongest is first, then falling", tiles.Ruby:GetLeft() < tiles.Citrine:GetLeft()
  and tiles.Citrine:GetLeft() < tiles.Jade:GetLeft() and tiles.Jade:GetLeft() < tiles.Agate:GetLeft(), true)
check("ruby tile is locked", tiles.Ruby:IsEnabled(), false)
check("citrine tile is open", tiles.Citrine:IsEnabled(), true)
tiles.Jade:Click()
check("a click picks: best and second best", picked(), "3 2")
check("and the button follows", armed(), CITRINE)
tiles.Citrine:Click()
check("best off: the other stays", picked(), "2")
tiles.Citrine:Click() tiles.Jade:Click()
check("back to only the best", ns.DB.char.picks.gem, nil)
local first
for _, c in ipairs(settingsParts()) do if c.text == "Use first" then first = c end end
first.Buttons[2]:Click() check("the switch: weakest", ns.DB.class.weakest.gem, true)
first.Buttons[1]:Click() check("the switch: strongest", ns.DB.class.weakest.gem, nil)
tiles.Gem:Click()
check("gems off: the row is locked", tiles.Citrine:IsEnabled(), false)
check("gems off: nothing to cast", armed(), nil)
tiles.Gem:Click()
PressPlayCharDB = { picks = { gem = "rubbish" } } ns.DB.Load()
check("bad saved picks are replaced", ns.DB.char.picks.gem, nil)
report()

check("first is Intellect, highest rank", armed(), 1460)
check("buff is cast on yourself", ns.BigButton.action:GetAttribute("unit1"), "player")
auras[1459] = true refresh()
check("then armor, mage armor first", armed(), 6117)
known[22782] = true refresh() check("in the highest rank", armed(), 22782)
known[6117], known[22782] = nil, nil refresh()
check("no mage armor yet: frost armor", armed(), 168)
known[7300] = true refresh() check("frost armor in the highest rank", armed(), 7300)
known[168], known[7300] = nil, nil refresh() check("only ice armor: that one", armed(), 7302)
known[168], known[6117], known[7320] = true, true, true
ns.DB.char.choice.armor = "ice" refresh() check("ice picked, in the highest rank", armed(), 7320)
known[7302], known[7320] = nil, nil refresh() check("picked but not learned: the first one", armed(), 6117)
known[7302] = true ns.DB.char.choice.armor = "frost" refresh() check("frost picked", armed(), 168)
ns.DB.char.choice.armor = nil refresh() check("the first one again", armed(), 6117)
auras[7302] = true refresh() check("ice armor on: counts too", armed(), 5505) auras[7302] = nil
auras[6117] = true refresh()
check("any armor counts, then water", armed(), 5505)
check("water has no unit", ns.BigButton.action:GetAttribute("unit1"), nil)
bags[2288] = 19 refresh()
check("19 of 20 water can wait: food first", armed(), 597)
bags[1113] = 19 refresh()
check("19 of both can wait: the gem first", armed(), 759)
bags[5514] = 1 refresh()
check("then the rest of the water", armed(), 5505)
bags[2288] = 9 bags[1113] = 10 refresh() check("less than half goes before half", armed(), 5505)
bags[2288] = 10 bags[1113] = 9 refresh() check("the same for food", armed(), 597)
auras[6117] = nil refresh() check("a missing armor goes before filling up", armed(), 6117) auras[6117] = true
bags[1113], bags[5514] = nil, nil
bags[2288] = 20 refresh()
check("then food", armed(), 597)
ns.DB.class.off.food = true refresh()
check("food off: gem", armed(), 759)
ns.DB.class.off.food = nil
bags[1113], bags[5514] = 20, 1 refresh()
check("ready: nothing to cast", armed(), nil)
check("ready: label", ns.BigButton.label, "Ready")
bags[2288] = 3 refresh()
ns.BigButton.EnterCombat()
check("combat: harmless", armed(), nil)
refresh()
check("combat: stays harmless", armed(), nil)
ns.BigButton.LeaveCombat()
check("after combat: water again", armed(), 5505)
-- It says so at 5 or less, and then until there is as much as the player wants.
local function water(n) bags[2288] = n refresh() return armed() end
check("full", water(20), nil) check("19: nothing to say", water(19), nil) check("6: nothing to say", water(6), nil)
check("5: make more", water(5), 5505) check("and go on", water(12), 5505) check("until it is full", water(20), nil) check("19 again: nothing", water(19), nil)
ns.DB.class.amounts.water = 3 check("wants only 3: has them", water(3), nil) check("2 of 3: make more", water(2), 5505) check("3 of 3", water(3), nil) ns.DB.class.amounts.water = nil
water(3)
known = {} refresh()
check("nothing learned: nothing to cast", armed(), nil)
check("the first name of the circle still works", ns.DB.Clean({ look = "ring" }).look, "circle") check("and the bar stays", ns.DB.Clean({ look = "bar" }).look, "bar")
check("bad saved data is replaced", ns.DB.Clean({ look = 7, scale = "x", x = 0/0, off = 1, amount = 3 }).look, "circle")
check("default amount", ns.DB.Clean("rubbish").amount, 20)
check("an old choice counts for both", ns.DB.Clean({ amount = 40 }).amount, 40)
for id in pairs({ [1459] = 1, [168] = 1, [5505] = 1, [597] = 1 }) do known[id] = true end
bags = {} ns.DB.class.amounts = { water = 40, food = 400 } refresh()
local states = ns.Needs.Read(ns.Class.needs)
check("water has its own amount", states[3].progress, "0 / 40")
check("food has its own amount", states[4].progress, "0 / 400")
ns.DB.class.amounts = { water = 7.5 }
check("a strange amount becomes the default", ns.DB.Amount("water"), 20)
local free = true
for k, v in pairs(_G) do
  if type(k) == "string" and k:find("^SLASH_") and type(v) == "string" and not k:find("^SLASH_PRESSPLAY") then
    if v:lower() == "/pressplay" or v:lower() == "/pp" then free = false end
  end
end
check("the commands are free", free, true)
for _, look in ipairs({ "bar", "circle" }) do
  ns.DB.ui.look = look ns.BigButton.Dress()
  check(look .. " is shown", ns.BigButton.looks[look].frame:IsShown(), true)
end
check("the other look is hidden", ns.BigButton.looks.bar.frame:IsShown(), false)
-- Another armor is picked while one is on: it is cast at once, and not when the old one is gone.
do
  local was, aura = known, auras
  known, auras = {}, {}
  for _, id in ipairs({ 1459, 6117, 168, 7302 }) do known[id] = true end
  auras[1459], auras[6117] = true, true
  local function met() for _, s in ipairs(ns.Needs.Read(ns.Class.needs)) do if s.key == "armor" then return s.met end end end
  check("mage armor on: done", met(), true)
  ns.DB.char.choice.armor = "ice" refresh() check("ice picked: not done", met(), false) check("ice picked: it is next", armed(), 7302)
  auras[6117], auras[7302] = nil, true refresh() check("ice on: done", met(), true)
  ns.DB.char.choice.armor = "mage" refresh() check("back to mage: it is next", armed(), 6117)
  ns.DB.char.choice.armor = nil refresh() check("nothing picked: any armor will do", met(), true)
  known, auras = was, aura refresh()
end
do -- The light edge of the game's pictures is left out of every round icon.
  local icon = ns.Style.Icon(UIParent, 20)
  icon:Set(nil, 168)
  local left, top = icon:GetTexCoord()
  check("round icons: no light edge", left > 0.05 and top > 0.05, true)
end
report()

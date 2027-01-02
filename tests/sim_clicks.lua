-- What the left and the right mouse button do.
local function does(b, mouse) return b:GetAttribute("type" .. mouse), b:GetAttribute("spell" .. mouse) or b:GetAttribute("item" .. mouse) end
local function click(what, b, mouse, kind, id)
  local k, v = does(b, mouse)
  check(what .. " kind", k, kind) check(what, v, id)
end
bags[5350], bags[1113] = 4, 7 refresh()
local water, food = ns.SmallButtons.list[1], ns.SmallButtons.list[2]
click("water right: conjure", water, 2, "spell", 5505)
click("water left: drink, also a lower rank", water, 1, "item", "item:5350")
click("food right: conjure", food, 2, "spell", 597)
click("food left: eat", food, 1, "item", "item:1113")
bags[2288] = 2 refresh()
click("the best water first", water, 1, "item", "item:2288")
bags[2288], bags[5350] = nil, nil refresh()
click("no water: nothing to drink", water, 1, nil, nil)
local gem = ns.SmallButtons.list[3]
local ALL = "/use item:8008\n/use item:8007\n/use item:5513\n/use item:5514"
local function uses() return gem:GetAttribute("type1") == "macro" and gem:GetAttribute("macrotext1") end
check("gem left: every rank, the strongest first", uses(), ALL)
click("gem right: conjure", gem, 2, "spell", 759)
known[3552] = true bags[5514], bags[5513] = 1, 1 refresh()
local ring = ns.BigButton.looks.circle.frame.Buttons[3]
local AGATE, JADE = C_Item.GetItemIconByID(5514), C_Item.GetItemIconByID(5513)
check("the two gems look different", AGATE ~= nil and JADE ~= nil and AGATE ~= JADE, true)
check("the icon is the best gem", ring.Icon:GetTexture(), JADE)
ns.DB.class.weakest.gem = true refresh()
check("weakest first: the icon is agate", ring.Icon:GetTexture(), AGATE)
check("weakest first: the click", uses(), "/use item:5514\n/use item:5513\n/use item:8007\n/use item:8008")
check("weakest first: the key too", PressPlayKey_gem_use:GetAttribute("macrotext1"), uses())
check("weakest first: still makes the strongest", ns.Needs.Maker(gem.need), 3552)
check("water is not changed by it", ns.Needs.User(water.need), "item")
bags[5514] = nil ns.BigButton.EnterCombat() refresh()
check("agate used in combat: jade is next", ring.Icon:GetTexture(), JADE)
ns.BigButton.LeaveCombat() bags[5514] = 1 ns.DB.class.weakest.gem = nil refresh()
check("strongest first again", uses(), ALL)
ns.BigButton.EnterCombat()
check("in combat the gem button is not dimmed", ring:IsIgnoringParentAlpha(), true)
check("but the water button is", ns.BigButton.looks.circle.frame.Buttons[1]:IsIgnoringParentAlpha(), false)
bags[5513] = nil refresh()
check("jade used in combat: the icon is agate", ring.Icon:GetTexture(), AGATE)
check("and the number", ring.Count:GetText(), "1")
check("the click is the same", uses(), ALL)
local Count = ns.Game.Count
ns.Game.Count = function() return 0, true end refresh()
check("hidden by the game: the icon stays", ring.Icon:GetTexture(), AGATE)
ns.Game.Count = Count
bags[5514] = nil refresh()
check("both used: grey", ring.Icon:IsDesaturated(), true)
ns.BigButton.LeaveCombat() bags[5514], bags[5513] = 1, 1 refresh()
check("the number of gems", gem.count, 2)
ns.Needs.Pick(gem.need, 1) bags[5514] = nil refresh()
click("gem right: the picked one that is missing", gem, 2, "spell", 759)
ns.DB.char.picks.gem = nil bags[5513] = nil
known[759], known[3552] = nil, nil refresh()
check("no gem learned: no gem button", gem:IsShown(), false)
check("three small buttons in an arc are not much taller than the ring", ns.BigButton.holder:GetHeight() <= 150, true)
known[759] = true refresh()
check("first gem learned: the button comes", gem:IsShown(), true)
check("the cover for dragging lies over all of them", gem:GetBottom() >= ns.BigButton.holder:GetBottom() - 1, true)
check("right-click on the big button casts nothing", ns.BigButton.action:GetAttribute("type2"), nil)
ns.Travel.Toggle()
local t = ns.Travel.frame.Tiles
click("city left: teleport", t[1], 1, "spell", 3561)
click("city right: portal", t[1], 2, "spell", 10059)
click("portal not learned: nothing", t[2], 2, nil, nil)
check("a city of the other side is hidden", t[4]:IsShown(), false)
ns.Travel.Toggle()
check("the old choices for right-click are forgotten", ns.DB.Clean({ classes = { MAGE = { noRight = { make = true, portal = true } } } }).classes.MAGE.noRight, nil)
bags[2288] = 5 refresh()
local wide = ns.BigButton.holder:GetWidth()
for _, b in ipairs(ns.SmallButtons.column) do ns.DB.class.hidden[b.need.key] = true end ns.DB.ui.hide.travel = true ns.BigButton.Dress()
check("water button hidden", water:IsShown(), false)
check("Travel button hidden", ns.BigButton.side:IsShown(), false)
check("only the ring is left", ns.BigButton.holder:GetWidth(), 84)
ns.DB.ui.hide, ns.DB.class.hidden = {}, {} ns.BigButton.Dress()
check("everything is back", ns.BigButton.holder:GetWidth(), wide)
ns.DB.ui.look = "bar" ns.BigButton.Dress()
check("bar: water can be clicked", water:IsShown(), true)
check("bar: it lies on the third cell", select(2, water:GetPoint(1)), ns.BigButton.looks.bar.frame.Cells[3])
local cells, casts = ns.BigButton.looks.bar.frame.Cells, ns.SmallButtons.casts
click("bar: intellect right", casts[1], 2, "spell", 1460)
check("bar: on yourself", casts[1]:GetAttribute("unit2"), "player")
local text = casts[1]:GetAttribute("macrotext1")
check("bar: intellect left is a macro", casts[1]:GetAttribute("type1"), "macro")
check("bar: with the spell's name", text, "/cast [@target,help,nodead][@player] " .. C_Spell.GetSpellName(1460))
local function goal() return select(2, SecureCmdOptionParse(text:sub(7))) end
check("nobody as target: yourself", goal(), "player")
-- The simulator does not take a target here, so the same rule is asked about a friend in the group.
text = text:gsub("@target", "@party1") check("a friend: the friend", goal(), "party1")
check("armor goes to yourself", casts[2]:GetAttribute("unit1"), "player")
click("bar: armor right", casts[2], 2, "spell", 6117)
click("bar: armor is cast", casts[2], 1, "spell", 6117)
ns.DB.char.choice.armor = "ice" refresh() click("bar: armor, the picked kind", casts[2], 1, "spell", 7302) ns.DB.char.choice.armor = nil refresh()
for i = 1, 5 do
  local over
  for _, list in ipairs({ casts, ns.SmallButtons.list }) do
    for _, b in ipairs(list) do if b:IsVisible() and select(2, b:GetPoint(1)) == cells[i] then over = b end end
  end
  check("bar: cell " .. i .. " can be clicked", over ~= nil and over:IsMouseEnabled(), true)
end
ns.DB.ui.look = "circle" ns.BigButton.Dress()
check("ring: no buff buttons", casts[1]:IsShown() or casts[2]:IsShown(), false)
ns.DB.ui.look = "bar" ns.BigButton.Dress()
local cell = ns.BigButton.looks.bar.frame.Cells[5]
bags[5513], bags[5514], known[3552] = nil, 1, true refresh()
check("bar: the icon is the gem in the bags, not the one to make", cell.Icon:GetTexture(), AGATE)
ns.DB.class.off.armor = true refresh()
check("bar: it follows when armor is off", select(2, water:GetPoint(1)), ns.BigButton.looks.bar.frame.Cells[2])
report()

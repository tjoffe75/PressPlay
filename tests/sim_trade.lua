-- The small buttons while a trade window is open, and the runes in Travel.
for _, id in ipairs({ 5506, 990, 3552 }) do known[id] = true end
bags[5350], bags[2288], bags[2136], bags[1113] = 4, 30, 20, 5 refresh()
local water, food, gem = ns.Quick.list[1], ns.Quick.list[2], ns.Quick.list[3]
local function does(b, mouse) return tostring(b:GetAttribute("type" .. mouse)) .. " " .. tostring(b:GetAttribute("spell" .. mouse) or b:GetAttribute("item" .. mouse)) end
local function tips(b) local lines = {} b:GetScript("OnEnter")(b) for i = 1, GameTooltip:NumLines() do lines[i] = _G["GameTooltipTextLeft" .. i]:GetText() end b:GetScript("OnLeave")(b) return table.concat(lines, "|") end
check("no trade: drink the best", does(water, 1), "item item:2136")
local gems = gem:GetAttribute("macrotext1")
trading, partner = true, 60 refresh()
check("level 60: the best water goes in the trade", does(water, 1), "item 1 2136")
check("level 60: make the best", does(water, 2), "spell 5506")
partner = 14 refresh()
check("level 14: water for 5", does(water, 1), "item 1 2288")
check("level 14: make water for 5", does(water, 2), "spell 5505")
check("level 14: food for 5", does(food, 1), "item 1 1113") check("level 14: make food for 5", does(food, 2), "spell 597")
check("the number left to give", water.count, 30)
check("the tip says it", tips(water), "Water|Left-click: put a stack in the trade|Right-click: conjure for level 14")
check("the key gives too", does(PressPlayKey_water_use, 1), "item 1 2288")
check("the key makes too", does(PressPlayKey_water_make, 1), "spell 5505")
check("gems stay the player's own", gem:GetAttribute("macrotext1"), gems)
local big = armed()
locked[2288] = 20 refresh() check("one stack given: the rest", water.count, 10)
locked[2288] = 30 refresh() check("all given: the next lower one", does(water, 1), "item 1 5350")
partner = 4 locked = {} refresh()
check("level 4: no food for it", does(food, 1), "nil nil") check("level 4: make it", does(food, 2), "spell 587")
partner = -1 refresh() check("level unknown: the best", does(water, 1), "item 1 2136")
check("and no level in the tip", tips(water):find("level") == nil, true)
known[587] = nil partner = 1 bags[5349] = nil refresh()
check("nothing to make for it: nothing, but the button stays", does(food, 2) .. tostring(food:IsShown()), "nil niltrue") known[587] = true
partner = 14 refresh()
ns.DB.class.noRight.make = true refresh()
check("right-click off: off here too", does(water, 2), "nil nil") check("and not in the tip", tips(water):find("Right") == nil, true)
ns.DB.class.noRight.make = nil refresh()
check("the big button is still for the player", armed(), big)
ns.Button.EnterCombat()
check("combat: no place in the bags is used", does(water, 1), "item item:2136")
check("combat: the key neither", does(PressPlayKey_water_use, 1), "item item:2136")
ns.Button.LeaveCombat() check("after combat the trade goes on", does(water, 1), "item 1 2288")
trading = false refresh() check("trade closed: drink again", does(water, 1), "item item:2136") check("and make the best", does(water, 2), "spell 5506")
ns.DB.ui.look = "bar" ns.Button.Dress() trading = true refresh()
check("bar: the number left to give", ns.Button.looks.bar.frame.Cells[3].Text:GetText(), 30 .. "") trading = false ns.DB.ui.look = "ring" ns.Button.Dress()
-- The real thing behind it, with the game's own functions.
check("a bag can be read", pcall(C_Container.GetContainerNumSlots, 0), true) check("the slots are known", type(NUM_BAG_SLOTS), "number")
check("the trade window exists", type(TradeFrame), "table") check("a partner has a level", pcall(UnitLevel, "npc"), true)
-- Runes.
bags[17031], bags[17032] = 12, 3 ns.Travel.Toggle()
local f = ns.Travel.frame
local function shown() local t = {} for _, r in ipairs(f.Runes) do t[#t + 1] = r:IsShown() and r.Text:GetText() or "-" end return table.concat(t, " ") end
check("runes: both", shown(), "12 3")
local high = f:GetHeight()
bags[17031] = nil ns.Travel.Refresh() check("none left: 0", shown(), "0 3")
usable[3565] = true ns.Travel.Refresh() check("free with an empty bag: no number", shown(), "- 3") usable = {}
ns.DB.class.noRight.portal = true ns.Travel.Refresh() check("no portals: no runes for them", shown(), "0 -") ns.DB.class.noRight.portal = nil
known[1225503] = true ns.Travel.Refresh()
check("Reagent Economy: no numbers", shown(), "- -") check("and no empty line", f:GetHeight() < high, true)
check("nor in the tip", tips(f.Tiles[1]):find("rune") == nil, true)
known[1225503], bags[17031] = nil, 12 ns.Travel.Refresh() check("the numbers are back", shown(), "12 3")
known[3562], known[3565] = nil, nil ns.Travel.Refresh() check("one city: the line fits", f:GetWidth() >= 2 * 38 + 4 + 12, true)
known[3562], known[3565] = true, true ns.Travel.Refresh()
report()

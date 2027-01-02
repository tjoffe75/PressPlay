-- class: WARLOCK
-- Items that are the same thing with another number, such as those a talent makes. And one that is used on a target.
known = { [6201] = true, [6202] = true, [693] = true } bags[6265] = 5 weapons[16] = nil
local health, soul for _, b in ipairs(ns.SmallButtons.list) do if b.need.key == "health" then health = b elseif b.need.key == "soul" then soul = b end end
refresh() check("none: make it", armed(), 6202)
bags[19007] = 1 refresh() check("the talent's one counts", armed(), nil) check("the small button sees it", health.item, 19007) check("how many", health.count, 1)
local text = health:GetAttribute("macrotext1")
check("a click uses it", text:find("item:19007", 1, true) ~= nil and text:find("item:5512", 1, true) ~= nil, true) check("the game takes the text", #text <= 255, true)
trading, partner = true, 20 refresh() check("it can be given", health:GetAttribute("item1"), "1 19007") trading = false
bags[5232] = 1 refresh() check("the other is used on the target", soul:GetAttribute("macrotext1"):find("/use [@target,help,nodead][@player] item:5232", 1, true) ~= nil, true)
check("all of it fits", #soul:GetAttribute("macrotext1") <= 255, true)
soul:GetScript("OnEnter")(soul) check("the tip says it", GameTooltipTextLeft2:GetText(), "Left-click: use on your target, or on you") soul:GetScript("OnLeave")(soul)
check("its need is off, the button is there", soul:IsVisible(), true)
report()

-- class: HUNTER
-- A hunter with everything, in the bar: each thing has room.
local G, B, DB, P = ns.Game, ns.BigButton, ns.DB, ns.PetFood
for _, id in ipairs({ 13165, 5118, 19506, 883, 982, 75, 6991, 1499, 1130, 1978 }) do known[id] = true end
pet = true auras[13165] = true bags[2512] = 1400 G.Worn = function() return 2512 end
G.EachSlot = function(see) see(2287, 0, 1) end G.Eats = function() return true end G.ItemLevel = function() return 15 end G.FoodText = function() return "" end G.ForQuest = function() return false end
C_Container.GetContainerItemInfo = function() return { stackCount = 20, isLocked = false } end G.Happiness = function() return 1 end
DB.ui.look = "bar" B.Dress() P.Changed() refresh()
local right = B.action:GetRight()
for _, c in ipairs({ B.look.frame.Extras[1], B.look.frame.Extras[2], B.look.frame.Counter }) do check("there", c:IsVisible(), true) check("no gap and not over another", c:GetLeft() >= right, true) check("its words fit", c.Text:GetStringWidth() <= c:GetWidth(), true) right = c:GetRight() end
check("the bar is long enough", right <= B.holder:GetRight(), true) check("the food: how many", B.look.frame.Extras[1].Text:GetText(), "20")
ns.Settings.Toggle() openPage("Controls") report()

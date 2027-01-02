-- class: HUNTER
-- The button that feeds the pet, and the list it opens.
local G, P = ns.Game, ns.PetFood
for _, id in ipairs({ 13165, 5118, 883, 982, 75, 6991 }) do known[id] = true end
pet = true auras[13165] = true bags[2512] = 1400 G.Worn = function() return 2512 end
local foods = { { 2287, 20, 15 }, { 117, 7, 5 }, { 8952, 5, 45 }, { 2684, 9, 15, true }, { 4592, 3, 15, true } }
local function of(item) for _, f in ipairs(foods) do if f[1] == item then return f end end end
G.EachSlot = function(see) for i, f in ipairs(foods) do see(f[1], 0, i) end end
G.Eats = function() return true end G.ItemLevel = function(item) return of(item)[3] end G.ForQuest = function() return false end
G.FoodText = function(item) return of(item)[4] and "1 2 3 4" or "1 2" end G.Happiness = function() return 3 end
C_Container.GetContainerItemInfo = function(_, i) return { stackCount = foods[i][2], isLocked = false } end
UnitLevel = function() return 20 end
look("circle") P.Changed() refresh() ns.FoodList.Toggle()
world("hunter")
flat(PressPlayFood)
caption("Feed your pet with one click", "It takes the simplest food that fills your pet well, from your own bags.")
place(ns.BigButton.holder, -560, -60, 2)
place(PressPlayFood, 470, -40, 1.55)
text(27, -560, -363, "The ring shows how your pet feels", SOFT)

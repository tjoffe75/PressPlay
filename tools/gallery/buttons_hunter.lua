-- class: HUNTER
-- The same picture as buttons.lua, for a hunter.
for _, id in ipairs({ 13165, 5118, 19506, 883, 982, 75, 6991 }) do known[id] = true end
auras[13165], pet, bags[2512] = true, true, 1400
ns.Game.Worn = function() return 2512 end
ns.PetFood.Next = function() return { item = 2287, place = "0 1" } end ns.PetFood.Count = function() return 32 end ns.Game.Happiness = function() return 3 end
look("circle")
world("hunter", 0.2, 0.66)
caption("One button for the next thing", "It sees what is missing. Press until everything is lit.")
place(ns.BigButton.holder, -390, -40, 3.3)
local function of(key) for _, b in ipairs(ns.SmallButtons.column) do if b.need.key == key then return b end end end
mark(of("pet"), "Your pet", "Calls it, or revives it")
mark(of("food"), "Food", "Green: your pet is happy")
mark(of("aspects"), "Two aspects", "Left-click and right-click")
text(28, -770, -108, "Arrows left")
colors(-390)

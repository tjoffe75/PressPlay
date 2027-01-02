-- class: HUNTER
-- The same picture as hero.lua, for a hunter: a proc, the timer for Freezing Trap and the button, side by side.
for _, id in ipairs({ 13165, 5118, 883, 982, 75, 6991, 19552, 1499 }) do known[id] = true end
auras[13165], pet, bags[2512], bags[2287] = true, true, 1400, 20
ns.Game.Worn = function() return 2512 end
ns.PetFood.Next = function() return { item = 2287, place = "0 1" } end ns.PetFood.Count = function() return 32 end ns.Game.Happiness = function() return 3 end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local quick, trap = ns.Alerts.Spot(ns.Class.procs[1], 1).Example, ns.Holds.looks[1]
PressPlaySettings:Hide()
world("hunter")
caption("Less to remember, more time to play", "PressPlay for hunters, in WoW: Forever.")
place(quick, -590, -60, 1.9)
place(trap, 0, 225, 1.7)
place(ns.BigButton.holder, 590, -75, 1.7)
local function point(x, title, line) text(38, x, -315, title, BLUE) text(27, x, -363, line, SOFT) end
point(-590, "See your procs", "How long you shoot faster")
point(0, "See how long it holds", "A timer for Freezing Trap and Scare Beast")
point(590, "Stay prepared", "Your aspect, your pet and its food")

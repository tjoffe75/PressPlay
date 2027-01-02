-- "Reset all": asks once, and then everything is as for a new player.
local DB, gem = ns.DB, ns.Class.needs[5]
for _, id in ipairs(gem.spells) do known[id] = true end
PressPlayDB.classes.WARLOCK = { off = { pet = true } }
DB.class.amounts.food, DB.class.amounts.water, DB.class.low.water = 400, 60, 9 DB.class.weakest.gem = true DB.class.off.armor = true
DB.char.picks.gem = { [10053] = true, [3552] = true, [759] = true } DB.char.choice.armor = "ice"
DB.ui.look, DB.ui.theme, DB.ui.scale, DB.ui.x, DB.ui.y, DB.ui.locked = "bar", "arcane", 0.8, 300, -90, true
DB.class.hidden.water, DB.ui.hide.minimap, DB.ui.angle, DB.ui.swap = true, true, 10, true
ns.BigButton.Dress() ns.Settings.Toggle() openPage("Controls")
local reset, first, food
for _, c in ipairs(settingsParts()) do
  if c.Label and c.Label:GetText() == "Reset all" then reset = c end
  if c.text == "Use first" then first = c end
  if c.text == "Food: Make up to" then food = c end
end
reset:Click()
check("the first click only asks", reset.Label:GetText(), "Are you sure?")
check("and changes nothing", DB.Amount("food"), 400)
check("the question fits", reset.Label:GetStringWidth() + 8 <= reset:GetWidth(), true)
ns.Settings.Toggle() ns.Settings.Toggle()
check("closing the window takes the question back", reset.Label:GetText(), "Reset all")
reset:Click() reset:Click()
check("the button is ready again", reset.Label:GetText(), "Reset all")
check("food and water", DB.Amount("food") + DB.Amount("water"), 40)
check("only the strongest gem", table.concat(ns.Needs.Picked(gem), " "), "4")
check("strongest first", DB.class.weakest.gem, nil)
check("nothing is off", next(DB.class.off) == nil and next(DB.class.hidden) == nil and next(DB.ui.hide) == nil, true)
check("armor: the first one", DB.char.choice.armor, nil)
check("look, theme and size", DB.ui.look .. " " .. DB.ui.theme .. " " .. DB.ui.scale, "circle midnight 1")
check("place", DB.ui.x .. " " .. DB.ui.y .. " " .. DB.ui.angle .. " " .. tostring(DB.ui.locked), "0 -180 200 false")
check("travel on its first side", DB.ui.swap, false)
check("the ring is on the screen", ns.BigButton.looks.circle.frame:IsVisible(), true)
check("the bar is gone", ns.BigButton.looks.bar.frame:IsVisible(), false)
check("another class keeps its own", PressPlayDB.classes.WARLOCK.off.pet, true)
check("it is saved", PressPlayDB == DB.ui and PressPlayCharDB == DB.char, true)
-- The controls that were there before still work, on what is saved now.
first.Buttons[2]:Click() check("use first still works", DB.class.weakest.gem, true)
food:SetText("40") food:GetScript("OnEditFocusLost")(food) check("food still works", DB.Amount("food"), 40)
reset:Click()
report()

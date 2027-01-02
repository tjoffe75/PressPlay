-- The bar for Polymorph.
local H, DB = ns.Holds, ns.DB
local poly = ns.Class.holds[1]
H.place, H.containers, H.slots = nil, nil, {}
H.Refresh() check("nothing is made before it is learned", H.place, nil)
known[118] = true ns.BigButton.Dress()
check("one frame for each unit", #H.slots, 42)
check("it listens only after a cast", H.ticker, nil)
H.Cast(133) check("another spell: nothing", H.ticker, nil)
local asked, switched = {}, {}
for unit, c in pairs(H.containers) do c.UpdateAllAuras = function() asked[#asked + 1] = unit end end
for _, s in ipairs(H.slots) do s.container.SetAuraSlotEnabled = function(_, _, on) switched[s.unit] = on end end
H.Cast(12825) check("a Polymorph: it listens", H.ticker ~= nil, true)
local first = H.ticker H.Cast(118) check("again: still one clock", H.ticker, first)
check("for a minute", H.ends > GetTime() + 50, true)
local slot = H.slots[1]
check("the first is the target", slot.unit, "target")
check("the game has our frame", slot.look ~= nil and slot.look.Bar ~= nil, true)
-- The settings show what it looks like, and can turn it off.
ns.Settings.Toggle()
check("a picture of it in the settings", H.looks[1]:IsVisible(), true) check("the name", H.looks[1].Name:GetText(), "Polymorph")
openPage("Controls")
DB.ui.hide.hold = true ns.BigButton.Dress()
check("turned off", H.looks[1]:IsVisible(), false)
check("also in the game's frame", H.containers.target:IsEnabled(), false)
DB.ui.hide.hold = nil ns.BigButton.Dress()
check("and on", H.looks[1]:IsVisible() and H.containers.target:IsEnabled(), true)
ns.Settings.Toggle() check("closed: gone", H.looks[1]:IsVisible(), false)
for _, look in ipairs(DB.LOOKS) do
  DB.ui.look, DB.ui.y = look, 0 ns.BigButton.Dress()
  check(look .. ": above the button", H.place:GetBottom() >= ns.BigButton.holder:GetTop() / 1, true)
  DB.ui.y = 330 ns.BigButton.Dress()
  check(look .. ": below it at the top of the screen", H.place:GetTop() <= ns.BigButton.action:GetBottom(), true)
end
-- Moved by hand to the top of the screen: it changes side at once.
DB.ui.look, DB.ui.y = "circle", 0 ns.BigButton.Dress()
local cover, holder = ns.Move.cover, ns.BigButton.holder
cover:GetScript("OnDragStart")(cover) holder:ClearAllPoints() holder:SetPoint("CENTER", UIParent, "CENTER", 0, 330) cover:GetScript("OnDragStop")(cover)
check("dragged to the top: below it", H.place:GetTop() <= ns.BigButton.action:GetBottom(), true)
DB.ui.theme = "arcane" check("a new theme works with the game's frames", pcall(ns.BigButton.Dress), true) DB.ui.theme = "slate"
-- For the picture: with the bar, next to where the settings would be.
DB.ui.look, DB.ui.y = "circle", 0 ns.BigButton.Dress()
local open = ns.Settings.IsOpen ns.Settings.IsOpen = function() return true end H.Preview() ns.Settings.IsOpen = open
report()

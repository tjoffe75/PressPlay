-- class: WARLOCK
-- The warlock's own spells on the target: round icons or bars, and a dim one for what is missing.
local D, DB, B, M = ns.Dots, ns.DB, ns.BigButton, ns.Move
local foe, asked = false, 0
ns.Game.IsFoe = function(unit) return unit == "target" and foe end
known = {} if D.place then D.place:Hide() end
D.place, D.containers, D.looks, D.lacks, D.examples, D.spots = nil, {}, {}, {}, {}, {}
B.Dress() check("nothing is made before one is learned", D.place, nil)
known[348] = true B.Dress()
check("icons from the start", DB.ui.dots, "icons") check("the other way is not made", D.containers.bars, nil)
check("the game's frame is there", D.containers.icons ~= nil and D.looks.icons.immolate ~= nil, true)
local function lack(key) local f = D.lacks[DB.ui.dots][key] return f ~= nil and f:IsVisible() end
check("what is learned has a place", lack("immolate"), true) check("the rest has not", lack("corruption"), false)
known[172], known[702] = true, true B.Dress()
check("learned more: there too", lack("corruption") and lack("curse"), true)
local function at(key) return D.spots[key]:GetCenter() end
check("the first stands first", at("immolate") < at("corruption") and at("corruption") < at("curse"), true)
check("no gap for what is not learned", math.abs((at("curse") - at("corruption")) - (at("corruption") - at("immolate"))) < 0.1, true)
-- Only with an enemy.
D.containers.icons.none.UpdateAllAuras = function() asked = asked + 1 end
local function event(name) D.watch:GetScript("OnEvent")(D.watch, name, "target") end
check("no target: not seen", D.pages.none:GetAlpha(), 0)
foe = true event("PLAYER_TARGET_CHANGED") check("an enemy: seen", D.pages.none:GetAlpha(), 1) check("the game is asked to look again", asked, 1)
B.EnterCombat() foe = false event("UNIT_HEALTH") check("it died in the fight: gone", D.pages.none:GetAlpha(), 0) check("the game is not asked each time", asked, 1)
foe = true event("PLAYER_TARGET_CHANGED") check("the next one in the fight", D.pages.none:GetAlpha(), 1) B.LeaveCombat()
-- The settings show it, also without a target, and there is one choice for all of it.
foe = false event("PLAYER_TARGET_CHANGED") ns.Settings.Toggle() openPage("Controls")
check("shown in the settings", D.examples.icons.immolate:IsVisible(), true)
local function choose(word) for _, c in ipairs(settingsParts()) do for _, b in ipairs(c.Buttons or {}) do if b:IsVisible() and b.Label:GetText() == word then b:Click() return true end end end end
check("there is a choice", choose("Bars"), true) check("bars", DB.ui.dots, "bars")
check("bars are shown", D.examples.bars.immolate:IsVisible(), true) check("the icons are not", D.examples.icons.immolate:IsVisible(), false)
check("their name", D.examples.bars.immolate.Name:GetText(), "Immolate")
check("the game's frames follow", D.containers.bars.none:IsEnabled() and not D.containers.icons.none:IsEnabled(), true)
local _, first = D.spots.immolate:GetCenter() local _, second = D.spots.corruption:GetCenter() check("under each other", first > second, true)
check("off", choose("Off"), true) check("off: all gone", D.place:IsVisible(), false) check("off: the game does not look", D.containers.bars.none:IsEnabled(), false)
check("off: nothing is listened to", D.watch:IsEventRegistered("PLAYER_TARGET_CHANGED"), false)
choose("Icons") check("and on", D.place:IsVisible() and D.containers.icons.none:IsEnabled() and D.watch:IsEventRegistered("PLAYER_TARGET_CHANGED"), true)
check("it does not lie over the button", D.place:GetLeft() > B.holder:GetRight(), true)
-- It has a place of its own in every look.
local function cover() for _, c in ipairs({ D.place:GetChildren() }) do if c:GetScript("OnDragStart") then return c end end end
for i, look in ipairs(DB.LOOKS) do
  DB.ui.look = look B.Dress() M.Refresh() check(look .. ": can be dragged", cover():IsVisible(), true)
  local c = cover() c:GetScript("OnDragStart")(c) D.place:ClearAllPoints() D.place:SetPoint("CENTER", UIParent, "CENTER", 50 * i, 100) c:GetScript("OnDragStop")(c)
  check(look .. ": moved", math.floor(DB.ui.dotsX + 0.5) .. " " .. math.floor(DB.ui.dotsY + 0.5), 50 * i .. " 100")
end
ns.Settings.Toggle() check("settings closed: the picture is gone", D.examples.icons.immolate:IsVisible(), false)
known = {} B.Dress() check("another set of spells: gone", D.place:IsVisible(), false)
-- Odd saved data.
local s = DB.Clean({ dots = "x", dotsX = "y" }) check("mended", s.dots .. s.dotsX, "icons230")
-- For the picture: one of each, all that a warlock can have.
DB.Reset() for _, dot in ipairs(ns.Class.dots) do known[dot.spells[1]] = true end
B.Dress() ns.Settings.Toggle() openPage("Controls")
report()

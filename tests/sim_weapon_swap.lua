-- class: WARLOCK
-- Something for the weapon that is made first and then put on: kept there, also on another weapon, and changed with a small button.
local DB, N, B, Q = ns.DB, ns.Needs, ns.BigButton, ns.SmallButtons
local need for _, n in ipairs(ns.Class.needs) do if n.swap then need = n end end
local SPELL, FIRE = 1, 2
known = { [6366] = true } bags[6265] = 5 refresh()
local b for _, x in ipairs(Q.list) do if x.need == need then b = x end end
local function does(x, mouse) return tostring(x:GetAttribute("spell" .. mouse) or x:GetAttribute("macrotext" .. mouse)) end
local function on(item) return "/use item:" .. item .. "\n/use 16" end
check("only one learned: that one", does(B.action, 1), "6366")
known[2362] = true refresh() check("nothing picked: the first one", does(B.action, 1), "2362")
check("it is called by its name", B.label, "Spellstone")
check("left: the first", does(b, 1), "2362") check("right: the other", does(b, 2), "6366")
bags[5522] = 1 refresh() check("made: put it on", does(B.action, 1), on(5522)) check("the small one too", does(b, 1), on(5522))
check("it says so", B.looks.circle.frame.Note:GetText(), "Press to put it on")
bags[6265] = nil refresh() check("putting it on costs nothing", does(B.action, 1), on(5522)) bags[6265] = 5
ns.Choices.Cast(1237152) bags[5522] = nil weapons[16], marks[16] = true, 8059 refresh()
check("it is on: nothing to do", B.label, "Ready") check("and not made once more", does(b, 1), "nil")
-- To the other one.
bags[1254] = 1 refresh() check("the other one is ready", does(b, 2), on(1254)) check("but not asked for", B.label, "Ready")
ns.Choices.Cast(758) bags[1254] = nil marks[16] = 1803 refresh() check("changed: nothing to do", B.label, "Ready") check("remembered", DB.char.choice[need.key], "fire")
weapons[16], marks[16] = false, nil refresh() check("another weapon: the same again", does(B.action, 1), "6366")
weapons[16], marks[16] = true, 8059 refresh() check("a weapon with the other one: the chosen one", does(B.action, 1), "6366")
marks[16] = 1803 known[17951] = true refresh() check("a better one learned: asked for", does(B.action, 1), "17951")
bags[1254] = 1 refresh() check("one that is no better is left", does(B.action, 1), "17951") bags[1254] = nil
weapons[16], marks[16] = false, nil bags[1254] = 1 refresh() check("on a bare weapon it is better than nothing", does(B.action, 1), on(1254)) bags[1254] = nil
weapons[16], marks[16] = true, 2628 refresh() check("something else the player put on is left alone", B.label, "Ready") check("but the stone is not lit", b.there, false)
DB.char.choice = {} known[17951] = nil marks[16] = 1803 refresh() check("nothing picked: what is there stays", B.label, "Ready") check("and that one is shown", b.spell, 6366) check("lit", b.there, true)
weapons[16] = nil refresh() check("no weapon: nothing", B.label, "Ready") check("nor on the small one", does(b, 1), "nil") weapons[16], marks[16] = false, nil
bags[6265] = nil refresh() check("no shard: still said to be missing", B.looks.circle.frame.Note:GetText(), "Needs a Soul Shard") bags[6265] = 5 refresh()
local function tips(x) local l = {} x:GetScript("OnEnter")(x) for i = 1, GameTooltip:NumLines() do l[i] = _G["GameTooltipTextLeft" .. i]:GetText() end x:GetScript("OnLeave")(x) return table.concat(l, "|") end
check("the tip", tips(b), "Weapon stone|Left-click: put on Spellstone|Right-click: put on Firestone")
check("a key for each", does(PressPlayKey_stone_spell, 1) .. does(PressPlayKey_stone_fire, 1), "23626366")
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress() check(look .. ": the small button", b:IsVisible(), true) end
DB.ui.look = "bar" B.Dress() check("the bar: its word stays", B.looks.bar.frame.Cells[1].Text:GetText(), "Weapon")
B.EnterCombat() B.Refresh() check("combat: no error", ns.Combat.fighting, true) B.LeaveCombat()
-- The number on the weapon, from the game itself.
local was = GetWeaponEnchantInfo GetWeaponEnchantInfo = function() return true, 5000, 0, 8059, true, 5000, 0, 1803 end
check("main hand", select(3, realWeapon(16)), 8059) check("other hand", select(3, realWeapon(17)), 1803) GetWeaponEnchantInfo = was
report()

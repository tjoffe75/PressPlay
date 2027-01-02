-- class: WARLOCK
-- A small button to change pet: a left-click calls the one shown, a right-click shows the next one the player knows.
local DB, N, B, Q = ns.DB, ns.Needs, ns.BigButton, ns.SmallButtons
known = { [688] = true } bags[6265] = 5 refresh()
local b for _, x in ipairs(Q.list) do if x.need.kind == "pet" then b = x end end
local function tips() local l = {} b:GetScript("OnEnter")(b) for i = 1, GameTooltip:NumLines() do l[i] = _G["GameTooltipTextLeft" .. i]:GetText() end b:GetScript("OnLeave")(b) return table.concat(l, "|") end
local function calls() return b:GetAttribute("spell1") end
check("only one: no button for it", b:IsShown(), false)
known[697], known[691] = true, true refresh() check("more than one: a button", b:IsShown(), true)
check("it calls the one shown", calls(), 688) check("the tip", tips(), "Demon|Left-click: call Imp|Right-click: change to Voidwalker")
pet = true ns.Choices.Cast(688) refresh() check("the one that is there is lit", b.there, true)
b:Click("RightButton") check("right-click: the next one", calls(), 697) check("nothing is cast by it", b:GetAttribute("type2"), nil)
check("not there yet: grey", b.there, false) check("the big button does not ask", armed(), nil) check("the tip follows", tips(), "Demon|Left-click: call Voidwalker|Right-click: change to Felhunter")
b:Click("RightButton") check("one that is not learned is passed over", calls(), 691) b:Click("RightButton") check("and round again", calls(), 688)
b:Click("RightButton") ns.Choices.Cast(697) refresh() check("called: lit", b.there, true)
pet = false refresh() check("gone: the big button calls the same", armed(), 697) check("grey", b.there, false)
check("a key for each", PressPlayKey_pet_void:GetAttribute("spell1"), 697) check("none for one not learned", PressPlayKey_pet_succubus:GetAttribute("spell1"), nil)
check("its name", _G["BINDING_NAME_CLICK PressPlayKey_pet_hunter:LeftButton"], "Call Felhunter")
B.EnterCombat() b:Click("RightButton") check("not in combat", DB.char.choice.pet, "void") check("but it can be called", calls(), 697) B.LeaveCombat()
check("bad saved values are mended", type(DB.char.called), "table")
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress() check(look .. ": the button is there", b:IsVisible(), true) end
DB.ui.look = "circle" B.Dress() bags[5512], bags[5232], pet = 1, 1, true for _, id in ipairs({ 706, 6201, 693, 2362 }) do known[id] = true end refresh()
report()

auras[1459], auras[168] = true, true bags[2288], bags[1113], bags[5514] = 20, 20, 1
known[3552] = true ns.DB.ui.y = -320 ns.Button.Dress() ns.Settings.Toggle()
check("all settings", #ns.Settings.frame.Updates, 5 + 4 + 6 + 2 + 3 + 2 + 4 + 3 + 2)
local armor, names = {}, { ["Auto"] = 1, ["Mage Armor"] = 2, ["Frost Armor"] = 3, ["Ice Armor"] = 4 }
for _, c in ipairs({ ns.Settings.frame:GetChildren() }) do
  for _, t in ipairs({ c:GetRegions() }) do
    local i = t.GetText and names[t:GetText() or ""]
    if i then armor[i] = c end
  end
end
check("armor: auto and three kinds", #armor, 4)
armor[4]:Click() check("ice armor picked", ns.DB.char.choice.armor, "ice")
armor[1]:Click() check("auto picked", ns.DB.char.choice.armor, nil)
known[6117] = nil ns.Settings.Refresh() check("not learned: cannot be picked", armor[2]:IsEnabled(), false)
known[6117] = true ns.Settings.Refresh() check("learned: can be picked", armor[2]:IsEnabled(), true)
local water
for _, c in ipairs({ ns.Settings.frame:GetChildren() }) do if c.text == "Water" then water = c end end
local own, amount = water.Own, function() return ns.DB.Amount("water") end
local function type_(text) own:SetText(text) own:GetScript("OnEditFocusLost")(own) end
check("four buttons", #water.Buttons, 4)
check("the last one starts at 400", own:GetText(), "400")
for i, n in ipairs({ 20, 40, 60 }) do water.Buttons[i]:Click() check("button " .. n, amount(), n) end
own:GetScript("OnEditFocusGained")(own) check("a click on the last one uses it", amount(), 400)
type_("250") check("a number of your own", amount(), 250)
check("food is not changed", ns.DB.Amount("food"), 20)
water.Buttons[1]:Click() check("back to 20", amount(), 20)
check("your own number is still there", own:GetText(), "250")
type_("") check("nothing typed: your number is kept", amount(), 250)
type_("0") check("zero: no change", amount(), 250)
type_("9999") check("never more than 1000", amount(), 1000)
ns.DB.class.amounts.food, ns.DB.class.own.food = 100, nil
check("a number saved by the last version moves to the own button", ns.DB.Own("food"), 100)
ns.DB.SetAmount("food", 20) check("and is not lost", ns.DB.Own("food"), 100)
type_("250")
own:SetFocus() own:GetScript("OnEvent")(own, "GLOBAL_MOUSE_DOWN")
check("a click elsewhere ends the typing", own:HasFocus(), false)
check("drag cover is on", ns.Move.cover:IsShown(), true) report()

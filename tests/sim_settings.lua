auras[1459], auras[168] = true, true bags[2288], bags[1113], bags[5514] = 20, 20, 1
known[3552] = true ns.DB.ui.y = -320 ns.Button.Dress() ns.Settings.Toggle()
check("all settings", #ns.Settings.frame.Updates, (5 + 3 + 5 + 2) + (5 + 3 + 1) + (1 + 3 + 5 + 3) + (3 + 4 + 1 + 4) + 1) -- the four pages, and the tabs
local tabs = {} for i, b in ipairs(ns.Settings.frame.Tabs.Buttons) do tabs[i] = b.Label:GetText() end
check("the order of the pages", table.concat(tabs, " "), "Ready Controls Alerts Look")
local armor, names = {}, { ["Mage Armor"] = 1, ["Frost Armor"] = 2, ["Ice Armor"] = 3 }
for _, c in ipairs(settingsParts()) do
  for _, t in ipairs({ c:GetRegions() }) do
    local i = t.GetText and names[t:GetText() or ""]
    if i then armor[i] = c end
  end
end
check("armor: three kinds", #armor, 3)
local function edged(chip)
  for _, t in ipairs({ chip:GetRegions() }) do if t.GetTexture and tostring(t:GetTexture()):find("edge10") then return t:IsShown() end end
end
local function chosen() local list = {} for i, c in ipairs(armor) do if edged(c) then list[#list + 1] = i end end return table.concat(list, " ") end
check("mage armor from the start", chosen(), "1")
armor[3]:Click() check("ice armor picked", ns.DB.char.choice.armor, "ice") check("only ice is on", chosen(), "3")
armor[1]:Click() check("mage armor picked", ns.DB.char.choice.armor, "mage") check("only mage is on", chosen(), "1")
known[6117] = nil ns.Settings.Refresh() check("not learned: cannot be picked", armor[1]:IsEnabled(), false) check("the one that is cast is on", chosen(), "2")
known[6117] = true ns.Settings.Refresh() check("learned: can be picked", armor[1]:IsEnabled(), true) check("and it takes over by itself", chosen(), "1")
local water
for _, c in ipairs(settingsParts()) do if c.text == "Water" then water = c end end
local own, amount = water.Own, function() return ns.DB.Amount("water") end
local function type_(text) own:SetText(text) own:GetScript("OnEditFocusLost")(own) end
check("four buttons", #water.Buttons, 4)
check("the last one starts at 100", own:GetText(), "100")
check("it shows that it can be changed", own.Edge:IsVisible() and own.Pencil:IsVisible(), true)
for i, n in ipairs({ 20, 40, 60 }) do water.Buttons[i]:Click() check("button " .. n, amount(), n) end
own:GetScript("OnEditFocusGained")(own) check("a click on the last one uses it", amount(), 100)
type_("250") check("a number of your own", amount(), 250)
do -- The 400 that was saved by itself is forgotten once, but not one that is in use, and not one typed later.
  local function own400(class) return ns.DB.Clean({ classes = { MAGE = class } }).classes.MAGE end
  check("the old 400: forgotten", own400({ own = { water = 400 }, amounts = { water = 20 } }).own.water, nil)
  check("400 in use: kept", own400({ own = { water = 400 }, amounts = { water = 400 } }).own.water, 400)
  check("another number: kept", own400({ own = { water = 250 }, amounts = { water = 20 } }).own.water, 250)
  check("typed later: kept", own400({ mended = 6, own = { water = 400 }, amounts = { water = 20 } }).own.water, 400)
end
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

auras[1459], auras[168] = true, true bags[2288], bags[1113], bags[5514] = 20, 20, 1
known[3552] = true ns.DB.ui.y = -320 ns.BigButton.Dress() ns.Settings.Toggle()
check("all settings", #ns.Settings.frame.Updates, (5 + 3 + 5 + 2) + (5 + 3 + 1) + (1 + 3 + 5 + 3) + (2 + 3 + 2 + 1 + 4) + 1 + 3 * 2 + 3 + 1) -- the four pages, and the tabs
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
-- Two numbers to type: when there is little left, and how many to have then.
local DB, field = ns.DB, {} for _, c in ipairs(settingsParts()) do if c.text then field[c.text] = c end end
local low, full, food = field["Water: Tell me when"], field["Water: Make up to"], field["Food: Tell me when"]
local function type_(e, text) e:SetText(text) e:GetScript("OnEditFocusLost")(e) end
check("from the start", low:GetText() .. " " .. full:GetText(), "5 20") check("both can be seen", low:IsVisible() and full:IsVisible(), true)
check("it shows that it can be changed", full.Edge:IsVisible() and full.Pencil:IsVisible(), true)
type_(full, "250") check("how many", DB.Amount("water"), 250) type_(low, "12") check("when to say so", DB.Low("water"), 12)
check("food is not changed", DB.Low("food") .. " " .. DB.Amount("food") .. " " .. food:GetText(), "5 20 5")
auras[6117], bags[5513] = true, 1
bags[2288] = 250 refresh() bags[2288] = 13 refresh() check("13: nothing to say", armed(), nil) bags[2288] = 12 refresh() check("12: make more", armed(), 5505)
type_(low, "") check("nothing typed: it stays", DB.Low("water") .. " " .. low:GetText(), "12 12") type_(low, "0") check("zero: it stays", DB.Low("water") .. " " .. low:GetText(), "12 12")
type_(full, "9999") check("never more than 1000", DB.Amount("water") .. " " .. full:GetText(), "1000 1000")
type_(full, "20") type_(low, "30") bags[2288] = 20 refresh() check("low above full: as many as wanted is enough", armed(), nil) bags[2288] = 19 refresh() check("and one less is not", armed(), 5505)
low:SetFocus() low:GetScript("OnEvent")(low, "GLOBAL_MOUSE_DOWN") check("a click elsewhere ends the typing", low:HasFocus(), false)
type_(low, "5") bags[2288] = 20 refresh()
local function old(class) return DB.Clean({ classes = { MAGE = class } }).classes.MAGE end
check("what was chosen before stays", old({ own = { water = 250 }, amounts = { water = 60 }, mended = 6 }).amounts.water, 60) check("the number beside it is gone", old({ own = { water = 250 } }).own, nil)
DB.class.low.water = "x" check("a strange number becomes the default", DB.Low("water"), 5) DB.class.low.water = nil
check("drag cover is on", ns.Move.cover:IsShown(), true) report()

-- class: WARLOCK
-- What only a warlock has. How it works is in the tests for costs, pets, the weapon and the same item.
local DB, class = ns.DB, ns.Class
local by = {} for _, n in ipairs(class.needs) do by[n.key] = n end
known = { [687] = true } refresh() check("level 1: Demon Skin", armed(), 687)
known[706] = true refresh() check("level 20: Demon Armor", armed(), 706)
auras[706] = true refresh() check("one armor is enough", armed(), nil)
check("off from the start: Soulstone", DB.IsOff(by.soul), true) check("and Unending Breath", DB.IsOff(by.breath), true)
for key, want in pairs({ nightfall = "Shadow Trance", decimation = "Decimation", amplify = "Amplify Curse", domination = "Fel Domination" }) do
  for _, proc in ipairs(class.procs) do if proc.key == key then
    check(key .. ": not without the talent", ns.Alerts.IsOn(proc), false) known[proc.talent[1]] = true check(key .. ": with it", ns.Alerts.IsOn(proc), true) known[proc.talent[1]] = nil
    check(key .. ": its buff is in the game", C_Spell.GetSpellName(proc.auras[1]), want)
    local names = {} for _, id in ipairs(proc.press or {}) do names[C_Spell.GetSpellName(id) or id] = true end
    local n = 0 for _ in pairs(names) do n = n + 1 end check(key .. ": one spell to press", n <= 1, true)
  end end
end
for _, id in ipairs(by.pet.auras) do check("what Demonic Sacrifice gives: " .. id, C_Spell.GetSpellName(id) ~= nil, true) end
for _, choice in ipairs(by.stone.choices) do for i, id in ipairs(choice.applies) do
  check(choice.name .. " " .. i .. ": its item is in the game", C_Item.GetItemInfoInstant(choice.items[i]) ~= nil, true)
  check(choice.name .. " " .. i .. ": putting it on", C_Spell.GetSpellName(id) ~= nil, true)
end end
for item, list in pairs(by.health.same) do for _, id in ipairs(list) do check("the talent's " .. id, C_Item.GetItemInfoInstant(id) ~= nil, true) end end
local listed = {} for i = 1, GetNumBindings() do listed[GetBinding(i) or 0] = true end
for _, b in ipairs(ns.Keys.list) do check(b:GetName() .. " is in the menu", listed["CLICK " .. b:GetName() .. ":LeftButton"], true) end
check("number of keys", #ns.Keys.list, 6 + 5)
for _, id in ipairs({ 688, 697, 712, 691, 19028, 6201, 6202, 2362, 6366, 693, 5782, 710 }) do known[id] = true end
bags[6265], bags[5511], bags[5232], pet, auras[19028] = 5, 1, 1, true, true
DB.ui.look = "circle" ns.BigButton.Dress() ns.Settings.Toggle()
-- The big button says which stone it is.
for _, need in ipairs(ns.Class.needs) do if need.names then local s = {} for k, v in pairs({ key = need.key }) do s[k] = v end check(need.key .. ": its full name", need.full:format(need.names[1]), "Minor " .. need.name) end end
report()

-- class: PRIEST
known = { [1243] = true, [588] = true, [14752] = true }
auras[1243] = true refresh()
check("the priest's own class is in use", ns.Class.token, "PRIEST")
check("next is Inner Fire", armed(), 588)
check("no Travel button", ns.BigButton.side:IsShown(), false)
check("the mage part is not loaded", C_AddOns.IsAddOnLoaded("PressPlay_Mage"), false)
check("no mage data", ns.Classes.list.MAGE, nil)
check("no Travel", ns.Travel, nil)
check("no Travel key", PressPlay_ToggleTravel, nil)
check("no portal key", PressPlayKey_Stormwind_group, nil)
for i = 1, GetNumBindings() do
  local name = GetBinding(i)
  if name and name:find("PressPlayKey_") and not name:find("_ward:") and not name:find("_prayer:") then check("a mage key is in the menu", name, nil) end
end
SlashCmdList.PRESSPLAY("travel") ns.Settings.Hide()
-- What only a priest has. Shadow Protection is there for those who want it.
known[976], known[15473] = true, true auras[588], auras[14752] = true, true refresh()
check("then Shadowform", armed(), 15473) auras[15473] = true refresh() check("Shadow Protection is not asked for", armed(), nil)
ns.DB.Turn(ns.Class.needs[5]) refresh() check("turned on: it is", armed(), 976) ns.DB.Turn(ns.Class.needs[5])
known[15473], known[976], auras[588], auras[14752] = nil, nil, nil, nil refresh()
for key, id in pairs({ purpose = 14909, focus = 14751, infusion = 10060, tap = 15270 }) do
  for _, proc in ipairs(ns.Class.procs) do if proc.key == key then
    check(key .. ": not without the talent", ns.Alerts.IsOn(proc), false) known[id] = true check(key .. ": with it", ns.Alerts.IsOn(proc), true) known[id] = nil
    for _, aura in ipairs(proc.auras) do check(key .. ": its buff is in the game", C_Spell.GetSpellName(aura), proc.name) end
  end end
end
check("what the shield leaves is in the game", C_Spell.GetSpellName(ns.Class.reminders[1].after.aura), "Weakened Soul")
ns.DB.ui.look = "bar" ns.BigButton.Dress()
check("the bar works too", armed(), 588)
ns.Settings.Toggle()
check("no mage setting", #ns.Settings.frame.Updates, 2 + 3 + 5 + 3 + 1 + 1 + 2 + 1 + 2 + 1 + 1 + (1 + 3 + 5 + 2) + 3 * 2 + 3 + 1 + 1) -- the very last: which dots; the first: the profile, then Touch of Weakness and the small buttons; the last: the dots, before it three: the cards with lines
check("settings open", ns.Settings.frame:IsShown(), true)
check("a class with an error is refused", pcall(ns.Classes.Register, { token = "X", color = {}, needs = { { key = "a" } } }), false)
local one = { key = "a", name = "A", icon = "x", talent = { 1 }, spells = { 1 } }
check("the same key for a proc and a reminder is refused", pcall(ns.Classes.Register, { token = "X", color = {}, needs = {}, procs = { one }, reminders = { one } }), false)
check("an unknown class is not in use", ns.Classes.Use("NOBODY"), false)
ns.Classes.Use("PRIEST")
report()

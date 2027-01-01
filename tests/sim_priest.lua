-- class: PRIEST
known = { [1243] = true, [588] = true, [14752] = true }
auras[1243] = true refresh()
check("the priest's own class is in use", ns.Class.token, "PRIEST")
check("next is Inner Fire", armed(), 588)
check("no Travel button", ns.Button.side:IsShown(), false)
check("the mage part is not loaded", C_AddOns.IsAddOnLoaded("PressPlay_Mage"), false)
check("no mage data", ns.Classes.list.MAGE, nil)
check("no Travel", ns.Travel, nil)
check("no Travel key", PressPlay_ToggleTravel, nil)
check("no portal key", PressPlayKey_Stormwind_group, nil)
for i = 1, GetNumBindings() do
  local name = GetBinding(i)
  if name and name:find("PressPlayKey_") then check("a mage key is in the menu", name, nil) end
end
SlashCmdList.PRESSPLAY("travel") ns.Settings.Hide()
ns.DB.ui.look = "bar" ns.Button.Dress()
check("the bar works too", armed(), 588)
ns.Settings.Toggle()
check("no mage setting", #ns.Settings.frame.Updates, 3 + 3 + 1 + 1 + 4 + 1 + 2 + 1 + 1 + (1 + 3 + 5 + 2) + 3 * 2)
check("settings open", ns.Settings.frame:IsShown(), true)
check("a class with an error is refused", pcall(ns.Classes.Register, { token = "X", color = {}, needs = { { key = "a" } } }), false)
local one = { key = "a", name = "A", icon = "x", talent = { 1 }, spells = { 1 } }
check("the same key for a proc and a reminder is refused", pcall(ns.Classes.Register, { token = "X", color = {}, needs = {}, procs = { one }, reminders = { one } }), false)
check("an unknown class is not in use", ns.Classes.Use("NOBODY"), false)
ns.Classes.Use("PRIEST")
report()

-- class: WARRIOR
-- profiles: shipped
-- A class without a profile: a small window once, and nothing else. Then the same for every class.
check("no class in use", ns.Class, nil)
check("no mage part", C_AddOns.IsAddOnLoaded("PressPlay_Mage"), false)
check("no button", PressPlayButton, nil)
check("no minimap icon", PressPlayMinimapButton, nil)
check("not shown before the game is ready", ns.DB.char.told, nil)
local After, wait = C_Timer.After, nil
C_Timer.After = function(s, fn) wait = s fn() end
ns.ComingSoon.FirstTime()
check("it waits two seconds", wait, 2)
local f = ns.ComingSoon.frame
check("the window comes by itself", f and f:IsShown(), true)
check("it names the class", f.Head:GetText(), "Warrior is coming")
check("it names what is ready", f.Ready:GetText(), "Ready now: Mage")
f:Hide() ns.ComingSoon.FirstTime()
C_Timer.After = After
check("only once", f:IsShown(), false)
SlashCmdList.PRESSPLAY("") check("the command shows it again", f:IsShown(), true)
SlashCmdList.PRESSPLAY("travel") check("and hides it", f:IsShown(), false)
check("no settings", ns.Settings.frame, nil)
local n = 0
for _, token in ipairs({ "DRUID", "HUNTER", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }) do
  check(token .. " has no profile yet", ns.Classes.Use(token), false)
  check(token .. " is named", ns.ComingSoon.Words(), LOCALIZED_CLASS_NAMES_MALE[token] .. " is coming")
  check(token .. " has an icon", C_Texture.GetAtlasInfo("classicon-" .. token:lower()) ~= nil, true)
  for _, name in ipairs(ns.Themes.order) do if ns.Themes.Colors(name).accent then n = n + 1 end end
end
check("every class has colours in every theme", n, 8 * 4)
ns.Classes.turnedOff = "PressPlay_Warrior"
check("a part that is off is told apart", ns.ComingSoon.Words(), "Warrior is turned off")
ns.Classes.turnedOff = nil
PressPlay_OnCompartmentClick() f:Hide()
ns.Menu.Open() check("the game's menu opens the same window", f:IsShown(), true)
report()

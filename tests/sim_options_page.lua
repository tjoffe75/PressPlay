-- Our page in the game's own menu.
check("the page is there", ns.OptionsPage.category ~= nil, true)
local function open() Settings.OpenToCategory(ns.OptionsPage.category:GetID()) end
open()
check("the game's menu shows our page", ns.OptionsPage.page:IsVisible(), true)
ns.OptionsPage.page.Button:Click()
check("the game's menu closes", SettingsPanel:IsShown(), false)
check("our settings open", ns.Settings.frame:IsShown(), true)
open() ns.OptionsPage.page.Button:Click()
check("they stay open the second time", ns.Settings.frame:IsShown(), true)
ns.Settings.Hide() open()
report()

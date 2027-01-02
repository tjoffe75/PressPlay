local _, ns = ...

-- Our page in the game's own menu: Options, AddOns. It has one button, which opens our window.
local OptionsPage = {}
ns.OptionsPage = OptionsPage
local Style, Widgets, Copy = ns.Style, ns.Widgets, ns.Copy

OptionsPage.Open = ns.Combat.Guard(function()
  HideUIPanel(SettingsPanel)
  local window = ns.Class and ns.Settings or ns.ComingSoon
  if not window.IsOpen() then window.Toggle() end
end, true)

-- Opens the game's menu at our page, or closes it again.
OptionsPage.Toggle = ns.Combat.Guard(function()
  if not OptionsPage.category then
    ns.Settings.Toggle()
  elseif OptionsPage.page:IsVisible() then
    HideUIPanel(SettingsPanel)
  else
    ns.Settings.Hide()
    _G.Settings.OpenToCategory(OptionsPage.category:GetID())
  end
end, true)

-- The game's menu is always dark, so the words are white in every theme.
local function fill(page)
  Style.UseTheme(ns.DB.ui.theme)
  local icon = Style.Picture(page, 56, "icon")
  icon:SetPoint("TOPLEFT", 16, -16)
  local title = Style.Text(page, 20, "white")
  title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 14, -6)
  title:SetText(Copy.title)
  local text = Style.Text(page, 12, "white")
  text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  local open = Widgets.Tile(page, Copy.menuOpen)
  open:SetOn(true)
  open:SetSize(170, 32)
  open:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -20)
  open:SetScript("OnClick", OptionsPage.Open)
  page.Button, page.Words = open, text
end

function OptionsPage.Register()
  local menu = _G.Settings
  if not (menu and menu.RegisterCanvasLayoutCategory and menu.RegisterAddOnCategory) then return end
  local page = CreateFrame("Frame")
  page:Hide()
  page:SetScript("OnShow", function()
    if not page.Button then fill(page) end
    page.Words:SetText(Copy.menuText:format(ns.Command.short))
  end)
  OptionsPage.page, OptionsPage.category = page, menu.RegisterCanvasLayoutCategory(page, Copy.title)
  menu.RegisterAddOnCategory(OptionsPage.category)
end

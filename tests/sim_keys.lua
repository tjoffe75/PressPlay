-- Every key has a name, a button and the right thing to do. Also the icon at the minimap.
local function does(id) local b = _G["PressPlayKey_" .. id] return b and (b:GetAttribute("spell1") or b:GetAttribute("item1")) end
local listed = {}
for i = 1, GetNumBindings() do listed[GetBinding(i) or 0] = true end
check("the big button is in the menu", listed["CLICK PressPlayButton:LeftButton"], true)
for _, b in ipairs(ns.Keys.list) do
  local command = "CLICK " .. b:GetName() .. ":LeftButton"
  check(command .. " is in the menu", listed[command], true)
  check(command .. " has a name", type(_G["BINDING_NAME_" .. command]), "string")
end
check("number of keys", #ns.Keys.list, 6 + 2 + 7 + 6)
check("portal key name", _G["BINDING_NAME_CLICK PressPlayKey_ThunderBluff_group:LeftButton"], "Portal: Thunder Bluff")
bags[2288] = 3 refresh()
check("conjure water", does("water_make"), 5505)
check("drink", does("water_use"), "item:2288")
check("nothing to eat", does("food_use"), nil)
check("teleport, with the window closed", does("Stormwind_me"), 3561)
check("portal", does("Stormwind_group"), 10059)
check("portal not learned", does("Ironforge_group"), nil)
ns.DB.ui.hide.travel = true ns.BigButton.Dress()
check("the key works also without the button", does("Stormwind_group"), 10059)
ns.DB.ui.hide = {} ns.BigButton.Dress()
SetBinding("CTRL-F7", "CLICK PressPlayKey_Stormwind_group:LeftButton")
check("the key is shown in the help", ns.Keys.With("portal", "Stormwind_group"):find("F7") ~= nil, true)
check("no key, no extra text", ns.Keys.With("portal", "Ironforge_group"), "portal")
local map = PressPlayMinimapButton
check("minimap icon is shown", map:IsShown(), true)
map:Click("RightButton") check("right-click: our page in the game's menu", ns.OptionsPage.page:IsVisible(), true)
map:Click("RightButton") check("right-click again: closed", SettingsPanel:IsShown(), false)
map:Click("LeftButton") check("left-click: settings", ns.Settings.frame:IsShown(), true)
map:Click("LeftButton")
-- On the minimap itself: round, square, and dragged.
local function drag() map:GetScript("OnDragStart")(map) local moving = map:GetScript("OnUpdate") ~= nil map:GetScript("OnDragStop")(map) return moving end
local function at() local _, rel, _, x, y = map:GetPoint(1) return x, y, rel end
local half = Minimap:GetWidth() / 2 + 5
ns.DB.ui.angle = 225 ns.MinimapIcon.Refresh()
local x, y, rel = at()
check("it is on the minimap", rel, Minimap)
check("round: on the circle", math.abs(math.sqrt(x * x + y * y) - half) < 0.1, true)
local shape = GetMinimapShape
GetMinimapShape = function() return "SQUARE" end ns.MinimapIcon.Refresh()
x, y = at() check("square: in the corner", math.abs(x + half) < 0.1 and math.abs(y + half) < 0.1, true)
GetMinimapShape = shape ns.MinimapIcon.Refresh()
check("it can be dragged", drag(), true)
-- In a collection, the way OneForAll does it: another parent, and it may not move itself.
ns.DB.ui.angle = 200 ns.MinimapIcon.Refresh()
local bar, function_ = CreateFrame("Frame", nil, UIParent), function() end
map.SetPoint, map.ClearAllPoints, map.SetParent = function_, function_, nil
getmetatable(map).__index.SetParent(map, bar)
check("collected: a drag there is left alone", drag(), false)
check("collected: the place at the minimap is kept", ns.DB.ui.angle, 200)
map:Click("RightButton") check("collected: a click works", ns.OptionsPage.page:IsVisible(), true) map:Click("RightButton")
ns.MinimapIcon.Refresh() check("collected: it stays there", map:GetParent(), bar)
map.SetPoint, map.ClearAllPoints = nil, nil map:SetParent(Minimap) ns.MinimapIcon.Refresh()
x, y, rel = at() check("put back: on the minimap again", rel == Minimap and math.abs(math.sqrt(x * x + y * y) - half) < 0.1, true)
ns.DB.ui.hide.minimap = true ns.MinimapIcon.Refresh()
check("it can be hidden", map:IsShown(), false)
ns.DB.ui.hide = {} ns.MinimapIcon.Refresh()
ns.Travel.Toggle()
check("Travel is as small as three standard buttons and a line of runes", ns.Travel.frame:GetWidth() <= 3 * 45 and ns.Travel.frame:GetHeight() <= 50 + 18, true)
ns.Travel.Toggle()
local all = known known = {} ns.Travel.Toggle()
check("no teleport learned: says so", ns.Travel.frame.None:IsShown(), true)
ns.Travel.Toggle() known = all
map:SetParent(UIParent) map:SetFrameStrata("DIALOG") map:SetScale(6) map:ClearAllPoints() map:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
report()

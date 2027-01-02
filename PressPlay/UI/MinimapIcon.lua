local _, ns = ...

-- The icon at the edge of the minimap. Left-click opens the settings, right-click our page in the game's menu.
-- It is a named child of Minimap, which is what addons that collect such icons look for. Such an addon
-- gives it another parent and decides where it is, and may put it back later.
local MinimapIcon = {}
ns.MinimapIcon = MinimapIcon
local Copy = ns.Copy

-- Along the edge. An addon that makes the minimap square says so with GetMinimapShape.
local function place(b, angle)
  local r, a = Minimap:GetWidth() / 2 + 5, math.rad(angle)
  local x, y = math.cos(a) * r, math.sin(a) * r
  if type(GetMinimapShape) == "function" and GetMinimapShape() == "SQUARE" then
    local k = r / math.max(math.abs(x), math.abs(y))
    x, y = x * k, y * k
  end
  b:ClearAllPoints()
  b:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

-- The direction from the middle of the minimap to the mouse.
local function toMouse()
  local cx, cy = Minimap:GetCenter()
  local mx, my = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  return math.deg(math.atan2(my / scale - cy, mx / scale - cx)) % 360
end

local function build()
  local b = CreateFrame("Button", "PressPlayMinimapButton", Minimap)
  b:SetSize(31, 31)
  b:SetFrameStrata("MEDIUM")
  b:SetFrameLevel(8)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:RegisterForDrag("LeftButton")
  local icon = ns.Style.Icon(b, 21)
  icon:SetTexture(ns.Style.Media("icon"))
  icon:SetTexCoord(0, 1, 0, 1) -- our own picture has no light edge to leave out
  icon:SetPoint("CENTER", 0, 1)
  local border = b:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")
  b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  b:SetScript("OnClick", function(_, mouse)
    if mouse == "RightButton" then ns.OptionsPage.Toggle() else ns.Settings.Toggle() end
  end)
  b:SetScript("OnDragStart", function()
    if b:GetParent() ~= Minimap then return end -- it is in a collection, which has its own way to move it
    b:SetScript("OnUpdate", function() place(b, toMouse()) end)
  end)
  b:SetScript("OnDragStop", function()
    if not b:GetScript("OnUpdate") then return end
    b:SetScript("OnUpdate", nil)
    ns.DB.ui.angle = toMouse()
    MinimapIcon.Refresh()
  end)
  ns.Widgets.Tooltip(b, function()
    return Copy.title, Copy.leftClick:format(Copy.settings), Copy.rightClick:format(Copy.gameMenu)
  end)
  MinimapIcon.button = b
  C_Timer.After(3, MinimapIcon.Refresh) -- other addons may change the shape of the minimap while they start
end

function MinimapIcon.Refresh()
  if not MinimapIcon.button then build() end
  MinimapIcon.button:SetShown(not ns.DB.ui.hide.minimap)
  if MinimapIcon.button:GetParent() == Minimap then place(MinimapIcon.button, ns.DB.ui.angle) end -- not in a collection
end

local _, ns = ...

-- So that it can be seen that an icon is a button: it lights up under the mouse and gives way when it is
-- pressed. The light is a plain frame of ours on top of the button, so it also works in combat.
local Feedback = {}
ns.Feedback = Feedback
local Style = ns.Style

local LIGHT, DARK, SMALLER = 0.12, 0.35, 0.88

local function roundSheet(f)
  local fill, edge = Style.Picture(f, 1, "disc", "white"), Style.Picture(f, 1, "ring1", "accent")
  fill:SetAllPoints()
  edge:ClearAllPoints()
  edge:SetPoint("TOPLEFT", -3, 3)
  edge:SetPoint("BOTTOMRIGHT", 3, -3)
  return { Fill = fill, Edge = edge }
end

local function boxSheet(f)
  return { Fill = Style.Box(f, "round10", "white", "ARTWORK"), Edge = Style.Box(f, "edge10", "accent", "OVERLAY") }
end

local function shade(fill, down)
  Style.Paint(fill, down and "shadow" or "white")
  fill:SetBlendMode(down and "BLEND" or "ADD") -- added light keeps the colors of the icon
  fill:SetAlpha(down and DARK or LIGHT)
end

local function showLight(light)
  local down = light.over and light.down
  light:SetShown(light.over == true)
  if not light.sheet then return end
  shade(light.sheet.Fill, down)
  local size = light.size * (down and SMALLER or 1)
  light.icon:SetSize(size, size)
end

-- usable() says if a press does anything now. Call it after Widgets.Tooltip, which sets the same scripts.
function Feedback.Add(button, usable)
  local light = CreateFrame("Frame", nil, button)
  light.sheets = {}
  light:Hide()
  button.Light = light
  function light:Over(over)
    self.over, self.down = over and (not usable or usable()), false
    showLight(self)
  end
  function light:Press(down)
    self.down = down
    showLight(self)
  end
  button:HookScript("OnEnter", function() light:Over(true) end)
  button:HookScript("OnLeave", function() light:Over(false) end)
  button:HookScript("OnHide", function() light:Over(false) end)
  button:HookScript("OnMouseDown", function() light:Press(true) end)
  button:HookScript("OnMouseUp", function() light:Press(false) end)
  return light
end

-- Where the light is now: over region, "round" or "box", with the icon that gives way. A look calls this each
-- time it places the button, so it does nothing when nothing is new.
function Feedback.Wear(button, shape, region, icon, edge)
  local light = button.Light
  light:SetFrameLevel(button:GetFrameLevel() + 3) -- above what the look draws
  if light.region == region and light.icon == icon then return end
  light:Over(false)
  light.region, light.icon, light.size = region, icon, icon:GetWidth()
  light:ClearAllPoints()
  light:SetAllPoints(region)
  light.sheets[shape] = light.sheets[shape] or (shape == "round" and roundSheet or boxSheet)(light)
  for name, sheet in pairs(light.sheets) do
    sheet.Fill:SetShown(name == shape)
    sheet.Edge:SetShown(name == shape)
  end
  light.sheet = light.sheets[shape]
  Style.Paint(light.sheet.Edge, edge or "accent")
end

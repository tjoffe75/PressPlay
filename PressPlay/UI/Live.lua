local _, ns = ...

-- So that it can be seen that an icon is a button: it lights up under the mouse and gives way when it is
-- pressed. The light is a plain frame of ours on top of the button, so it also works in combat.
local Live = {}
ns.Live = Live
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

local function showLive(live)
  local down = live.over and live.down
  live:SetShown(live.over == true)
  if not live.sheet then return end
  shade(live.sheet.Fill, down)
  local size = live.size * (down and SMALLER or 1)
  live.icon:SetSize(size, size)
end

-- usable() says if a press does anything now. Call it after Widgets.Tooltip, which sets the same scripts.
function Live.Add(button, usable)
  local live = CreateFrame("Frame", nil, button)
  live.sheets = {}
  live:Hide()
  button.Live = live
  function live:Over(over)
    self.over, self.down = over and (not usable or usable()), false
    showLive(self)
  end
  function live:Press(down)
    self.down = down
    showLive(self)
  end
  button:HookScript("OnEnter", function() live:Over(true) end)
  button:HookScript("OnLeave", function() live:Over(false) end)
  button:HookScript("OnHide", function() live:Over(false) end)
  button:HookScript("OnMouseDown", function() live:Press(true) end)
  button:HookScript("OnMouseUp", function() live:Press(false) end)
  return live
end

-- Where the light is now: over region, "round" or "box", with the icon that gives way. A look calls this each
-- time it places the button, so it does nothing when nothing is new.
function Live.Wear(button, shape, region, icon, edge)
  local live = button.Live
  live:SetFrameLevel(button:GetFrameLevel() + 3) -- above what the look draws
  if live.region == region and live.icon == icon then return end
  live:Over(false)
  live.region, live.icon, live.size = region, icon, icon:GetWidth()
  live:ClearAllPoints()
  live:SetAllPoints(region)
  live.sheets[shape] = live.sheets[shape] or (shape == "round" and roundSheet or boxSheet)(live)
  for name, sheet in pairs(live.sheets) do
    sheet.Fill:SetShown(name == shape)
    sheet.Edge:SetShown(name == shape)
  end
  live.sheet = live.sheets[shape]
  Style.Paint(live.sheet.Edge, edge or "accent")
end

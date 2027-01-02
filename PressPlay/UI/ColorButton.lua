local _, ns = ...

-- A button that shows a color. A click opens the game's own window for picking one, and everything follows while the player
-- picks. Cancel there takes it back. get() gives { red, green, blue }, and set(color) is told each new one.
local Style, Widgets = ns.Style, ns.Widgets

function Widgets.ColorButton(parent, width, get, set)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width, 24)
  b.Fill = Style.Box(b, "round6", "tile") -- until Update
  Style.Box(b, "edge6", "muted", "BORDER")
  Style.Hover(b, "round6")
  function b:Update() Style.Paint(self.Fill, get()) end

  -- The game's window can still be open when this one is closed. Then it changes nothing more.
  local function picked(color)
    if b:IsVisible() then set(color) end
  end
  local function follow() picked({ ColorPickerFrame:GetColorRGB() }) end
  b:SetScript("OnClick", function()
    local before = get()
    ColorPickerFrame:SetupColorPickerAndShow({ r = before[1], g = before[2], b = before[3], swatchFunc = follow,
      cancelFunc = function() picked(before) end })
    ColorPickerFrame:Raise()
  end)
  b:SetScript("OnHide", function()
    if ColorPickerFrame.swatchFunc == follow then ColorPickerFrame:Hide() end -- not when another addon uses it
  end)
  return b
end

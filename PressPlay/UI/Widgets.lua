local _, ns = ...

-- The bigger parts both windows use: the window itself, tiles and switches.
local Widgets = {}
ns.Widgets = Widgets
local Style = ns.Style

local PAD, GAP = 16, 8
Widgets.PAD, Widgets.GAP = PAD, GAP

-- An empty panel over the game. Esc closes it.
function Widgets.Panel(name, kind)
  local f = CreateFrame("Frame", name, UIParent)
  f:SetFrameStrata("DIALOG")
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:Hide()
  Style.Shadow(f)
  Style.Box(f, kind, "panel")
  tinsert(UISpecialFrames, name)
  return f
end

-- A panel with a title and a close button.
function Widgets.Window(name, title, width)
  local f = Widgets.Panel(name, "round16")
  f:SetSize(width, 100)
  f.Title = Style.Text(f, 16)
  f.Title:SetPoint("TOPLEFT", PAD, -16)
  f.Title:SetText(title)
  local close = CreateFrame("Button", nil, f)
  close:SetSize(30, 30)
  close:SetPoint("TOPRIGHT", -8, -8)
  Style.Hover(close, "round10")
  Style.Picture(close, 12, "cross", "muted"):SetPoint("CENTER")
  close:SetScript("OnClick", function() f:Hide() end)
  return f
end

-- Puts tiles in rows that fill the width. Gives back the height they take.
function Widgets.Grid(tiles, parent, y, perRow, height)
  local width = (parent:GetWidth() - 2 * PAD - (perRow - 1) * GAP) / perRow
  for i, tile in ipairs(tiles) do
    local column, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
    tile:SetSize(width, height)
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", PAD + column * (width + GAP), -(y + row * (height + GAP)))
  end
  return math.ceil(#tiles / perRow) * (height + GAP)
end

-- A box with words that can be pressed, and the edge that shows it is chosen.
local function pressBox(parent, text, color)
  local button = CreateFrame("Button", nil, parent)
  local fill, edge = Style.Box(button, "round10", color), Style.Box(button, "edge10", "accent", "BORDER")
  edge:Hide()
  Style.Hover(button, "round10")
  button.Label = Style.Text(button, 11)
  button.Label:SetText(text)
  local function choose(self, on)
    edge:SetShown(on)
    Style.Paint(self.Label, on and "text" or "muted")
  end
  return button, choose, fill
end

-- A button with words at the bottom. SetOn fills it, SetChosen draws an edge.
function Widgets.Tile(parent, text)
  local button, choose, fill = pressBox(parent, text, "tile")
  button.Label:SetPoint("BOTTOM", 0, 9)
  button.SetChosen = choose
  function button:SetOn(on)
    Style.Paint(fill, on and "accent" or "tile")
    Style.Paint(self.Label, on and "ink" or "muted")
  end
  return button
end

-- A small thing to pick, on a card. The ones that are on have an edge.
function Widgets.Chip(parent, text)
  local button, choose = pressBox(parent, text, "well")
  button.Label:SetPoint("CENTER")
  button.SetOn = choose
  return button
end

-- On or off. text is what it is for, because the words stand beside it.
function Widgets.Toggle(parent, text)
  local button = CreateFrame("Button", nil, parent)
  button:SetSize(36, 20)
  button.text = text
  local track, knob = Style.Box(button, "round10", "empty"), Style.Picture(button, 14, "disc", "panel")
  Style.Hover(button, "round10")
  function button:SetOn(on)
    Style.Paint(track, on and "accent" or "empty")
    Style.Paint(knob, on and "ink" or "panel")
    knob:ClearAllPoints()
    knob:SetPoint(on and "RIGHT" or "LEFT", on and -3 or 3, 0)
  end
  return button
end

-- Words at the left side of a card, in line with a control.
function Widgets.Beside(control, text, x)
  local card = control:GetParent()
  local fs = Style.Text(card, 12)
  fs:SetPoint("LEFT", card, "LEFT", x, 0)
  fs:SetPoint("TOP", control)
  fs:SetPoint("BOTTOM", control)
  fs:SetText(text)
  return fs
end

-- A thin line across a card.
function Widgets.Line(card, y, margin)
  local t = card:CreateTexture(nil, "BORDER")
  t:SetColorTexture(1, 1, 1)
  t:SetHeight(1)
  t:SetPoint("TOPLEFT", margin, -y)
  t:SetPoint("TOPRIGHT", -margin, -y)
  Style.Paint(t, "well")
  return t
end

local function showTip(owner, title, ...)
  GameTooltip:SetOwner(owner, "ANCHOR_TOP")
  GameTooltip:SetText(title)
  for i = 1, select("#", ...) do
    local line = select(i, ...)
    if line then GameTooltip:AddLine(line, 0.77, 0.79, 0.82) end
  end
  GameTooltip:Show()
end

-- Shows a title and lines of help. tell() returns them, so that they can change. A line may be nil.
function Widgets.Tooltip(button, tell)
  button:SetScript("OnEnter", function(self) showTip(self, tell()) end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- A switch with two or more parts. Options: { text, value }. Call Update after a change.
function Widgets.Switch(parent, width, options, get, set)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(30)
  Style.Box(f, "round10", "well")
  local buttons = {}
  for i, option in ipairs(options) do
    local b = CreateFrame("Button", nil, f)
    b.Fill = Style.Box(b, "round6", "chosen")
    Style.Hover(b, "round6")
    b.Label = Style.Text(b, 11)
    b.Label:SetPoint("CENTER")
    b.Label:SetText(option[1])
    b:SetScript("OnClick", ns.Combat.Guard(function() set(option[2]) end))
    buttons[i] = b
  end
  function f:Resize(w)
    local part = (w - 6) / #buttons
    self:SetWidth(w)
    for i, b in ipairs(buttons) do
      b:SetSize(part, 24)
      b:SetPoint("LEFT", 3 + (i - 1) * part, 0)
    end
  end
  f:Resize(width)
  f.Buttons = buttons
  function f:Update()
    for i, b in ipairs(buttons) do
      local chosen = options[i][2] == get()
      b.Fill:SetShown(chosen)
      Style.Paint(b.Label, chosen and "text" or "muted")
    end
  end
  return f
end

-- A size in percent, to drag, or to change with the mouse wheel. What it is for follows at once. range = { least, most,
-- step } in percent. get and set have 1 for 100 %.
function Widgets.Percent(parent, width, range, get, set)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(width, 30)
  Style.Box(f, "round10", "well")
  f.Label = Style.Text(f, 11)
  f.Label:SetPoint("RIGHT", -14, 0)
  local slider = CreateFrame("Slider", nil, f)
  slider:SetPoint("TOPLEFT", 8, 0)
  slider:SetPoint("BOTTOMRIGHT", -58, 0)
  slider:SetOrientation("HORIZONTAL")
  local knob = Style.Picture(slider, 16, "disc", "accent", "OVERLAY")
  slider:SetThumbTexture(knob)
  for color, to in pairs({ empty = "RIGHT", accent = "CENTER" }) do
    local line = slider:CreateTexture(nil, color == "empty" and "BORDER" or "ARTWORK")
    line:SetTexture("Interface\\Buttons\\WHITE8X8")
    line:SetHeight(4)
    line:SetPoint("LEFT")
    line:SetPoint("RIGHT", color == "empty" and slider or knob, to)
    Style.Paint(line, color)
  end
  slider:SetMinMaxValues(range[1], range[2])
  slider:SetValueStep(range[3])
  slider:SetObeyStepOnDrag(true)
  function f:Update()
    slider:SetValue(get() * 100)
    self.Label:SetFormattedText("%.0f%%", get() * 100)
  end
  local change = ns.Combat.Guard(function(percent)
    percent = math.min(range[2], math.max(range[1], math.floor(percent / range[3] + 0.5) * range[3]))
    if percent / 100 ~= get() then set(percent / 100) end
  end)
  slider:SetScript("OnValueChanged", function(_, percent, byPlayer)
    if not byPlayer then return end
    change(percent)
    f:Update() -- in combat it goes back
  end)
  f:EnableMouseWheel(true)
  f:SetScript("OnMouseWheel", function(_, way) change(get() * 100 + way * range[3]) end)
  f.Slider = slider
  return f
end

-- A number to type, from 1. Enter or a click elsewhere saves, Esc takes it back. An edge and a
-- pencil show that it can be changed; the edge has the accent color while the player types.
function Widgets.Number(parent, most, get, set)
  local e = CreateFrame("EditBox", nil, parent)
  e:SetSize(50, 24)
  e:SetAutoFocus(false)
  e:SetNumeric(true)
  e:SetMaxLetters(#tostring(most))
  e:SetJustifyH("CENTER")
  e:SetTextInsets(2, 13, 0, 0) -- room for the pencil
  Style.Font(e, 11)
  Style.Hover(e, "round6")
  e.Edge = Style.Box(e, "edge6", "muted", "BORDER")
  e.Pencil = Style.Picture(e, 10, "pencil", "muted")
  e.Pencil:SetPoint("RIGHT", -5, 0)
  local function typing(on)
    Style.Paint(e.Edge, on and "accent" or "muted")
    Style.Paint(e.Pencil, on and "accent" or "muted")
  end
  e:SetScript("OnEditFocusGained", function()
    typing(true)
    e:RegisterEvent("GLOBAL_MOUSE_DOWN")
    e:HighlightText()
  end)
  e:SetScript("OnEnterPressed", function() e:ClearFocus() end)
  -- A click anywhere else ends the typing, so that the keys move the player again.
  e:SetScript("OnEvent", function()
    if e:HasFocus() and not e:IsMouseOver() then e:ClearFocus() end
  end)
  e:SetScript("OnEscapePressed", function()
    e:SetText(tostring(get()))
    e:ClearFocus()
  end)
  e:SetScript("OnEditFocusLost", function()
    typing(false)
    e:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    e:HighlightText(0, 0)
    local typed = tonumber(e:GetText())
    if typed and typed > 0 then set(math.min(typed, most)) end
    e:Update()
  end)
  function e:Update()
    if not self:HasFocus() then self:SetText(tostring(get())) end
  end
  return e
end

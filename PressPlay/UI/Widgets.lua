local _, ns = ...

-- The bigger parts the windows use: the window itself, tiles and switches.
local Widgets = {}
ns.Widgets = Widgets
local Style = ns.Style

local PAD, GAP = 16, 8
Widgets.PAD, Widgets.GAP = PAD, GAP
Widgets.BAR_WIDTH, Widgets.BAR_HEIGHT = 200, 38 -- of one that counts down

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

-- A window the player can drag away.
function Widgets.Draggable(f)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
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

-- Can it be pressed now? It is pale when not.
function Widgets.Allow(button, can)
  button:SetEnabled(can)
  button:SetAlpha(can and 1 or 0.4)
end

-- One of several to choose from, in a switch or a list. The chosen one is filled. Its words are placed by who made it.
-- button: optional, one that is already made, such as one that casts.
function Widgets.Part(parent, button)
  local b = button or CreateFrame("Button", nil, parent)
  b.Fill = Style.Box(b, "round6", "chosen")
  Style.Hover(b, "round6")
  b.Label = Style.Text(b, 11)
  function b:SetOn(on)
    self.Fill:SetShown(on)
    Style.Paint(self.Label, on and "text" or "muted")
  end
  return b
end

-- A switch with two or more parts. Options: { text, value }. Call Update after a change.
function Widgets.Switch(parent, width, options, get, set)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(30)
  Style.Box(f, "round10", "well")
  local buttons = {}
  for i, option in ipairs(options) do
    local b = Widgets.Part(f)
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
    for i, b in ipairs(buttons) do b:SetOn(options[i][2] == get()) end
  end
  return f
end

-- A picture that empties from the top, such as a ring: what is left of something.
function Widgets.Gauge(parent, file, width, height)
  local back = Style.Picture(parent, width, file, "panel", "BORDER")
  back:SetHeight(height)
  back:SetPoint("CENTER")
  local bar = CreateFrame("StatusBar", nil, parent)
  bar:SetSize(width, height)
  bar:SetPoint("CENTER")
  bar:SetOrientation("VERTICAL")
  bar:SetStatusBarTexture(Style.Media(file))
  Style.Paint(bar:GetStatusBarTexture(), "accent")
  return bar
end

-- A bar that counts down: Icon, Name, Time and Bar. Nothing in it is see-through, because two can lie on each other.
function Widgets.TimeBar(parent, name, spell, icon)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(Widgets.BAR_WIDTH, Widgets.BAR_HEIGHT)
  Style.Box(f, "round10", "panel")
  f.Icon = Style.Icon(f, 26)
  f.Icon:SetPoint("LEFT", 7, 0)
  f.Icon:Set(nil, spell, icon)
  f.Name = Style.Text(f, 12)
  f.Name:SetPoint("TOPLEFT", 42, -7)
  f.Name:SetText(name)
  f.Time = Style.Text(f, 12)
  f.Time:SetPoint("TOPRIGHT", -10, -7)
  f.Track = CreateFrame("Frame", nil, f)
  f.Track:SetPoint("BOTTOMLEFT", 42, 8)
  f.Track:SetPoint("BOTTOMRIGHT", -10, 8)
  f.Track:SetHeight(6)
  Style.Box(f.Track, "round6", "empty"):SetTextureSliceMargins(3, 3, 3, 3)
  f.Bar = CreateFrame("StatusBar", nil, f.Track)
  f.Bar:SetAllPoints()
  f.Bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  Style.Paint(f.Bar:GetStatusBarTexture(), "accent")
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

-- A field to type in. Enter or a click elsewhere ends it, Esc takes it back. An edge and a pencil show that it can be
-- changed; the edge has the accent color while the player types. get() is what stands there when nobody types, and
-- done(text) is told what was typed.
function Widgets.Field(parent, width, get, done)
  local e = CreateFrame("EditBox", nil, parent)
  e:SetSize(width, 24)
  e:SetAutoFocus(false)
  e:SetTextInsets(9, 20, 0, 0) -- room for the pencil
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
    e.Before = e:GetText()
    e:RegisterEvent("GLOBAL_MOUSE_DOWN")
    e:HighlightText()
  end)
  e:SetScript("OnEnterPressed", function() e:ClearFocus() end)
  -- A click anywhere else ends the typing, so that the keys move the player again.
  e:SetScript("OnEvent", function()
    if e:HasFocus() and not e:IsMouseOver() then e:ClearFocus() end
  end)
  e:SetScript("OnEscapePressed", function()
    e:SetText(e.Before)
    e:ClearFocus()
  end)
  e:SetScript("OnEditFocusLost", function()
    typing(false)
    e:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    e:HighlightText(0, 0)
    done(e:GetText())
    e:Update()
  end)
  function e:Update()
    if not self:HasFocus() then self:SetText(get()) end
  end
  return e
end

-- A number to type, from 1.
function Widgets.Number(parent, most, get, set)
  local e = Widgets.Field(parent, 50, function() return tostring(get()) end, function(text)
    local typed = tonumber(text)
    if typed and typed > 0 then set(math.min(typed, most)) end
  end)
  e:SetNumeric(true)
  e:SetMaxLetters(#tostring(most))
  e:SetJustifyH("CENTER")
  e:SetTextInsets(2, 13, 0, 0)
  return e
end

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

-- A button with words at the bottom. SetOn fills it, SetChosen draws an edge.
function Widgets.Tile(parent, text)
  local button = CreateFrame("Button", nil, parent)
  local fill = Style.Box(button, "round10", "tile")
  local edge = Style.Box(button, "edge10", "accent", "BORDER")
  edge:Hide()
  Style.Hover(button, "round10")
  button.Label = Style.Text(button, 11)
  button.Label:SetPoint("BOTTOM", 0, 9)
  button.Label:SetText(text)
  function button:SetOn(on)
    Style.Paint(fill, on and "accent" or "tile")
    Style.Paint(self.Label, on and "ink" or "muted")
  end
  function button:SetChosen(chosen)
    edge:SetShown(chosen)
    Style.Paint(self.Label, chosen and "text" or "muted")
  end
  return button
end

-- A small thing to pick, on a card. The ones that are on have an edge.
function Widgets.Chip(parent, text)
  local button = CreateFrame("Button", nil, parent)
  Style.Box(button, "round10", "well")
  local edge = Style.Box(button, "edge10", "accent", "BORDER")
  edge:Hide()
  Style.Hover(button, "round10")
  button.Label = Style.Text(button, 11)
  button.Label:SetPoint("CENTER")
  button.Label:SetText(text)
  function button:SetOn(on)
    edge:SetShown(on)
    Style.Paint(self.Label, on and "text" or "muted")
  end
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

-- A number to type, lying over a button. Enter or a click elsewhere saves, Esc takes it back.
local function numberField(button, most, get, set)
  local e = CreateFrame("EditBox", nil, button)
  e:SetAllPoints()
  e:SetAutoFocus(false)
  e:SetNumeric(true)
  e:SetMaxLetters(#tostring(most))
  e:SetJustifyH("CENTER")
  Style.Font(e, 11)
  e:SetScript("OnEditFocusGained", function()
    e:RegisterEvent("GLOBAL_MOUSE_DOWN")
    set(get())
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
    e:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    e:HighlightText(0, 0)
    local typed = tonumber(e:GetText())
    set(typed and typed > 0 and math.min(typed, most) or get())
  end)
  return e
end

-- A switch for a number: some fixed ones, and last one the player can change.
-- own() is the number on the last part, get() the one in use.
function Widgets.NumberSwitch(parent, presets, most, get, set, own)
  local options = {}
  for i, n in ipairs(presets) do options[i] = { tostring(n), n } end
  options[#options + 1] = { "", "own" }
  local f
  f = Widgets.Switch(parent, 1, options, function() return tContains(presets, get()) and get() or "own" end, function(n)
    f.Own:ClearFocus()
    set(n)
  end)
  f.Own = numberField(f.Buttons[#options], most, own, set)
  Widgets.Tooltip(f.Own, function() return ns.Copy.own, ns.Copy.ownHelp end)
  local update = f.Update
  function f:Update()
    update(self)
    if not self.Own:HasFocus() then self.Own:SetText(tostring(own())) end
    Style.Paint(self.Own, tContains(presets, get()) and "muted" or "text")
  end
  return f
end

-- So that it can be seen that an icon is a button: it lights up under the mouse and gives way when it is
-- pressed. The light is a plain frame of ours on top of the button, so it also works in combat.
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

-- usable() says if a press does anything now. Call it after Tooltip, which sets the same scripts.
function Widgets.Live(button, usable)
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
function Widgets.Wear(button, shape, region, icon, edge)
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

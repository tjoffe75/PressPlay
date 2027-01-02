local _, ns = ...

-- The row of totems, for a class that has them (see Core/Totems.lua): a button for each element, and one for all at once.
-- A left-click puts the chosen totem down, and a right-click opens a list with the others, in combat too. What stands, and
-- for how long, is drawn by the game itself, because in combat it may keep it a secret: we hand it on and never look.
local TotemRow = {}
ns.TotemRow = TotemRow
local Style, Widgets, Secure, Copy = ns.Style, ns.Widgets, ns.Secure, ns.Copy
local Totems, Needs, RoundLooks = ns.Totems, ns.Needs, ns.RoundLooks

local SIZE, GAP, ICON = RoundLooks.SMALL, 10, RoundLooks.SMALL - 6
local WIDTH, LINE, EDGE = 170, 28, 4 -- of the list

-- Minutes and seconds, and the last minute only seconds.
local formatter
local function timeFormat()
  if formatter then return formatter end
  local up, down = Enum.NumericRuleFormatRounding.Up, Enum.NumericRuleFormatRounding.Down
  formatter = C_StringUtil.CreateNumericRuleFormatter()
  formatter:SetBreakpoints({
    { threshold = 0, step = 1, rounding = up, format = "%d" },
    { threshold = 60, step = 1, rounding = up, format = "%d:%02d",
      components = { { div = 60, step = 1, rounding = down }, { mod = 60 } } },
  })
  return formatter
end

-- Words that the game counts down by itself.
local function newTimer(text)
  local timer = C_DurationUtil.CreateDurationTextBinding()
  timer:SetFontString(text)
  timer:SetFormatter(timeFormat())
  timer:SetZeroDurationText("")
  timer:SetExpiredText("")
  timer:SetUpdateInterval(0.2)
  timer:Enable()
  return timer
end

local function layer(b)
  local f = CreateFrame("Frame", nil, b)
  f:SetAllPoints()
  return f
end

local function under(f, size)
  local text = Style.Text(f, size, "white", true)
  text:SetPoint("TOP", f, "BOTTOM", 0, -3)
  return text
end

-- key is the one for its key binding, so the same button is pressed by it.
local function newButton(row, key, name, icon)
  local b = Secure.Create(ns.Keys.Name(key, Copy.keyItem:format(Copy.castKey, name)), row)
  b.key = key
  b:SetSize(SIZE, SIZE)
  RoundLooks.Disc(b, SIZE)
  b.Empty = layer(b)
  b.Icon = Style.Icon(b.Empty, ICON)
  b.Icon:SetPoint("CENTER")
  if icon then b.Icon:Set(nil, nil, icon) end
  b.Name = under(b.Empty, 11)
  return b
end

-- The list ------------------------------------------------------------------------

local function newLine(b, choice)
  local t = Widgets.Part(b.Menu, Secure.Create(nil, b.Menu))
  t.choice = choice
  t:SetSize(WIDTH - 2 * EDGE, LINE)
  t.Icon = Style.Icon(t, LINE - 8)
  t.Icon:SetPoint("LEFT", 5, 0)
  t.Label:SetPoint("LEFT", LINE + 4, 0)
  t.Label:SetText(choice.name)
  Secure.AddPick(t, b, function()
    Totems.Pick(b.element, choice)
    TotemRow.PaintChosen(b)
  end)
  return t
end

-- Those that are learned, under each other. Outside combat only.
local function fillList(b)
  local n = 0
  for _, t in ipairs(b.Menu.Tiles) do
    local spell = Needs.Best(t.choice.spells)
    Secure.Set(t, Secure.LEFT, "spell", spell)
    t:SetShown(spell ~= nil)
    if spell then
      t.Icon:Set(nil, spell)
      t:SetPoint("TOPLEFT", EDGE, -EDGE - n * LINE)
      n = n + 1
    end
  end
  b.Menu:SetSize(WIDTH, n * LINE + 2 * EDGE)
end

-- The buttons ----------------------------------------------------------------------

local function newElement(row, element)
  local b = newButton(row, element.key .. "_totem", Copy.totem:format(element.name))
  b.element = element
  b.Name:SetText(element.name)
  b.Icon:SetDesaturated(true)
  b.Icon:SetAlpha(0.6)
  -- The same place for what stands. Only one of the two is seen at a time.
  b.Standing = layer(b)
  b.Now = Style.Icon(b.Standing, ICON)
  b.Now:SetAllPoints(b.Icon)
  Style.Picture(b.Standing, SIZE + 2, "ring1", "accent", "OVERLAY"):SetPoint("CENTER")
  b.Time = under(b.Standing, 12)
  b.Timer = newTimer(b.Time)
  b.Menu = Secure.AddMenu(row, b)
  Style.Shadow(b.Menu)
  Style.Box(b.Menu, "round10", "panel")
  b.Menu.Tiles = {}
  for i, choice in ipairs(element.choices) do b.Menu.Tiles[i] = newLine(b, choice) end
  Widgets.Tooltip(b, function()
    return Copy.totem:format(element.name), ns.Keys.With(Copy.leftClick:format(b.chosen.name), b.key),
      Copy.rightClick:format(Copy.pickOther)
  end)
  return b
end

local function newCall(row, call)
  local b = newButton(row, call.key, call.name, call.icon)
  b.Name:SetText(call.short)
  Widgets.Tooltip(b, function() return call.name, ns.Keys.With(Copy.leftClick:format(call.does), b.key) end)
  return b
end

-- Under the words of the big button, or under the bar. In Free it can be moved by itself.
local function home(row)
  local look = ns.BigButton.look
  local below = look and look.BELOW
  row:SetPoint("TOP", below and ns.BigButton.action or ns.BigButton.holder, "BOTTOM", 0, -(below or 12))
end
local function isAlone() return ns.DB.ui.look == "free" end

-- Once, and only for a class with totems.
function TotemRow.Build(holder)
  if not Totems.Any() then return end
  local row = Secure.MenuHome(holder)
  TotemRow.row = row
  row:SetIgnoreParentAlpha(true) -- of use in combat
  row.Buttons = {}
  for i, element in ipairs(ns.Class.totems) do row.Buttons[i] = newElement(row, element) end
  row.All = { unpack(row.Buttons) }
  if ns.Class.totems.call then
    row.Call = newCall(row, ns.Class.totems.call)
    row.All[#row.All + 1] = row.Call
  end
  for _, b in ipairs(row.All) do
    ns.Feedback.Add(b)
    ns.Feedback.Wear(b, "round", b, b.Icon)
  end
  row:SetClampRectInsets(0, 0, 0, -18) -- with the words
  ns.Move.Add(row, Totems.Title(), "totem", home, isAlone)
end

-- Which one a left-click puts down. It may change in combat.
function TotemRow.PaintChosen(b)
  local spell, chosen = Totems.Spell(b.element)
  b.chosen = chosen
  if spell then b.Icon:Set(nil, spell) end
  for _, t in ipairs(b.Menu.Tiles) do t:SetOn(t.choice == chosen) end
end

-- What stands now. The game says when that has changed.
function TotemRow.Paint()
  if not TotemRow.row then return end
  for _, b in ipairs(TotemRow.row.Buttons) do
    local time, icon = ns.Game.Totem(b.element.slot)
    local none = time:IsZero()
    b.Now:SetTexture(icon)
    b.Standing:SetAlphaFromBoolean(none, 0, 1)
    b.Empty:SetAlphaFromBoolean(none, 1, 0)
    b.Timer:SetDuration(time)
  end
end

-- The lists open downwards, or upwards when there is no room. The row may have been moved. Outside combat only.
function TotemRow.PlaceLists()
  local row = TotemRow.row
  for _, b in ipairs(row and row.Buttons or {}) do
    local up = (row:GetBottom() or 0) < b.Menu:GetHeight() + 24
    b.Menu:ClearAllPoints()
    if up then b.Menu:SetPoint("BOTTOM", b, "TOP", 0, 8) else b.Menu:SetPoint("TOP", b, "BOTTOM", 0, -20) end
  end
end

-- After something was learned, and when the look or a setting has changed.
TotemRow.Refresh = ns.Combat.Guard(function()
  local row, n = TotemRow.row, 0
  if not row then return end
  for _, b in ipairs(row.All) do
    local spell
    if b.element then spell = Totems.Spell(b.element) else spell = Totems.Call() end
    Secure.Set(b, Secure.LEFT, "spell", spell)
    b:SetShown(spell ~= nil)
    if spell then
      b:SetPoint("LEFT", n * (SIZE + GAP), 0)
      n = n + 1
    end
    if b.element then
      fillList(b)
      TotemRow.PaintChosen(b)
    end
  end
  row:SetSize(math.max(1, n * (SIZE + GAP) - GAP), SIZE)
  row:SetShown(n > 0 and Totems.Shown())
  TotemRow.PlaceLists()
  TotemRow.Paint()
end)

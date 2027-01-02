local _, ns = ...

-- Look "bar": everything in one row, with words.
local Style, Copy, Wear = ns.Style, ns.Copy, ns.Feedback.Wear
local Look = { label = "Bar" }
ns.BigButton.RegisterLook("bar", Look)

local HEIGHT, ACTION, CELL, SIDE, PAD = 60, 134, 48, 64, 7
local WORDS = ACTION - 49 -- what the icon leaves for the words

-- icon is Style.Icon, or Style.Split for two things at once.
local function cell(parent, action, i, icon)
  local c = CreateFrame("Frame", nil, parent)
  c:SetSize(CELL, HEIGHT - 2 * PAD)
  c:SetPoint("LEFT", action, "RIGHT", PAD + (i - 1) * CELL, 0)
  c.Plate = Style.Box(c, "round10", "tile") -- so that each of them looks like the button it is
  c.Plate:ClearAllPoints()
  c.Plate:SetPoint("TOPLEFT", 2, 0)
  c.Plate:SetPoint("BOTTOMRIGHT", -2, 0)
  c.Back = Style.Picture(c, 30, "disc", "empty", "BORDER")
  c.Back:SetPoint("TOP", 0, -3)
  c.Icon = icon(c, 25)
  c.Icon:SetPoint("CENTER", c.Back)
  c.Text = Style.Text(c, 9, "muted")
  c.Text:SetPoint("BOTTOM", 0, 2)
  return c
end

function Look.Build(holder, action)
  local f = CreateFrame("Frame", nil, holder)
  f:SetAllPoints(holder)
  f:SetFrameLevel(holder:GetFrameLevel())
  Style.Shadow(f)
  Style.Box(f, "round16", "panel")

  local a = CreateFrame("Frame", nil, f)
  a:SetAllPoints(action)
  a:SetFrameLevel(action:GetFrameLevel() + 1)
  Style.Box(a, "round10", "accent")
  a.Icon = Style.Icon(a, 28)
  a.Icon:SetPoint("LEFT", 7, 0)
  a.Done = Style.Picture(a, 22, "check", "ink")
  a.Done:SetPoint("CENTER", a.Icon)
  a.Over = Style.Text(a, 11, "ink")
  a.Over:SetPoint("TOPLEFT", a.Icon, "TOPRIGHT", 8, 1)
  a.Over:SetWidth(WORDS)
  a.Over:SetJustifyH("LEFT")
  a.Over:SetWordWrap(false)
  a.Label = Style.Text(a, 14, "ink")
  a.Label:SetWidth(WORDS) -- a longer name is cut off
  a.Label:SetJustifyH("LEFT")
  a.Label:SetWordWrap(false)
  f.Action = a

  f.Cells = {}
  for i = 1, #ns.Class.needs do f.Cells[i] = cell(f, action, i, Style.Icon) end
  f.Extras = {} -- after them, for things used together and single spells
  for _, list in ipairs({ ns.SmallButtons.combos, ns.SmallButtons.extras }) do
    for _, button in ipairs(list) do
      local c = cell(f, action, 1, button.parts and Style.Split or Style.Icon)
      c.button, f.Extras[#f.Extras + 1] = button, c
      c.Text:SetText(button.need.short)
      c:SetIgnoreParentAlpha(button.need.inCombat == true)
    end
  end
  if ns.Class.counter then f.Counter = cell(f, action, 1, Style.Icon) end

  local side = ns.Classes.side
  if not side then return f end
  local t = CreateFrame("Frame", nil, f)
  f.Side = t
  t:SetAllPoints(ns.BigButton.side)
  Style.Box(t, "round10", "tile")
  t.Icon = Style.Picture(t, 18, side.button.picture, "accent")
  t.Icon:SetPoint("TOP", 0, -8)
  local label = Style.Text(t, 11, "text")
  label:SetPoint("BOTTOM", 0, 6)
  label:SetText(side.button.label)
  return f
end

-- The bar is as long as the number of things the player can keep ready.
local function resize(n)
  local side = ns.BigButton.SideShown() and SIDE + PAD or 0
  ns.BigButton.holder:SetSize(PAD + ACTION + PAD + n * CELL + PAD + side, HEIGHT)
end

-- The class's own button is at the right end, or at the left one when it is swapped.
function Look.Layout(_, action, side)
  local swap = ns.DB.ui.swap
  resize(#ns.Class.needs)
  action:ClearAllPoints()
  action:SetPoint("LEFT", PAD + (swap and side:IsShown() and SIDE + PAD or 0), 0)
  action:SetSize(ACTION, HEIGHT - 2 * PAD)
  side:ClearAllPoints()
  side:SetPoint(swap and "LEFT" or "RIGHT", swap and PAD or -PAD, 0)
  side:SetSize(SIDE, HEIGHT - 2 * PAD)
  Wear(action, "box", action, Look.frame.Action.Icon, "text") -- it has the accent color itself
  if Look.frame.Side then
    Look.frame.Side:SetShown(side:IsShown())
    Wear(side, "box", side, Look.frame.Side.Icon)
  end
end

local function paintCell(c, state, following)
  c.Icon:Set(state.item, state.spell, state.icon)
  c.Icon:SetDesaturated(not state.met)
  c.Text:SetText(state.progress and state.have or state.short)
  Style.Paint(c.Back, Style.StateColor(state, following))
end

-- Lays each button over the cell of its need. A cell moves when something before it is turned off.
-- A button that stays is never hidden on the way: the light under the mouse, or a press, would be lost.
local function cover(buttons, cells, states)
  for _, b in ipairs(buttons) do
    local found = false
    for i, state in ipairs(states) do
      if state.key == b.need.key then
        b:ClearAllPoints()
        b:SetAllPoints(cells[i])
        b:SetFrameLevel(cells[i]:GetFrameLevel() + 2)
        b:Show()
        found, b.cell = true, cells[i]
        Wear(b, "box", cells[i].Plate, cells[i].Icon)
      end
    end
    if not found then b:Hide() end
  end
end

-- Every cell can be clicked. Those with something from the bags also show its icon and number.
local function placeSmall(cells, states)
  for _, c in ipairs(cells) do
    c.button = nil
    c:SetIgnoreParentAlpha(false)
  end
  cover(ns.SmallButtons.casts, cells, states)
  cover(ns.SmallButtons.list, cells, states)
  for _, b in ipairs(ns.SmallButtons.list) do
    if b:IsShown() then
      b.cell.button = b
      b.cell:SetIgnoreParentAlpha(b.need.inCombat == true)
    end
  end
end

-- Those come after the n cells of the needs. Gives back how many cells there are then.
local function placeExtras(n)
  for _, c in ipairs(Look.frame.Extras) do
    local b = c.button
    local on = ns.SmallButtons.Wanted(b)
    c:SetShown(on)
    b:SetShown(on)
    if on then
      c:SetPoint("LEFT", ns.BigButton.action, "RIGHT", PAD + n * CELL, 0)
      b:ClearAllPoints()
      b:SetAllPoints(c)
      b:SetFrameLevel(c:GetFrameLevel() + 2)
      Wear(b, "box", c.Plate, c.Icon)
      n = n + 1
    end
  end
  local counter = Look.frame.Counter
  if not counter then return n end
  counter:SetShown(ns.Counter.Shown())
  counter:SetPoint("LEFT", ns.BigButton.action, "RIGHT", PAD + n * CELL, 0)
  return counter:IsShown() and n + 1 or n
end

-- How long the one who got it still has it, in place of the number. The name is under the mouse.
local function paintGiven(c)
  local who, left, soon = ns.Given.Now(c.button.need)
  if who then c.Text:SetText(Copy.minutes:format(left)) end
  Style.Paint(c.Text, soon and "next" or "muted")
end

function Look.PaintSmall()
  for _, list in ipairs({ Look.frame.Cells, Look.frame.Extras }) do
    for _, c in ipairs(list) do
      if c.button then
        ns.SmallButtons.Paint(c.Icon, c.button)
        if c.button.count then c.Text:SetText(c.button.count) end
        if c.button.mark or c.marked then Style.Paint(c.Back, c.button.mark or "empty") end
        c.marked = c.button.mark
        paintGiven(c)
      end
    end
  end
  if Look.frame.Counter then ns.Counter.Paint(Look.frame.Counter, "muted") end
end

-- Without those whose button the player has hidden.
local function notHidden(states)
  local list = {}
  for _, state in ipairs(states) do
    if not ns.SmallButtons.Hidden(state.key) then list[#list + 1] = state end
  end
  return list
end

-- The big button. shown: what its icon and its words are about, or nil when all is done.
local function paintAction(shown, label)
  local a = Look.frame.Action
  a.Icon:SetShown(shown ~= nil)
  a.Done:SetShown(shown == nil)
  if shown then a.Icon:Set(shown.item, shown.spell, shown.icon) end
  a.Over:SetText(shown and (shown.brief or shown.progress or Copy.next) or "")
  a.Label:SetText(shown and shown.short or label)
  a.Label:ClearAllPoints()
  if shown then
    a.Label:SetPoint("BOTTOMLEFT", a.Icon, "BOTTOMRIGHT", 8, -1)
  else
    a.Label:SetPoint("LEFT", a.Icon, "RIGHT", 8, 0)
  end
end

-- No cell is shown, hidden or moved here: they hold the buttons, which the game has locked.
function Look.PaintFight(state, label)
  for _, c in ipairs(Look.frame.Cells) do
    if c.key == state.key then paintCell(c, state, state) end
  end
  paintAction(state, label)
end

-- The button says it in short: the cell of the need has the number, and the tooltip the rest.
function Look.Paint(all, following, label)
  local f, states = Look.frame, notHidden(all)
  resize(placeExtras(#states))
  for i, c in ipairs(f.Cells) do
    local state = states[i]
    c.key = state and state.key
    c:SetShown(state ~= nil)
    if state then paintCell(c, state, following) end
  end
  placeSmall(f.Cells, states)
  Look.PaintSmall()
  paintAction(following, label)
end

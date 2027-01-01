local _, ns = ...

-- Look "ring": a round button. The ring has one part for each thing to keep ready.
local Style, Wear = ns.Style, ns.Live.Wear
local Look = { label = "Button" }
ns.Button.RegisterLook("ring", Look)

local SIZE, SMALL, SPACE, STEP = 84, 38, 12, 45

local function round(parent, size)
  Style.Picture(parent, size * 1.3, "glow", "shadow", "BACKGROUND"):SetPoint("CENTER", 0, -3)
  Style.Picture(parent, size, "disc", "panel", "BORDER"):SetPoint("CENTER")
end

-- Water, food or the like: a small round button with the number in the bags.
local function quickButton(f, button)
  local q = CreateFrame("Frame", nil, f)
  q:SetAllPoints(button)
  q:SetFrameLevel(button:GetFrameLevel() + 1)
  round(q, SMALL)
  q.Icon = Style.Icon(q, SMALL - 6)
  q.Icon:SetPoint("CENTER")
  q.Count = Style.Text(q, 12, "white", true)
  q.Count:SetPoint("BOTTOMRIGHT", 3, -2)
  q.button = button
  q:SetIgnoreParentAlpha(button.need.inCombat == true)
  return q
end

function Look.PaintQuick()
  for _, q in ipairs(Look.frame.Quick) do
    ns.Quick.Paint(q.Icon, q.button)
    q.Count:SetText(q.button.count)
  end
end

function Look.Build(holder, action)
  local f = CreateFrame("Frame", nil, holder)
  f:SetAllPoints(action)
  f:SetFrameLevel(action:GetFrameLevel() + 1)
  round(f, SIZE)
  f.Icon = Style.Icon(f, 54)
  f.Icon:SetPoint("CENTER")
  f.Done = Style.Picture(f, 36, "check", "accent")
  f.Done:SetPoint("CENTER")
  f.Ring = Style.Ring(f, SIZE - 2)
  f.Label = Style.Text(f, 14, "white", true)
  f.Label:SetPoint("TOP", f, "BOTTOM", 0, -7)
  f.Note = Style.Text(f, 12, "white", true)
  f.Note:SetPoint("TOP", f.Label, "BOTTOM", 0, -3)
  f.Note:SetAlpha(0.8)

  f.Quick = {}
  for i, button in ipairs(ns.Quick.list) do f.Quick[i] = quickButton(f, button) end

  local side = ns.Classes.side
  if not side then return f end
  local s = CreateFrame("Frame", nil, f)
  f.Side = s
  s:SetAllPoints(ns.Button.side)
  round(s, SMALL)
  s.Icon = Style.Picture(s, 18, side.button.picture, "accent")
  s.Icon:SetPoint("CENTER")
  local label = Style.Text(s, 11, "white", true)
  label:SetPoint("TOP", s, "BOTTOM", 0, -4)
  label:SetText(side.button.label)
  return f
end

local function wanted()
  local list = {}
  for _, b in ipairs(ns.Quick.list) do
    if ns.Quick.Wanted(b) then list[#list + 1] = b else b:Hide() end
  end
  return list
end

-- A new spell may add a small button. Moving everything is slow, so it is only done then.
local function outOfDate()
  for _, b in ipairs(ns.Quick.list) do
    if b:IsShown() ~= ns.Quick.Wanted(b) then return true end
  end
  return false
end

-- The small buttons stand in a column beside the ring, with its middle at the middle of the ring.
local function column(action, list)
  local from, to, x = "LEFT", "RIGHT", SPACE
  if ns.DB.ui.swap then from, to, x = to, from, -x end
  for i, b in ipairs(list) do
    b:ClearAllPoints()
    b:SetPoint(from, action, to, x, ((#list + 1) / 2 - i) * STEP)
    b:SetSize(SMALL, SMALL)
    b:Show()
  end
  for _, q in ipairs(Look.frame.Quick) do
    q:SetShown(q.button:IsShown())
    Wear(q.button, "round", q.button, q.Icon)
  end
end

-- The class's own button to the left, the ring in the middle and the small buttons to the right. Or swapped.
function Look.Layout(holder, action, side)
  local edge, x = "LEFT", 1
  if ns.DB.ui.swap then edge, x = "RIGHT", -1 end
  local room = side:IsShown() and SMALL + SPACE or 0
  local quick = wanted()
  local n = #quick
  holder:SetSize(room + SIZE + (n > 0 and SPACE + SMALL or 0), math.max(SIZE, (n - 1) * STEP + SMALL))
  action:ClearAllPoints()
  action:SetPoint(edge, x * room, 0)
  action:SetSize(SIZE, SIZE)
  side:ClearAllPoints()
  side:SetPoint(edge)
  side:SetSize(SMALL, SMALL)
  Wear(action, "round", action, Look.frame.Icon)
  if Look.frame.Side then
    Look.frame.Side:SetShown(side:IsShown())
    Wear(side, "round", side, Look.frame.Side.Icon)
  end
  column(action, quick)
end

function Look.Paint(states, following, label, note)
  local f, names = Look.frame, {}
  for i, state in ipairs(states) do names[i] = Style.StateColor(state, following) end
  f.Ring:Show(names)
  f.Icon:SetShown(following ~= nil)
  f.Done:SetShown(following == nil)
  if following then f.Icon:Set(following.item, following.spell, following.icon) end
  if outOfDate() then Look.Layout(ns.Button.holder, ns.Button.action, ns.Button.side) end
  Look.PaintQuick()
  f.Label:SetText(label)
  f.Note:SetText(note)
end

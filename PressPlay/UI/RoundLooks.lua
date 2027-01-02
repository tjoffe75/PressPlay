local _, ns = ...

-- What the round looks share: the big button in its ring, the small ones, and how they are painted. A look only
-- says where they stand.
local Style, Wear = ns.Style, ns.Feedback.Wear
local RoundLooks = { SIZE = 84, SMALL = 38, SPACE = 12 }
ns.RoundLooks = RoundLooks
local SIZE, SMALL = RoundLooks.SIZE, RoundLooks.SMALL

function RoundLooks.Disc(parent, size)
  Style.Picture(parent, size * 1.3, "glow", "shadow", "BACKGROUND"):SetPoint("CENTER", 0, -3)
  Style.Picture(parent, size, "disc", "panel", "BORDER"):SetPoint("CENTER")
end

-- Water, food or the like: a small round button with the number in the bags.
local function smallButton(f, button)
  local q = CreateFrame("Frame", nil, f)
  q:SetAllPoints(button)
  q:SetFrameLevel(button:GetFrameLevel() + 1)
  RoundLooks.Disc(q, SMALL)
  q.Icon = (button.parts and Style.Split or Style.Icon)(q, SMALL - 6)
  q.Icon:SetPoint("CENTER")
  q.Count = Style.Text(q, 12, "white", true)
  q.Count:SetPoint("BOTTOMRIGHT", 3, -2)
  q.button = button
  q:SetIgnoreParentAlpha(button.need.inCombat == true)
  return q
end

-- A ring in a color that says how it is, for a button that has a mark.
local function paintMark(q)
  local mark = q.button.mark
  if not mark and not q.Mark then return end
  q.Mark = q.Mark or Style.Picture(q, SMALL + 2, "ring1", mark, "OVERLAY")
  q.Mark:SetPoint("CENTER")
  q.Mark:SetShown(mark ~= nil)
  if mark then Style.Paint(q.Mark, mark) end
end

-- Who has what the player gave away, and for how long, beside its small button. On the outer side.
local function paintGiven(q)
  local who, left, soon = ns.Given.Now(q.button.need)
  if who and not q.Who then
    q.Who, q.Left = Style.Text(q, 12, "white", true), Style.Text(q, 11, "white", true)
    q.Who:SetWordWrap(false)
  end
  if not q.Who then return end
  q.Who:SetShown(who ~= nil)
  q.Left:SetShown(who ~= nil)
  if not who then return end
  local swapped = ns.DB.ui.swap and ns.DB.ui.look == "circle"
  local from, to, x = "LEFT", "RIGHT", 12
  if swapped then from, to, x = "RIGHT", "LEFT", -8 end
  q.Who:ClearAllPoints()
  q.Who:SetPoint("BOTTOM" .. from, q, to, x, 0)
  q.Left:ClearAllPoints()
  q.Left:SetPoint("TOP" .. from, q, to, x, -1)
  q.Who:SetText(who)
  q.Left:SetText(ns.Copy.minutes:format(left))
  Style.Paint(q.Left, soon and "next" or "white")
end

local function build(holder, action)
  local f = CreateFrame("Frame", nil, holder)
  f:SetAllPoints(action)
  f:SetFrameLevel(action:GetFrameLevel() + 1)
  RoundLooks.Disc(f, SIZE)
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

  f.Buttons = {}
  for _, list in ipairs({ ns.SmallButtons.list, ns.SmallButtons.combos, ns.SmallButtons.extras }) do
    for _, button in ipairs(list) do f.Buttons[#f.Buttons + 1] = smallButton(f, button) end
  end
  f.Counter = ns.Counter.Build(f)

  local side = ns.Classes.side
  if not side then return f end
  local s = CreateFrame("Frame", nil, f)
  f.Side = s
  s:SetAllPoints(ns.BigButton.side)
  RoundLooks.Disc(s, SMALL)
  s.Icon = Style.Picture(s, 18, side.button.picture, "accent")
  s.Icon:SetPoint("CENTER")
  local label = Style.Text(s, 11, "white", true)
  label:SetPoint("TOP", s, "BOTTOM", 0, -4)
  label:SetText(side.button.label)
  return f
end

-- Of these small buttons, the ones to show. The others are hidden.
function RoundLooks.Wanted(buttons)
  local list = {}
  for _, b in ipairs(buttons) do
    if ns.SmallButtons.Wanted(b) then list[#list + 1] = b else b:Hide() end
  end
  return list
end

-- A new spell may add a small button. Moving everything is slow, so it is only done then.
local function outOfDate(f)
  if f.Counter and f.Counter:IsShown() ~= ns.Counter.Shown() then return true end
  for _, b in ipairs(ns.SmallButtons.column) do
    if b:IsShown() ~= ns.SmallButtons.Wanted(b) then return true end
  end
  return false
end

-- Puts a button with its middle at x, y from the middle of another frame.
function RoundLooks.Put(b, size, at, x, y)
  b:ClearAllPoints()
  b:SetPoint("CENTER", at, "CENTER", x, y)
  b:SetSize(size, size)
  b:Show()
end

-- A round look. arrange(frame, holder, action, side) places the buttons.
function RoundLooks.Look(name, label, arrange)
  local Look = { label = label, Build = build, BELOW = 48 }
  ns.BigButton.RegisterLook(name, Look)

  function Look.PaintSmall()
    for _, q in ipairs(Look.frame.Buttons) do
      q:SetShown(q.button:IsShown()) -- the picture is always there together with its button
      ns.SmallButtons.Paint(q.Icon, q.button)
      q.Count:SetText(q.button.count or "")
      if q.button.need.leaves then paintGiven(q) end
      paintMark(q)
    end
    if Look.frame.Counter then ns.Counter.Paint(Look.frame.Counter, "white") end
  end

  function Look.Layout(holder, action, side)
    local f = Look.frame
    arrange(f, holder, action, side)
    if f.Counter then f.Counter:SetShown(ns.Counter.Shown()) end
    Wear(action, "round", action, f.Icon)
    if f.Side then
      f.Side:SetShown(side:IsShown())
      Wear(side, "round", side, f.Side.Icon)
    end
    for _, q in ipairs(f.Buttons) do Wear(q.button, "round", q.button, q.Icon) end
    Look.PaintSmall()
  end

  local function write(text, note)
    Look.frame.Label:SetText(text)
    Look.frame.Note:SetText(note)
  end

  function Look.PaintFight(state, text, note)
    local f = Look.frame
    f.Ring:Show({ Style.StateColor(state, state) })
    f.Icon:Show()
    f.Done:Hide()
    f.Icon:Set(nil, state.spell, state.icon)
    write(text, note)
  end

  function Look.Paint(states, following, text, note)
    local f, names = Look.frame, {}
    for i, state in ipairs(states) do names[i] = Style.StateColor(state, following) end
    f.Ring:Show(names)
    f.Icon:SetShown(following ~= nil)
    f.Done:SetShown(following == nil)
    if following then f.Icon:Set(following.item, following.spell, following.icon) end
    if outOfDate(f) then Look.Layout(ns.BigButton.holder, ns.BigButton.action, ns.BigButton.side) end
    Look.PaintSmall()
    write(text, note)
  end
  return Look
end

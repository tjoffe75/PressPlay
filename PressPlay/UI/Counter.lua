local _, ns = ...

-- How many the player has of one thing that is always good to know, such as what many spells use up: an icon and a number.
-- It is no button. A class names it:
--   counter = { item, name, icon, spells, slot, low }   spells: it is there once one of these is learned
--     slot   in place of item: what the player has on there now, such as 0 for arrows
--     low    optional: with this many or less the number is red
-- Each look has its own place for it.
local Counter = {}
ns.Counter = Counter
local Style, Needs = ns.Style, ns.Needs

local WIDE, HIGH, ICON = 50, 26, 20
local WIDER = 66 -- with room for four digits

function Counter.Title() return ns.Class.counter and ns.Class.counter.name end

function Counter.Shown()
  local own = ns.Class.counter
  return own ~= nil and not ns.DB.ui.hide.counter and Needs.Best(own.spells) ~= nil
end

-- Can it become another thing when the player puts something else on?
function Counter.Follows() return ns.Class.counter ~= nil and ns.Class.counter.slot ~= nil end

-- For the round looks. Nil for a class without one.
function Counter.Build(parent)
  if not ns.Class.counter then return end
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(ns.Class.counter.slot and WIDER or WIDE, HIGH)
  Style.Picture(f, HIGH, "disc", "panel", "BORDER"):SetPoint("LEFT")
  f.Icon = Style.Icon(f, ICON)
  f.Icon:SetPoint("CENTER", f, "LEFT", HIGH / 2, 0)
  f.Text = Style.Text(f, 13, "white", true)
  f.Text:SetPoint("LEFT", HIGH + 4, 0)
  return f
end

-- f has an Icon and a Text, which has this color when there is no need to worry. What the game hides in combat stays as it was.
function Counter.Paint(f, color)
  local own = ns.Class.counter
  local item, n, hidden = own.item, 0, false
  if own.slot then item = ns.Game.Worn(own.slot) end
  if item then n, hidden = ns.Game.Count(item) end
  if hidden or f.number == n and f.item == item then return end
  f.number, f.item = n, item
  f.Icon:Set(item, nil, own.icon)
  Style.Paint(f.Text, n <= (own.low or -1) and "bad" or color)
  f.Icon:SetDesaturated(n == 0)
  f.Text:SetText(n)
end

local _, ns = ...

-- How many the player has of one thing that is always good to know, such as what many spells use up: an icon and a number.
-- It is no button. A class names it:
--   counter = { item, name, icon, spells }   spells: it is there once one of these is learned
-- Each look has its own place for it.
local Counter = {}
ns.Counter = Counter
local Style, Needs = ns.Style, ns.Needs

local WIDE, HIGH, ICON = 50, 26, 20

function Counter.Title() return ns.Class.counter and ns.Class.counter.name end

function Counter.Shown()
  local own = ns.Class.counter
  return own ~= nil and not ns.DB.ui.hide.counter and Needs.Best(own.spells) ~= nil
end

-- For the round looks. Nil for a class without one.
function Counter.Build(parent)
  if not ns.Class.counter then return end
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(WIDE, HIGH)
  Style.Picture(f, HIGH, "disc", "panel", "BORDER"):SetPoint("LEFT")
  f.Icon = Style.Icon(f, ICON)
  f.Icon:SetPoint("CENTER", f, "LEFT", HIGH / 2, 0)
  f.Text = Style.Text(f, 13, "white", true)
  f.Text:SetPoint("LEFT", HIGH + 4, 0)
  return f
end

-- f has an Icon and a Text. What the game hides in combat stays as it was.
function Counter.Paint(f)
  local own = ns.Class.counter
  local n, hidden = Needs.api.Count(own.item)
  if hidden or f.number == n then return end
  f.number = n
  f.Icon:Set(own.item, nil, own.icon)
  f.Icon:SetDesaturated(n == 0)
  f.Text:SetText(n)
end

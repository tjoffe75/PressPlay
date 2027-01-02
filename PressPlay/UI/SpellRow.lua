local _, ns = ...

-- A row of buttons with a spell for each click, such as the cities of a mage. The class only gives the list, and it can
-- stand in a window of the class, or be there always as round buttons (see Spells in Core/Classes.lua). The list:
--   tiles    { name, icon, spells = { left, right }, does = { left, right } }: the ranks for each click, and the words for it
--     keys       optional, { left, right }: the key bindings, for the words
--     onTarget   optional: on the player's target, or on the player
--     inCombat   optional: it is of use in combat too, so it is not dimmed
--     On         optional, a function: has the player this one now? Then it has a ring
--   costs    optional, { [1 or 2] = { item, name } }: what each click uses up. How many are left stands under the row
--   none     optional: the words when nothing is learned
--   window   optional: the last button of the round row opens the window of the class
local SpellRow = {}
ns.SpellRow = SpellRow
local Style, Widgets, Copy, Secure = ns.Style, ns.Widgets, ns.Copy, ns.Secure
local Needs, RoundLooks = ns.Needs, ns.RoundLooks

-- Those in a window have the size of the buttons in the game's own action bars.
SpellRow.WINDOW = { size = 36, icon = 36, gap = 4, pad = 6 }
SpellRow.ROUND = { size = RoundLooks.SMALL, icon = RoundLooks.SMALL - 6, gap = 8, pad = 0, round = true }
local COST, COSTGAP, COSTS = 14, 4, 18 -- the small icons of what it uses up, between them, and the height of their line

-- The words for one click: what it does, how many it can still be done, and its key.
local function help(b, mouse, line)
  local tile, cost = b.tile, b.row.list.costs and b.row.list.costs[mouse]
  local ranks, does = tile.spells[mouse], tile.does[mouse]
  if mouse == Secure.RIGHT and not b.casts[mouse] then return line:format(Copy.unlearned:format(does)) end
  local left = cost and ns.Reagents.Left(cost.item, b.casts[mouse] or ranks[1])
  local text = line:format(left and Copy.costs:format(does, left, cost.name) or does)
  return tile.keys and ns.Keys.With(text, tile.keys[mouse]) or text
end

local function newTile(f, tile)
  local b, kind = Secure.Create(nil, f), f.kind
  b.row, b.tile, b.casts = f, tile, {}
  b:SetSize(kind.size, kind.size)
  if kind.round then RoundLooks.Disc(b, kind.size) end
  local icon = Style.Icon(b, kind.icon)
  icon:SetPoint("CENTER")
  icon:Set(nil, tile.spells[1][1], tile.icon)
  if tile.On then
    b.Ring = Style.Picture(b, kind.size + 6, "ring1", "accent", "OVERLAY")
    b.Ring:SetPoint("CENTER")
  end
  Widgets.Tooltip(b, function()
    return tile.name, help(b, Secure.LEFT, Copy.leftClick), help(b, Secure.RIGHT, Copy.rightClick)
  end)
  ns.Feedback.Add(b, kind.round and not tile.inCombat and ns.BigButton.Free or nil)
  ns.Feedback.Wear(b, "round", b, icon)
  b:SetIgnoreParentAlpha(tile.inCombat == true)
  return b
end

-- The icon of what a click uses up, and how many are left.
local function newCost(f, cost)
  local r = CreateFrame("Frame", nil, f)
  r:SetSize(COST + 24, COST)
  r.item = cost.item
  local icon = Style.Icon(r, COST)
  icon:SetPoint("LEFT")
  icon:Set(cost.item)
  r.Text = Style.Text(r, 11, "text", f.kind.round)
  r.Text:SetPoint("LEFT", icon, "RIGHT", 4, 0)
  return r
end

-- The way to the window of the class, when the row has taken the place of its button.
local function newOpener(f)
  local side, b = ns.Classes.side, CreateFrame("Button", nil, f)
  b:SetSize(f.kind.size, f.kind.size)
  RoundLooks.Disc(b, f.kind.size)
  local icon = Style.Picture(b, 18, side.button.picture, "accent")
  icon:SetPoint("CENTER")
  b:SetScript("OnClick", function() side.Toggle() end)
  Widgets.Tooltip(b, function() return side.button.label end)
  ns.Feedback.Add(b, ns.BigButton.Free)
  ns.Feedback.Wear(b, "round", b, icon)
  return b
end

-- Puts the buttons in the frame f. kind is SpellRow.WINDOW or SpellRow.ROUND.
function SpellRow.Build(f, kind, list)
  f.kind, f.list, f.Tiles, f.Costs = kind, list, {}, {}
  for i, tile in ipairs(list.tiles) do f.Tiles[i] = newTile(f, tile) end
  for mouse, cost in pairs(list.costs or {}) do f.Costs[mouse] = newCost(f, cost) end
  if kind.round and list.window then f.Open = newOpener(f) end
  if list.none then
    f.None = Style.Text(f, 11, "muted")
    f.None:SetPoint("CENTER")
    f.None:SetText(list.none)
  end
  return f
end

-- Gives both clicks their spell. False when none of them is learned.
local function arm(b)
  for mouse = Secure.LEFT, Secure.RIGHT do
    local spell = Needs.Best(b.tile.spells[mouse])
    b.casts[mouse] = spell
    if spell and b.tile.onTarget then
      Secure.Set(b, mouse, Needs.OnTarget(spell))
    else
      Secure.Set(b, mouse, "spell", spell)
    end
  end
  local shown = b.casts[1] ~= nil or b.casts[2] ~= nil
  b:SetShown(shown)
  return shown
end

-- What may change in combat too: the numbers and the rings. What is on the player is hidden then.
local function paint(f)
  for _, r in pairs(f.Costs) do
    local left = r.spell and ns.Reagents.Left(r.item, r.spell)
    r.left = left
    if left then
      r.Text:SetText(left)
      Style.Paint(r.Text, left > 0 and (f.kind.round and "white" or "text") or "next")
    end
  end
  for _, b in ipairs(f.Tiles) do
    if b.Ring then b.Ring:SetShown(ns.BigButton.Free() and b.tile.On()) end
  end
end

-- The line under the buttons. Each is only there when the player has learned such a spell and it costs something.
-- Gives back how wide the line is, or 0 without one.
local function placeCosts(f)
  local x = 0
  for mouse = Secure.LEFT, Secure.RIGHT do
    local r = f.Costs[mouse]
    if r then
      r:SetShown(r.left ~= nil)
      if r.left then
        r:SetPoint("BOTTOMLEFT", f.kind.pad + x, f.kind.pad)
        x = x + r:GetWidth() + COSTGAP
      end
    end
  end
  return math.max(0, x - COSTGAP)
end

-- As long and as high as what is in it. n: how many buttons there are.
local function fit(f, n)
  local pad, costs = f.kind.pad, placeCosts(f)
  local inside = n * (f.kind.size + f.kind.gap) - f.kind.gap
  if n == 0 then inside = f.None and f.None:GetStringWidth() + 12 or f.kind.size end
  f:SetSize(math.max(inside, costs) + 2 * pad, f.kind.size + 2 * pad + (costs > 0 and COSTS or 0))
end

-- Shows what is learned, side by side, and makes the frame as long as that. Gives back how many they are. Outside combat only.
function SpellRow.Fill(f)
  local n, pad, step = 0, f.kind.pad, f.kind.size + f.kind.gap
  local function put(b)
    if b.place ~= n then -- moving is slow
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", pad + n * step, -pad)
      b.place = n
    end
    n = n + 1
  end
  for _, r in pairs(f.Costs) do r.spell = nil end
  for _, b in ipairs(f.Tiles) do
    if arm(b) then
      put(b)
      for mouse, r in pairs(f.Costs) do r.spell = b.casts[mouse] or r.spell end
    end
  end
  local learned = n
  if f.Open then put(f.Open) end
  if f.None then f.None:SetShown(n == 0) end
  paint(f)
  fit(f, n)
  return learned
end

-- The one that is always there ----------------------------------------------------

local always

-- Made once, for a look with room for it.
function SpellRow.Always(parent)
  always = always or SpellRow.Build(CreateFrame("Frame", nil, parent), SpellRow.ROUND, ns.Classes.side.Spells())
  return always
end

-- Nothing is there before the first spell is learned.
function SpellRow.Show(on)
  always.on = on
  always:SetShown(on and SpellRow.Fill(always) > 0)
end

function SpellRow.Refresh()
  if not always or not always.on then return end
  if ns.Combat.Locked() or not ns.BigButton.Free() then paint(always) else SpellRow.Show(true) end
end

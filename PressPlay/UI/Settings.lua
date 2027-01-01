local _, ns = ...

-- Tiles to press instead of a list to read. Every change shows at once on the real button.
local S = {}
ns.Settings = S
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat

local WIDTH = 410

-- After a change: shows it on the button and in this window. dress when the look itself has changed.
local function changed(dress)
  if dress then ns.Button.Dress() else ns.Button.Refresh() end
  S.Refresh()
end

local function save(key, value)
  DB.ui[key] = value
  changed(true)
end

local function heading(f, text, x, y)
  local fs = Style.Text(f, 12, "muted")
  fs:SetPoint("TOPLEFT", x, -y)
  fs:SetText(text)
  return fs
end

local function onUpdate(f, fn) f.Updates[#f.Updates + 1] = fn end

local function needTile(f, need)
  local tile = Widgets.Tile(f, need.short)
  local icon = Style.Icon(tile, 36)
  icon:SetPoint("TOP", 0, -9)
  icon:Set(nil, (ns.Needs.Spells(need) or {})[1], need.icon)
  tile:SetScript("OnClick", Combat.Guard(function()
    DB.class.off[need.key] = not DB.class.off[need.key] or nil
    changed()
  end))
  onUpdate(f, function()
    local on = not DB.class.off[need.key]
    tile:SetOn(on)
    icon:SetDesaturated(not on)
    icon:SetAlpha(on and 1 or 0.6)
  end)
  return tile
end

-- A heading with a grid of tiles under it. Gives back where the next part begins.
local function section(f, y, label, tiles, perRow, height)
  heading(f, label, Widgets.PAD, y)
  return y + 20 + Widgets.Grid(tiles, f, y + 20, perRow, height) + 8
end

-- A tile the player can pick once it is learned. part = { name, help, learned(), on(), press() }
local function pickTile(f, need, part)
  local tile = Widgets.Tile(f, part.name)
  tile:SetMotionScriptsWhileDisabled(true)
  Widgets.Tooltip(tile, function() return part.name, part.learned() and part.help or Copy.notYet end)
  tile:SetScript("OnClick", Combat.Guard(function()
    part.press()
    changed()
  end))
  onUpdate(f, function()
    local usable = part.learned() and not DB.class.off[need.key]
    tile:SetOn(part.on())
    tile:SetEnabled(usable)
    tile:SetAlpha(usable and 1 or 0.4)
  end)
  return tile
end

local function always() return true end

-- "Best", and one tile for each rank of a set, such as the mana gems.
local function rankTiles(f, need)
  local function picks() return DB.char.picks[need.key] end
  local tiles = { pickTile(f, need, { name = Copy.best, help = Copy.bestHelp, learned = always,
    on = function() return picks() == nil end, press = function() ns.Needs.Pick(need) end }) }
  for rank, spell in ipairs(need.spells) do
    tiles[rank + 1] = pickTile(f, need, { name = need.names[rank], help = Copy.pickHelp,
      learned = function() return ns.Needs.api.Known(spell) end,
      on = function() return picks() ~= nil and picks()[spell] == true end,
      press = function() ns.Needs.Pick(need, spell) end })
  end
  return tiles
end

-- "Auto", and one tile for each kind of a buff, such as the armors. One of them is on.
local function choiceTiles(f, need)
  local names, tiles = {}, {}
  local function add(name, help, key, learned)
    tiles[#tiles + 1] = pickTile(f, need, { name = name, help = help, learned = learned,
      on = function() return DB.char.choice[need.key] == key end,
      press = function() DB.char.choice[need.key] = key end })
  end
  for i, choice in ipairs(need.choices) do names[i] = choice.name end
  add(Copy.auto, Copy.autoHelp:format(table.concat(names, ", ")), nil, always)
  for _, choice in ipairs(need.choices) do
    add(choice.name, Copy.choiceHelp, choice.key, function() return ns.Needs.Best(choice.spells) ~= nil end)
  end
  return tiles
end

-- A tile for something that is on until the player turns it off. t = { key, text, has, fixed }:
-- has is false when the class does not have it, and fixed() says when the choice has no meaning.
-- group() is the table that holds what is off.
local function toggleTile(f, group, t)
  local key, fixed, tile = t.key, t.fixed, Widgets.Tile(f, t.text)
  tile:SetScript("OnClick", Combat.Guard(function()
    group()[key] = not group()[key] or nil
    ns.Classes.Tell("Refresh")
    ns.Map.Refresh()
    changed(true)
  end))
  onUpdate(f, function()
    local locked = fixed ~= nil and fixed()
    tile:SetOn(locked or not group()[key])
    tile:SetEnabled(not locked)
    tile:SetAlpha(locked and 0.4 or 1)
  end)
  return tile
end

local function toggleTiles(f, group, list)
  local tiles = {}
  for _, t in ipairs(list) do
    if t.has then tiles[#tiles + 1] = toggleTile(f, group, t) end
  end
  return tiles
end

-- In the bar, the small buttons are always part of it.
local function inBar() return DB.ui.look == "bar" end

-- "Water, food, gem", or one word for them when they are many.
local function quickNames()
  local names = {}
  for i, b in ipairs(ns.Quick.list) do names[i] = i == 1 and b.need.short or b.need.short:lower() end
  return #names <= 3 and table.concat(names, ", ") or Copy.showQuick
end

local function showTiles(f)
  local side = ns.Classes.side and ns.Classes.side.button or {}
  return toggleTiles(f, function() return DB.ui.hide end, {
    { key = side.key, text = side.show, has = side.key ~= nil },
    { key = "quick", text = quickNames(), has = #ns.Quick.list > 0, fixed = inBar },
    { key = "minimap", text = Copy.showMinimap, has = true } })
end

local function rightTiles(f)
  local list, quick = {}, ns.Quick.list[1]
  for _, part in ipairs(ns.Classes.parts) do
    if part.right then list[#list + 1] = { key = part.right.key, text = part.right.text, has = true } end
  end
  if quick then list[#list + 1] = { key = "make", text = Copy.Capital(quick.need.make), has = true } end
  return toggleTiles(f, function() return DB.class.noRight end, list)
end

-- A tile that chooses one value. The chosen one has an edge.
local function choiceTile(f, key, value, text)
  local tile = Widgets.Tile(f, text)
  tile:SetScript("OnClick", Combat.Guard(function() save(key, value) end))
  onUpdate(f, function() tile:SetChosen(DB.ui[key] == value) end)
  return tile
end

-- Small pictures of the two looks.
local preview = {}

function preview.ring(tile)
  local f = CreateFrame("Frame", nil, tile)
  f:SetSize(38, 38)
  f:SetPoint("TOP", 0, -9)
  Style.Picture(f, 38, "disc", "well", "BORDER"):SetPoint("CENTER")
  Style.Picture(f, 15, "check", "accent"):SetPoint("CENTER")
  local names = {}
  for i = 1, #ns.Class.needs do names[i] = "accent" end
  Style.Ring(f, 37):Show(names)
end

function preview.bar(tile)
  local f = CreateFrame("Frame", nil, tile)
  f:SetSize(118, 26)
  f:SetPoint("TOP", 0, -15)
  Style.Box(f, "round6", "well")
  local action = CreateFrame("Frame", nil, f)
  action:SetPoint("LEFT", 4, 0)
  action:SetSize(44, 18)
  Style.Box(action, "round6", "accent")
  for i = 1, 4 do Style.Picture(f, 12, "disc", "empty"):SetPoint("LEFT", 38 + i * 16, 0) end
end

local function lookTile(f, name)
  local tile = choiceTile(f, "look", name, ns.Button.looks[name].label)
  preview[name](tile)
  return tile
end

-- A theme is shown in its own colours, also when another one is in use.
local function themeTile(f, name)
  local tile, colors = choiceTile(f, "theme", name, ns.Themes.list[name].label), ns.Themes.Colors(name)
  local x = -18
  for _, part in ipairs({ "panel", "text", "accent" }) do
    local back = tile:CreateTexture(nil, "ARTWORK")
    back:SetSize(22, 22)
    back:SetPoint("TOP", x, -11)
    back:SetTexture(Style.Media("disc"))
    back:SetVertexColor(unpack(colors[part]))
    x = x + 18
  end
  return tile
end

-- Gives a switch its name, and keeps it up to date.
local function named(f, control, label)
  control.text = label
  onUpdate(f, function() control:Update() end)
  return control
end

local function sizeSwitch(f)
  return named(f, Widgets.Switch(f, 1, { { Copy.small, 0.8 }, { Copy.normal, 1 }, { Copy.large, 1.25 } },
    function() return DB.ui.scale end, function(v) save("scale", v) end), Copy.size)
end

local function amountSwitch(f, need)
  local key = need.key
  return named(f, Widgets.NumberSwitch(f, DB.AMOUNTS, DB.MOST, function() return DB.Amount(key) end, function(n)
    DB.SetAmount(key, n)
    changed()
  end, function() return DB.Own(key) end), need.name)
end

-- Tiles that together take one place in a row.
local function strip(f, label, tiles, gap)
  local s = CreateFrame("Frame", nil, f)
  s.text = label
  s:SetHeight(30)
  function s:Resize(width)
    self:SetWidth(width)
    local each = (width - (#tiles - 1) * gap) / #tiles
    for i, tile in ipairs(tiles) do
      tile:SetSize(each, 30)
      tile:SetPoint("LEFT", self, "LEFT", (i - 1) * (each + gap), 0)
    end
  end
  return s
end

-- Controls side by side under their names. One with a share of 2 is twice as wide as the others.
local function row(f, y, list)
  if #list == 0 then return y end
  local shares, x = 0, Widgets.PAD
  for _, control in ipairs(list) do shares = shares + (control.share or 1) end
  local one = (WIDTH - 2 * Widgets.PAD - (#list - 1) * 12) / shares
  for _, control in ipairs(list) do
    local width = one * (control.share or 1)
    heading(f, control.text, x, y)
    control:SetPoint("TOPLEFT", x, -(y + 20))
    control:Resize(width)
    x = x + width + 12
  end
  return y + 66
end

-- A row for each buff that comes in more than one kind.
local function choices(f, y)
  for _, need in ipairs(ns.Class.needs) do
    if need.choices then y = row(f, y, { strip(f, need.name, choiceTiles(f, need), 4) }) end
  end
  return y
end

local function orderSwitch(f, key)
  local weakest = DB.class.weakest
  return named(f, Widgets.Switch(f, 1, { { Copy.strongest, false }, { Copy.weakest, true } },
    function() return weakest[key] == true end, function(on)
      weakest[key] = on or nil
      changed()
    end), Copy.useFirst)
end

-- For each set the class has: what to carry, and which one is used first. Side by side if there is room.
local function sets(f, y)
  for _, need in ipairs(ns.Class.needs) do
    if need.kind == "set" then
      local tiles = rankTiles(f, need)
      local ranks, order = strip(f, need.label, tiles, 4), need.use and orderSwitch(f, need.key) or nil
      if #tiles > 5 then
        y = row(f, y, { ranks })
        y = row(f, y, { order })
      else
        ranks.share = 1.7
        y = row(f, y, { ranks, order })
      end
    end
  end
  return y
end

-- How many to carry, two things in each row.
local function amounts(f, y)
  local list = {}
  for _, need in ipairs(ns.Class.needs) do
    if need.want == "amount" then list[#list + 1] = amountSwitch(f, need) end
  end
  for i = 1, #list, 2 do y = row(f, y, { list[i], list[i + 1] }) end
  return y
end

local function tilesFor(f, list, make)
  local tiles = {}
  for i, item in ipairs(list) do tiles[i] = make(f, item) end
  return tiles
end

local function build()
  local f = Widgets.Window("PressPlaySettings", Copy.title, WIDTH)
  f:SetPoint("CENTER", 0, 20)
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f.Updates = {}

  local keys = Widgets.Tile(f, Copy.keys)
  keys:SetSize(112, 28)
  keys:SetPoint("TOPRIGHT", -44, -9)
  keys:SetScript("OnClick", ns.Keys.Open)

  local lock = Widgets.Tile(f, Copy.lockTile)
  lock:SetSize(112, 28)
  lock:SetPoint("RIGHT", keys, "LEFT", -8, 0)
  lock:SetScript("OnClick", function() ns.Move.SetLocked(not DB.ui.locked) end)
  onUpdate(f, function() lock:SetOn(DB.ui.locked) end)

  local y = section(f, 48, Copy.keepReady, tilesFor(f, ns.Class.needs, needTile), 5, 72)
  y = choices(f, y)
  y = sets(f, y)
  y = section(f, y, Copy.look, tilesFor(f, DB.LOOKS, lookTile), 2, 76)
  local show, right = showTiles(f), rightTiles(f)
  y = section(f, y, Copy.show, show, #show, 30)
  local list = { sizeSwitch(f) }
  if #right > 0 then tinsert(list, 1, strip(f, Copy.right, right, Widgets.GAP)) end
  y = row(f, y, list)
  y = section(f, y, Copy.theme, tilesFor(f, ns.Themes.order, themeTile), 4, 62)

  y = amounts(f, y)
  local hint = heading(f, "", Widgets.PAD, y - 4)
  onUpdate(f, function() hint:SetText(DB.ui.locked and Copy.moveLocked or Copy.moveAny) end)
  f:SetHeight(y + 24)
  f:SetScale(math.min(1, UIParent:GetHeight() / (y + 44))) -- a class with a lot to choose still fits

  f:SetScript("OnShow", ns.Move.Refresh)
  f:SetScript("OnHide", ns.Move.Refresh)
  S.frame = f
end

function S.Refresh()
  if not S.frame then return end
  for _, update in ipairs(S.frame.Updates) do update() end
end

function S.IsOpen() return S.frame ~= nil and S.frame:IsShown() end

function S.Hide()
  if S.frame then S.frame:Hide() end
end

S.Toggle = Combat.Guard(function()
  if not ns.Button.look then return end
  if not S.frame then build() end
  S.Refresh()
  S.frame:SetShown(not S.frame:IsShown())
end, true)

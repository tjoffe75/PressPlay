local _, ns = ...

-- The settings, page "Look": the profile (see UI/SettingsProfile.lua), the look, the theme, the size, and where it all is.
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local heading, onUpdate, named = Page.Heading, Page.OnUpdate, Page.Named
local PAD, GAP, INNER = Widgets.PAD, Widgets.GAP, Page.INNER
local WIDE = 230 -- the switches on the card

local function save(key, value)
  DB.ui[key] = value
  Page.Changed(true)
end

-- A heading with a grid of tiles under it. Gives back where the next part begins.
local function section(f, y, label, tiles, perRow, height)
  heading(f, label, PAD, y)
  return y + 20 + Widgets.Grid(tiles, f, y + 20, perRow, height) + 8
end

-- A tile that chooses one value. The chosen one has an edge.
local function choiceTile(f, key, value, text)
  local tile = Widgets.Tile(f, text)
  tile:SetScript("OnClick", Combat.Guard(function() save(key, value) end))
  onUpdate(f, function() tile:SetChosen(DB.ui[key] == value) end)
  return tile
end

-- Small pictures of the looks.
local preview = {}

function preview.circle(tile)
  local f = CreateFrame("Frame", nil, tile)
  f:SetSize(38, 38)
  f:SetPoint("TOP", 0, -24)
  Style.Picture(f, 38, "disc", "well", "BORDER"):SetPoint("CENTER")
  Style.Picture(f, 15, "check", "accent"):SetPoint("CENTER")
  local names = {}
  for i = 1, #ns.Class.needs do names[i] = "accent" end
  Style.Ring(f, 37):Show(names)
end

function preview.bar(tile)
  local f = CreateFrame("Frame", nil, tile)
  f:SetSize(108, 26)
  f:SetPoint("TOP", 0, -30)
  Style.Box(f, "round6", "well")
  local action = CreateFrame("Frame", nil, f)
  action:SetPoint("LEFT", 4, 0)
  action:SetSize(36, 18)
  Style.Box(action, "round6", "accent")
  for i = 1, 4 do Style.Picture(f, 12, "disc", "empty"):SetPoint("LEFT", 29 + i * 16, 0) end
end

function preview.free(tile)
  Style.Picture(tile, 30, "disc", "accent"):SetPoint("TOP", -28, -22)
  Style.Picture(tile, 14, "disc", "empty"):SetPoint("TOP", 30, -26)
  for i = 1, 4 do Style.Picture(tile, 12, "disc", "empty"):SetPoint("TOP", -22 + i * 16, -56) end
end

local function lookTile(f, name)
  local tile = choiceTile(f, "look", name, ns.BigButton.looks[name].label)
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
    back:SetPoint("TOP", x, -22)
    back:SetTexture(Style.Media("disc"))
    back:SetVertexColor(unpack(colors[part]))
    x = x + 18
  end
  return tile
end

local function sizeSlider(f)
  return named(f, Widgets.Percent(f, INNER, DB.PERCENT, function() return DB.ui.scale end,
    function(v) save("scale", v) end), Copy.size)
end

local function isFree() return DB.ui.look == "free" end

-- What can be chosen in the look "free". Only what the class has.
local function freeRows()
  local side, rows = ns.Classes.side, {}
  local together, rest = ns.SmallButtons.Groups()
  local function add(text, key, off, on)
    rows[#rows + 1] = { text = text, wanted = isFree, control = function(card)
      return named(card, Widgets.Switch(card, WIDE, { { off, false }, { on, true } },
        function() return DB.ui[key] end, function(v) save(key, v) end), text)
    end }
  end
  if side and side.Spells then add(side.button.label, "sideRow", Copy.asButton, Copy.asRow) end
  if #together + #rest > 1 then add(ns.SmallButtons.Title(), "column", Copy.asRow, Copy.asColumn) end
  if #together > 0 and #rest > 0 then add(Copy.first, "restFirst", together[1].need.name, rest[1].need.short) end
  return rows
end

-- Only for a class with a button of its own. In the ring it stands to the left and changes places with the small
-- buttons, in the bar it stands to the right, and in "free" it is moved by hand.
local function sideRow()
  local side = ns.Classes.side
  if not side then return end
  local function title() return (DB.ui.look == "bar" and Copy.onLeft or Copy.onRight):format(side.button.label) end
  return { text = title(), title = title, on = function() return DB.ui.swap end,
    press = function() save("swap", not DB.ui.swap) end, wanted = function() return not isFree() end }
end

-- Where it all is, and how to move it.
local function placeCard(f, y)
  local free = freeRows()
  local rows = { { text = Copy.lockTile, on = function() return DB.ui.locked end, press = function()
    ns.Move.SetLocked(not DB.ui.locked)
  end } }
  rows[2] = sideRow()
  local most = math.max(#rows, 1 + #free)
  for _, row in ipairs(free) do rows[#rows + 1] = row end
  local bottom, card = Page.Rows(f, y, Copy.position, rows, most)
  local hint = heading(f, "", 0, 0)
  hint:ClearAllPoints()
  hint:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -10)
  onUpdate(f, function() hint:SetText(DB.ui.locked and Copy.moveLocked or isFree() and Copy.moveEach or Copy.moveAny) end)
  return bottom + 12 + GAP
end

local function tilesFor(f, list, make)
  local tiles = {}
  for i, item in ipairs(list) do tiles[i] = make(f, item) end
  return tiles
end

local function lookPage(f)
  local y = section(f, Page.Profile(f), Copy.look, tilesFor(f, DB.LOOKS, lookTile), 3, 96)
  y = section(f, y, Copy.theme, tilesFor(f, ns.Themes.order, themeTile), 4, 88)
  heading(f, Copy.size, PAD, y)
  sizeSlider(f):SetPoint("TOPLEFT", PAD, -(y + 20))
  return placeCard(f, y + 56 + GAP)
end

ns.Settings.AddPage(Copy.tabLook, lookPage)

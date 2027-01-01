local _, ns = ...

-- The settings, page "Look": the look, the theme and the size.
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local heading, onUpdate, named = Page.Heading, Page.OnUpdate, Page.Named
local PAD, GAP, INNER = Widgets.PAD, Widgets.GAP, Page.INNER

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

-- Small pictures of the two looks.
local preview = {}

function preview.ring(tile)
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
  f:SetSize(118, 26)
  f:SetPoint("TOP", 0, -30)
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
    back:SetPoint("TOP", x, -22)
    back:SetTexture(Style.Media("disc"))
    back:SetVertexColor(unpack(colors[part]))
    x = x + 18
  end
  return tile
end

local function sizeSwitch(f)
  return named(f, Widgets.Switch(f, INNER, { { Copy.small, 0.8 }, { Copy.normal, 1 }, { Copy.large, 1.25 } },
    function() return DB.ui.scale end, function(v) save("scale", v) end), Copy.size)
end

local function tilesFor(f, list, make)
  local tiles = {}
  for i, item in ipairs(list) do tiles[i] = make(f, item) end
  return tiles
end

local function lookPage(f)
  local y = section(f, 0, Copy.look, tilesFor(f, DB.LOOKS, lookTile), 2, 108)
  y = section(f, y, Copy.theme, tilesFor(f, ns.Themes.order, themeTile), 4, 88)
  heading(f, Copy.size, PAD, y)
  sizeSwitch(f):SetPoint("TOPLEFT", PAD, -(y + 20))
  return y + 50 + GAP
end

ns.Settings.AddPage(Copy.tabLook, lookPage)

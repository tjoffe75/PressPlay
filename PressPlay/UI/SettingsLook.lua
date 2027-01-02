local _, ns = ...

-- The settings, page "Look": the profile, the look, the theme, the size, and where it all is.
-- The profile and the theme have files of their own: UI/SettingsProfile.lua and UI/SettingsTheme.lua.
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local heading, onUpdate, named = Page.Heading, Page.OnUpdate, Page.Named
local PAD, GAP, INNER = Widgets.PAD, Widgets.GAP, Page.INNER
local WIDE = 230 -- the switches on the card

local function save(key, value)
  DB.ui[key] = value
  Page.Changed(true)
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

-- The chosen one has an edge.
local function lookTile(f, name)
  local tile = Widgets.Tile(f, ns.BigButton.looks[name].label)
  tile:SetScript("OnClick", Combat.Guard(function() save("look", name) end))
  onUpdate(f, function() tile:SetChosen(DB.ui.look == name) end)
  preview[name](tile)
  return tile
end

local function sizeSlider(f)
  return named(f, Widgets.Percent(f, INNER, DB.PERCENT, function() return DB.ui.scale end,
    function(v) save("scale", v) end), Copy.size)
end

local function isFree() return DB.ui.look == "free" end

-- A row with two things to choose between. options: { words, value } of each.
local function choiceRow(text, options, get, set, wanted)
  return { text = text, wanted = wanted, control = function(card)
    return named(card, Widgets.Switch(card, WIDE, options, get, set), text)
  end }
end

-- What can be chosen in the look "free". Only what the class has.
local function freeRows()
  local side, rows = ns.Classes.side, {}
  local together, rest = ns.SmallButtons.Groups()
  local function add(text, key, off, on)
    rows[#rows + 1] = choiceRow(text, { { off, false }, { on, true } },
      function() return DB.ui[key] end, function(v) save(key, v) end, isFree)
  end
  if side and side.Spells then add(side.button.label, "sideRow", Copy.asButton, Copy.asRow) end
  if #together + #rest > 1 then add(ns.SmallButtons.Title(), "column", Copy.asRow, Copy.asColumn) end
  if #together > 0 and #rest > 0 then add(Copy.first, "restFirst", together[1].need.name, rest[1].need.short) end
  return rows
end

-- Only for a class with a button of its own. In the ring it stands to the left from the start and changes places with
-- the small buttons, in the bar it stands to the right, and in "free" it is moved by hand.
local function sideRow()
  local side = ns.Classes.side
  if not side then return end
  local function startsRight() return DB.ui.look == "bar" end
  return choiceRow(Copy.sideOf:format(side.button.label), { { Copy.left, false }, { Copy.right, true } },
    function() return DB.ui.swap ~= startsRight() end, function(right) save("swap", right ~= startsRight()) end,
    function() return not isFree() end)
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

local function lookPage(f)
  local y, tiles = Page.Profile(f), {}
  for i, name in ipairs(DB.LOOKS) do tiles[i] = lookTile(f, name) end
  heading(f, Copy.look, PAD, y)
  y = Page.Theme(f, y + 20 + Widgets.Grid(tiles, f, y + 20, #tiles, 96) + 8)
  heading(f, Copy.size, PAD, y)
  sizeSlider(f):SetPoint("TOPLEFT", PAD, -(y + 20))
  return placeCard(f, y + 56 + GAP)
end

ns.Settings.AddPage(Copy.tabLook, lookPage)

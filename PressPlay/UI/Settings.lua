local _, ns = ...

-- The settings, in three pages. What belongs to a need, such as how much water to carry, is on the
-- card of that need, so the first page follows from the class. Every change shows at once.
local S = {}
ns.Settings = S
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat

local WIDTH, TOP = 410, 96 -- where the pages begin, under the title and the tabs
local PAD, GAP = Widgets.PAD, Widgets.GAP
local INNER = WIDTH - 2 * PAD
local EDGE, LINE, CHIP = 12, 44, 26 -- inside a card: the margin, the first line, a chip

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

-- A heading with a grid of tiles under it. Gives back where the next part begins.
local function section(f, y, label, tiles, perRow, height)
  heading(f, label, PAD, y)
  return y + 20 + Widgets.Grid(tiles, f, y + 20, perRow, height) + 8
end

local function newCard(f, y)
  local card = CreateFrame("Frame", nil, f)
  card:SetPoint("TOPLEFT", PAD, -y)
  card:SetWidth(INNER)
  card.Updates = f.Updates
  Style.Box(card, "round10", "tile")
  return card
end

-- The first page: a card for each need -------------------------------------------

-- A chip the player can pick once it is learned. part = { name, help, learned(), on(), press() }
local function pickChip(f, need, part)
  local chip = Widgets.Chip(f, part.name)
  chip:SetMotionScriptsWhileDisabled(true)
  Widgets.Tooltip(chip, function() return part.name, part.learned() and part.help or Copy.notYet end)
  chip:SetScript("OnClick", Combat.Guard(function()
    part.press()
    changed()
  end))
  onUpdate(f, function()
    local usable = part.learned() and not DB.class.off[need.key]
    chip:SetOn(part.on())
    chip:SetEnabled(usable)
    chip:SetAlpha(usable and 1 or 0.4)
  end)
  return chip
end

-- One for each rank of a set, such as the mana gems, the strongest first. Any of them can be on together.
local function rankChips(f, need)
  local chips = {}
  for rank, spell in ipairs(need.spells) do
    chips[#need.spells + 1 - rank] = pickChip(f, need, { name = need.names[rank], help = Copy.pickHelp,
      learned = function() return ns.Needs.api.Known(spell) end,
      on = function() return ns.Needs.IsPicked(need, rank) end,
      press = function() ns.Needs.Pick(need, rank) end })
  end
  return chips
end

-- "Auto", and one for each kind of a buff, such as the armors. One of them is on.
local function choiceChips(f, need)
  local names, chips = {}, {}
  local function add(name, help, key, learned)
    chips[#chips + 1] = pickChip(f, need, { name = name, help = help, learned = learned,
      on = function() return DB.char.choice[need.key] == key end,
      press = function() DB.char.choice[need.key] = key end })
  end
  for i, choice in ipairs(need.choices) do names[i] = choice.name end
  add(Copy.auto, Copy.autoHelp:format(table.concat(names, ", ")), nil, function() return true end)
  for _, choice in ipairs(need.choices) do
    add(choice.name, Copy.choiceHelp, choice.key, function() return ns.Needs.Best(choice.spells) ~= nil end)
  end
  return chips
end

-- Puts chips in as many rows as their words need. Gives back where the next part begins.
local function placeChips(chips, y)
  local widest, gap = 0, 6
  for _, chip in ipairs(chips) do widest = math.max(widest, chip.Label:GetStringWidth()) end
  local width = INNER - 2 * EDGE
  local fits = math.max(1, math.floor((width + gap) / (widest + 14 + gap)))
  local perRow = math.ceil(#chips / math.ceil(#chips / fits))
  local each = (width - (perRow - 1) * gap) / perRow
  for i, chip in ipairs(chips) do
    local column, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
    chip:SetSize(each, CHIP)
    chip:SetPoint("TOPLEFT", EDGE + column * (each + gap), -(y + row * (CHIP + gap)))
  end
  return y + math.ceil(#chips / perRow) * (CHIP + gap)
end

-- Gives a switch its name, and keeps it up to date.
local function named(f, control, label)
  control.text = label
  onUpdate(f, function() control:Update() end)
  return control
end

local function amountSwitch(f, need)
  local key = need.key
  return named(f, Widgets.NumberSwitch(f, DB.AMOUNTS, DB.MOST, function() return DB.Amount(key) end, function(n)
    DB.SetAmount(key, n)
    changed()
  end, function() return DB.Own(key) end), need.name)
end

local function orderSwitch(f, key)
  return named(f, Widgets.Switch(f, 1, { { Copy.strongest, false }, { Copy.weakest, true } },
    function() return DB.class.weakest[key] == true end, function(on)
      DB.class.weakest[key] = on or nil
      changed()
    end), Copy.useFirst)
end

-- Does the big button give the buff to the group too?
local function groupSwitch(f, key)
  return named(f, Widgets.Switch(f, 1, { { Copy.onlyMe, true }, { Copy.group, false } },
    function() return DB.class.alone[key] == true end, function(alone)
      DB.class.alone[key] = alone or nil
      changed()
    end), Copy.group)
end

-- The name of a need and its on and off, and under that what there is to choose for it.
local function needCard(f, y, need)
  local card = newCard(f, y)
  local icon = Style.Icon(card, 28)
  icon:SetPoint("TOPLEFT", EDGE, -8)
  icon:Set(nil, (ns.Needs.Spells(need) or {})[1], need.icon)
  local name = Style.Text(card, 13)
  name:SetPoint("LEFT", icon, "RIGHT", 10, 0)
  name:SetText(need.label or need.name)

  local toggle = Widgets.Toggle(card, need.short)
  toggle:SetPoint("TOPRIGHT", -EDGE, -12)
  toggle:SetScript("OnClick", Combat.Guard(function()
    DB.class.off[need.key] = not DB.class.off[need.key] or nil
    changed()
  end))

  local beside, height = nil, LINE
  if need.want == "amount" then
    beside = amountSwitch(card, need)
    beside:Resize(188)
  elseif need.onOthers then
    beside = groupSwitch(card, need.key)
    beside:Resize(130)
  end
  if beside then
    beside:SetPoint("RIGHT", toggle, "LEFT", -14, 0)
  else
    toggle:SetHitRectInsets(-(INNER - 60), -EDGE, -12, -12) -- the whole line can be clicked
  end
  if need.choices then height = placeChips(choiceChips(card, need), height) + 6 end
  if need.kind == "set" then
    height = placeChips(rankChips(card, need), height) + 6
    if need.use then
      local order = orderSwitch(card, need.key)
      order:Resize(188)
      order:SetPoint("TOPRIGHT", -EDGE, -height)
      Widgets.Beside(order, Copy.useFirst, EDGE)
      height = height + 30 + 10
    end
  end
  card:SetHeight(height)

  onUpdate(f, function()
    local on = not DB.class.off[need.key]
    toggle:SetOn(on)
    icon:SetDesaturated(not on)
    icon:SetAlpha(on and 1 or 0.5)
    Style.Paint(name, on and "text" or "muted")
    if beside then beside:SetAlpha(on and 1 or 0.4) end
  end)
  return y + height + GAP
end

local function readyPage(f)
  local y = 0
  for _, need in ipairs(ns.Class.needs) do y = needCard(f, y, need) end
  return y
end

-- The second page: how it looks ---------------------------------------------------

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

-- The third page: the buttons, and what they answer to ------------------------------

-- In the bar, the small buttons are always part of it.
local function inBar() return DB.ui.look == "bar" end

-- "Water, food, gem", or one word for them when they are many.
local function quickNames()
  local names = {}
  for i, b in ipairs(ns.Quick.list) do names[i] = i == 1 and b.need.short or b.need.short:lower() end
  return #names <= 3 and table.concat(names, ", ") or Copy.showQuick
end

-- Settings that are on until the player turns them off. t = { key, text, has, fixed }: has is false
-- when the class does not have it, and fixed() says when the choice has no meaning.
local function offRows(group, list)
  local rows = {}
  for _, t in ipairs(list) do
    if t.has then
      rows[#rows + 1] = { text = t.text, fixed = t.fixed, on = function() return not group()[t.key] end, press = function()
        group()[t.key] = not group()[t.key] or nil
        ns.Classes.Tell("Refresh")
        ns.Map.Refresh()
        changed(true)
      end }
    end
  end
  return rows
end

local function showRows()
  local side = ns.Classes.side and ns.Classes.side.button or {}
  return offRows(function() return DB.ui.hide end, {
    { key = side.key, text = side.show, has = side.key ~= nil },
    { key = "quick", text = quickNames(), has = #ns.Quick.list > 0, fixed = inBar },
    { key = "hold", text = ns.Hold.Title(), has = ns.Hold.Title() ~= nil },
    { key = "minimap", text = Copy.showMinimap, has = true } })
end

local function rightRows()
  local list, quick = {}, ns.Quick.list[1]
  for _, part in ipairs(ns.Classes.parts) do
    if part.right then list[#list + 1] = { key = part.right.key, text = part.right.text, has = true } end
  end
  if quick then list[#list + 1] = { key = "make", text = Copy.Capital(quick.need.make), has = true } end
  return offRows(function() return DB.class.noRight end, list)
end

local function rowToggle(card, row)
  local toggle = Widgets.Toggle(card, row.text)
  toggle:SetHitRectInsets(-(INNER - 60), -EDGE, -8, -8)
  toggle:SetScript("OnClick", Combat.Guard(row.press))
  onUpdate(card, function()
    local locked = row.fixed ~= nil and row.fixed()
    toggle:SetOn(locked or row.on())
    toggle:SetEnabled(not locked)
    toggle:SetAlpha(locked and 0.4 or 1)
  end)
  return toggle
end

-- A card with a line for each setting. Gives back where the next part begins.
local function rowsCard(f, y, label, rows)
  if #rows == 0 then return y end
  heading(f, label, PAD, y)
  local card, height = newCard(f, y + 20), 36
  for i, row in ipairs(rows) do
    local control = row.control and row.control(card) or rowToggle(card, row)
    control:SetPoint("RIGHT", card, "TOPRIGHT", -EDGE, -(i - 0.5) * height)
    Widgets.Beside(control, row.text, EDGE)
    if i > 1 then Widgets.Line(card, (i - 1) * height, EDGE) end
  end
  card:SetHeight(#rows * height)
  return y + 20 + #rows * height + 14
end

local function keysButton(card)
  local b = Widgets.Chip(card, Copy.change)
  b:SetSize(72, 24)
  b:SetScript("OnClick", ns.Keys.Open)
  return b
end

-- It asks once: only a second click within a few seconds does it.
local function resetButton(f)
  local b, asked = Widgets.Chip(f, Copy.reset), nil
  b:SetSize(100, CHIP)
  local function ask(now)
    asked = now
    b:SetOn(now ~= nil)
    b.Label:SetText(now and Copy.resetSure or Copy.reset)
  end
  ask(nil)
  Widgets.Tooltip(b, function() return Copy.reset, Copy.resetHelp end)
  b:SetScript("OnHide", function() ask(nil) end)
  b:SetScript("OnClick", Combat.Guard(function()
    if not asked then
      local now = {}
      ask(now)
      C_Timer.After(5, function() if asked == now then ask(nil) end end)
      return
    end
    ask(nil)
    DB.Reset()
    ns.Classes.Tell("Refresh")
    ns.Map.Refresh()
    ns.Move.Refresh()
    changed(true)
    ns.Print(Copy.resetDone)
  end, true))
  return b
end

local function controlsPage(f)
  local y = rowsCard(f, 0, Copy.show, showRows())
  y = rowsCard(f, y, Copy.right, rightRows())
  y = rowsCard(f, y, Copy.placeAndKeys, {
    { text = Copy.lockTile, on = function() return DB.ui.locked end, press = function() ns.Move.SetLocked(not DB.ui.locked) end },
    { text = Copy.keys, control = keysButton } })
  local reset = resetButton(f)
  reset:SetPoint("TOPRIGHT", -PAD, -(y - 4))
  local hint = heading(f, "", PAD, y + 2)
  onUpdate(f, function() hint:SetText(DB.ui.locked and Copy.moveLocked or Copy.moveAny) end)
  return y - 4 + CHIP + GAP
end

-- The window ------------------------------------------------------------------------

local PAGES = { { Copy.tabReady, readyPage }, { Copy.tabLook, lookPage }, { Copy.tabControls, controlsPage } }

local function build()
  local f = Widgets.Window("PressPlaySettings", Copy.title, WIDTH)
  f:SetPoint("CENTER", 0, 20)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f.Updates, f.Pages = {}, {}

  local tabs, height, open = {}, 0, 1
  for i, page in ipairs(PAGES) do
    local p = CreateFrame("Frame", nil, f)
    p:SetPoint("TOPLEFT", 0, -TOP)
    p:SetWidth(WIDTH)
    p.Updates = f.Updates
    local h = page[2](p)
    p:SetHeight(h)
    height = math.max(height, h)
    tabs[i], f.Pages[i] = { page[1], i }, p
  end
  -- All pages have the height of the tallest, so that the window stays still when the page changes.
  height = TOP + height + PAD - GAP
  f.Tabs = Widgets.Switch(f, INNER, tabs, function() return open end, function(i)
    open = i
    S.Refresh()
  end)
  f.Tabs:SetPoint("TOPLEFT", PAD, -50)
  onUpdate(f, function()
    f.Tabs:Update()
    for i, p in ipairs(f.Pages) do p:SetShown(i == open) end
  end)
  f:SetHeight(height)
  f:SetScale(math.min(1, UIParent:GetHeight() / (height + 20))) -- a class with a lot to choose still fits

  local function opened()
    ns.Move.Refresh()
    ns.Hold.Preview()
  end
  f:SetScript("OnShow", opened)
  f:SetScript("OnHide", opened)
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

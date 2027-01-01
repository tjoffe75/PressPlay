local _, ns = ...

-- The settings, page "Controls": what is on the screen, where, its keys, and "Reset all".
local Widgets, Copy, DB, Combat = ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local changed, heading, onUpdate, newCard = Page.Changed, Page.Heading, Page.OnUpdate, Page.Card
local PAD, GAP, INNER, EDGE, CHIP = Widgets.PAD, Widgets.GAP, Page.INNER, Page.EDGE, Page.CHIP

-- After a change of what is on the screen.
local function showAll()
  ns.Classes.Tell("Refresh")
  ns.MinimapIcon.Refresh()
  changed(true)
end

-- One chip for each small button. All of them together are one line.
local function smallChips(card)
  local f, chips = CreateFrame("Frame", nil, card), {}
  local n, width, gap = #ns.SmallButtons.column, 250, 6
  local each = math.min(90, (width - (n - 1) * gap) / n)
  f:SetSize(n * each + (n - 1) * gap, CHIP)
  for i, b in ipairs(ns.SmallButtons.column) do
    local need, chip = b.need, Widgets.Chip(f, b.need.short)
    chip.hides = need.key
    chip:SetSize(each, CHIP)
    chip:SetPoint("LEFT", (i - 1) * (each + gap), 0)
    Widgets.Tooltip(chip, function() return need.name end)
    chip:SetScript("OnClick", Combat.Guard(function()
      DB.class.hidden[need.key] = not DB.class.hidden[need.key] or nil
      showAll()
    end))
    chips[i] = chip
  end
  onUpdate(card, function()
    for _, chip in ipairs(chips) do chip:SetOn(not DB.class.hidden[chip.hides]) end
  end)
  return f
end

-- What is on the screen until the player turns it off. has is false when the class does not have it.
local function showRows()
  local side, hide, rows = ns.Classes.side and ns.Classes.side.button or {}, function() return DB.ui.hide end, {}
  for _, t in ipairs({
    { key = side.key, text = side.label, has = side.key ~= nil },
    { text = ns.SmallButtons.Title(), has = #ns.SmallButtons.column > 0, control = smallChips },
    { key = "hold", text = ns.Holds.Title(), has = ns.Holds.Title() ~= nil },
    { key = "procs", text = Copy.alerts, has = #ns.Alerts.All() > 0 },
    { key = "minimap", text = Copy.showMinimap, has = true },
  }) do
    if t.has then
      rows[#rows + 1] = { text = t.text, control = t.control, on = function() return not hide()[t.key] end, press = function()
        hide()[t.key] = not hide()[t.key] or nil
        showAll()
      end }
    end
  end
  return rows
end

local function rowToggle(card, row)
  local toggle = Widgets.Toggle(card, row.text)
  toggle:SetHitRectInsets(-(INNER - 60), -EDGE, -8, -8)
  toggle:SetScript("OnClick", Combat.Guard(row.press))
  onUpdate(card, function() toggle:SetOn(row.on()) end)
  return toggle
end

-- A card with a line for each setting. The last one can have wanted(): without it the card is one line shorter,
-- and title(): what it is called now. Gives back where the next part begins, and the card.
local function rowsCard(f, y, label, rows)
  if #rows == 0 then return y end
  heading(f, label, PAD, y)
  local card, height = newCard(f, y + 20), 36
  for i, row in ipairs(rows) do
    local control = row.control and row.control(card) or rowToggle(card, row)
    control:SetPoint("RIGHT", card, "TOPRIGHT", -EDGE, -(i - 0.5) * height)
    local words, line = Widgets.Beside(control, row.text, EDGE), i > 1 and Widgets.Line(card, (i - 1) * height, EDGE)
    if row.wanted then
      onUpdate(card, function()
        local on = row.wanted()
        words:SetText(row.title())
        for _, part in ipairs({ control, words, line or nil }) do part:SetShown(on) end
        card:SetHeight((on and i or i - 1) * height)
      end)
    end
  end
  card:SetHeight(#rows * height)
  return y + 20 + #rows * height + 14, card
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
    ns.Move.Refresh()
    showAll()
    ns.Print(Copy.resetDone)
  end, true))
  return b
end

local function isFree() return DB.ui.look == "free" end

local function placeRows()
  local side, rows = ns.Classes.side, {}
  rows[#rows + 1] = { text = Copy.lockTile, on = function() return DB.ui.locked end, press = function()
    ns.Move.SetLocked(not DB.ui.locked)
  end }
  rows[#rows + 1] = { text = Copy.keys, control = keysButton }
  -- Only for a class with a button of its own. In the ring it stands to the left and changes places with the small
  -- buttons, in the bar it stands to the right, and in "free" it is moved by hand.
  if side then
    local function title() return (DB.ui.look == "bar" and Copy.onLeft or Copy.onRight):format(side.button.label) end
    rows[#rows + 1] = { text = title(), title = title, on = function() return DB.ui.swap end, press = function()
      DB.ui.swap = not DB.ui.swap
      changed(true)
    end, wanted = function() return not isFree() end }
  end
  return rows
end

local function controlsPage(f)
  local y = rowsCard(f, 0, Copy.show, showRows())
  local card
  y, card = rowsCard(f, y, Copy.placeAndKeys, placeRows())
  local reset = resetButton(f)
  reset:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -10)
  local hint = heading(f, "", 0, 0)
  hint:ClearAllPoints()
  hint:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -16)
  onUpdate(f, function() hint:SetText(DB.ui.locked and Copy.moveLocked or isFree() and Copy.moveEach or Copy.moveAny) end)
  return y - 4 + CHIP + GAP
end

ns.Settings.AddPage(Copy.tabControls, controlsPage)

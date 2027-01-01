local _, ns = ...

-- The settings, page "Controls": what is on the screen, where, its keys, and "Reset all".
local Widgets, Copy, DB, Combat = ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local changed, heading, onUpdate, newCard = Page.Changed, Page.Heading, Page.OnUpdate, Page.Card
local PAD, GAP, INNER, EDGE, CHIP = Widgets.PAD, Widgets.GAP, Page.INNER, Page.EDGE, Page.CHIP

-- In the bar, the small buttons are always part of it.
local function inBar() return DB.ui.look == "bar" end

-- "Water, food, gem", or one word for them when they are many.
local function quickNames()
  local names = {}
  for i, b in ipairs(ns.Quick.list) do names[i] = i == 1 and b.need.short or b.need.short:lower() end
  return #names <= 3 and table.concat(names, ", ") or Copy.showQuick
end

-- After a change of what is on the screen.
local function showAll()
  ns.Classes.Tell("Refresh")
  ns.Map.Refresh()
  changed(true)
end

-- What is on the screen until the player turns it off. has is false when the class does not have it, and
-- fixed() says when the choice has no meaning.
local function showRows()
  local side, hide, rows = ns.Classes.side and ns.Classes.side.button or {}, function() return DB.ui.hide end, {}
  for _, t in ipairs({
    { key = side.key, text = side.show, has = side.key ~= nil },
    { key = "quick", text = quickNames(), has = #ns.Quick.list > 0, fixed = inBar },
    { key = "hold", text = ns.Hold.Title(), has = ns.Hold.Title() ~= nil },
    { key = "minimap", text = Copy.showMinimap, has = true },
  }) do
    if t.has then
      rows[#rows + 1] = { text = t.text, fixed = t.fixed, on = function() return not hide()[t.key] end, press = function()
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
    ns.Move.Refresh()
    showAll()
    ns.Print(Copy.resetDone)
  end, true))
  return b
end

-- Only for a class with a button of its own. In the ring it changes places with the small buttons.
local function placeRows()
  local side, rows = ns.Classes.side, {}
  if side then
    rows[1] = { text = Copy.swap:format(side.button.label), on = function() return DB.ui.swap end, press = function()
      DB.ui.swap = not DB.ui.swap
      changed(true)
    end }
  end
  rows[#rows + 1] = { text = Copy.lockTile, on = function() return DB.ui.locked end, press = function()
    ns.Move.SetLocked(not DB.ui.locked)
  end }
  rows[#rows + 1] = { text = Copy.keys, control = keysButton }
  return rows
end

local function controlsPage(f)
  local y = rowsCard(f, 0, Copy.show, showRows())
  y = rowsCard(f, y, Copy.placeAndKeys, placeRows())
  local reset = resetButton(f)
  reset:SetPoint("TOPRIGHT", -PAD, -(y - 4))
  local hint = heading(f, "", PAD, y + 2)
  onUpdate(f, function() hint:SetText(DB.ui.locked and Copy.moveLocked or Copy.moveAny) end)
  return y - 4 + CHIP + GAP
end

ns.Settings.AddPage(Copy.tabControls, controlsPage)

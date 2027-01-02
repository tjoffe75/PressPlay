local _, ns = ...

-- The settings, page "Controls": what is on the screen, the keys, and "Reset all".
local Widgets, Copy, DB, Combat = ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local changed, onUpdate = Page.Changed, Page.OnUpdate
local GAP, CHIP = Widgets.GAP, Page.CHIP

local showAll = Page.ShowAll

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

local function dotsSwitch(card)
  local ways = { { Copy.dotsIcons, "icons" }, { Copy.dotsBars, "bars" }, { Copy.off, "off" } }
  return Page.Named(card, Widgets.Switch(card, 190, ways, function() return DB.ui.dots end, function(how)
    DB.ui.dots = how
    changed(true)
  end), Copy.dots)
end

-- One icon for each of the player's own, to take it away or back.
local function dotIcons(card)
  local f, size, gap = CreateFrame("Frame", nil, card), 26, #ns.Class.dots > 7 and 3 or 8 -- there is a word before them
  local icons = {}
  f:SetHeight(CHIP)
  for i, dot in ipairs(ns.Class.dots) do
    local b = CreateFrame("Button", nil, f)
    b.dot, icons[i] = dot, b
    b:SetSize(size, size)
    b.Icon = ns.Style.Icon(b, size)
    b.Icon:SetPoint("CENTER")
    b.Icon:Set(nil, nil, dot.icon)
    Widgets.Tooltip(b, function() return dot.name, Copy.clickChange end)
    b:SetScript("OnClick", Combat.Guard(function()
      ns.Dots.Hide(dot, not ns.Dots.Hidden(dot))
      showAll()
    end))
  end
  onUpdate(card, function()
    local learned, n = ns.Dots.Learned(), 0
    for _, b in ipairs(icons) do
      local has, off = tContains(learned, b.dot), ns.Dots.Hidden(b.dot)
      b:SetShown(has)
      b.Icon:SetDesaturated(off)
      b.Icon:SetAlpha(off and 0.35 or 1)
      if has then
        b:SetPoint("LEFT", n * (size + gap), 0)
        n = n + 1
      end
    end
    f:SetWidth(math.max(1, n * (size + gap) - gap))
  end)
  return f
end

-- What is on the screen until the player turns it off. has is false when the class does not have it.
local function showRows()
  local side, hide, rows = ns.Classes.side and ns.Classes.side.button or {}, function() return DB.ui.hide end, {}
  for _, t in ipairs({
    { key = side.key, text = side.label, has = side.key ~= nil },
    { text = ns.SmallButtons.Title(), has = #ns.SmallButtons.column > 0, control = smallChips },
    { key = "counter", text = ns.Counter.Title(), has = ns.Counter.Title() ~= nil },
    { key = "totems", text = ns.Totems.Title(), has = ns.Totems.Any() },
    { key = "hold", text = ns.Holds.Title(), has = ns.Holds.Title() ~= nil },
    { text = ns.Dots.Title(), has = ns.Dots.Title() ~= nil, control = dotsSwitch },
    { text = Copy.dotsWhich, has = #(ns.Class.dots or {}) > 1, control = dotIcons },
    { key = "procs", text = Copy.alerts, has = #ns.Alerts.All() > 0 },
    { key = "announce", text = ns.Announce.Title(), has = ns.Announce.Title() ~= nil },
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

local function keysButton(card)
  local b = Widgets.Chip(card, Copy.change)
  b:SetSize(72, 24)
  b:SetScript("OnClick", ns.Keys.Open)
  return b
end

local function resetButton(f)
  local b = Page.AskTwice(Widgets.Chip(f, ""), Copy.reset, function()
    DB.Reset()
    ns.Move.Refresh()
    showAll()
    ns.Print(Copy.resetDone)
  end)
  b:SetSize(100, CHIP)
  Widgets.Tooltip(b, function() return Copy.reset, Copy.resetHelp end)
  return b
end

local function controlsPage(f)
  local y = Page.Rows(f, 0, Copy.show, showRows())
  local bottom, card = Page.Rows(f, y, nil, { { text = Copy.keys, control = keysButton } })
  local reset = resetButton(f)
  reset:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -10)
  return bottom - 4 + CHIP + GAP
end

ns.Settings.AddPage(Copy.tabControls, controlsPage)

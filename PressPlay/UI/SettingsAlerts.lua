local _, ns = ...

-- The settings, page "Alerts": a row with every proc and reminder there is, a row for each group with those in it, and
-- under them the choices for the one that is picked. An icon is dragged from the top row to each group it should be
-- in, from one group to another to move it, and out of the window to take it away. What is in no group is turned off.
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local onUpdate = Page.OnUpdate
local PAD, INNER, EDGE, CHIP = Widgets.PAD, Page.INNER, Page.EDGE, Page.CHIP
local Alerts = ns.Alerts
local ICON, WIDE, STEP = 36, 220, 44 -- an icon in a row, a switch on the card, and from one icon to the next
local ROW, NEXT, FIRST, LAST = 44, 49, 76, 138 -- a row, from one to the next, and where its icons begin and end

local picked -- the one whose choices are shown
local EVERY = 0 -- the row with all of them, above group 1
local rows, held = {}, nil -- the row of each group, and the icon that is being dragged

-- The player's own. Without any, all of them, to see what there is.
local function shownOnes()
  local own = {}
  for _, item in ipairs(Alerts.All()) do
    if Alerts.IsOwn(item) then own[#own + 1] = item end
  end
  return #own > 0 and own or Alerts.All()
end

-- Saves a choice for the picked one, and shows it.
local function save(field, value)
  DB.Proc(picked.key)[field] = value
  Page.Changed(true)
end

-- Dragging an icon to another group -----------------------------------------------------------

-- The row it would land in, or nil where nothing would happen. Outside the window that is the row with all of them, which
-- takes it out of its group.
local function target()
  local to = not ns.Settings.frame:IsMouseOver() and EVERY or nil
  for group = EVERY, DB.GROUPS do
    if rows[group]:IsMouseOver() then to = group end
  end
  return to ~= held.group and to or nil
end

local function light(group)
  for i = EVERY, DB.GROUPS do rows[i].Edge:SetShown(i == group) end
end

local function take(b)
  held, picked = b, b.item
  ns.Settings.Refresh()
  GameTooltip:Hide()
  b:SetFrameStrata("TOOLTIP")
  b:StartMoving()
  b.Ticker = C_Timer.NewTicker(0.05, function() light(target()) end) -- only while it is held
end

-- Without a row it goes back to where it was.
local function letGo(group)
  local b = held
  if not b then return end
  held = nil
  b.Ticker:Cancel()
  b:StopMovingOrSizing()
  b:SetFrameStrata("DIALOG")
  light(nil)
  if not group then return ns.Settings.Refresh() end
  if group ~= EVERY then Alerts.Put(b.item, group) end
  if b.group ~= EVERY then Alerts.Take(b.item, b.group) end
  Page.Changed(true)
end

-- The size of all in the group. A click takes the next one, and after the largest the smallest.
local function sizeChip(f, row, group)
  local chip = Widgets.Chip(row, "")
  chip.sizeOf = group
  chip:SetSize(42, 22)
  chip:SetPoint("RIGHT", -EDGE - 44, 0)
  chip:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  Widgets.Tooltip(chip, function() return Copy.groupSize, Copy.groupSizeHelp end)
  chip:SetScript("OnClick", Combat.Guard(function(_, button)
    local sizes = DB.GROUP_SIZES
    local i = button == "RightButton" and -1 or 1
    for at, size in ipairs(sizes) do
      if size == (DB.class.groupSizes[group] or 1) then i = i + at break end
    end
    DB.class.groupSizes[group] = sizes[(i - 1) % #sizes + 1]
    Page.Changed(true)
  end))
  onUpdate(f, function()
    chip.Label:SetFormattedText("%d%%", (DB.class.groupSizes[group] or 1) * 100)
    chip:SetOn(false)
  end)
end

-- Three dots that lie or stand as the group does. A click turns it.
local function turnChip(f, row, group)
  local chip, dots = Widgets.Chip(row, ""), {}
  chip.turnOf = group
  chip:SetSize(24, 22)
  chip:SetPoint("RIGHT", -EDGE - 92, 0)
  for i = 1, 3 do dots[i] = Style.Picture(chip, 4, "disc", "text", "OVERLAY") end
  Widgets.Tooltip(chip, function() return DB.class.columns[group] and Copy.column or Copy.sideBySide, Copy.clickChange end)
  chip:SetScript("OnClick", Combat.Guard(function()
    DB.class.columns[group] = not DB.class.columns[group] or nil
    Page.Changed(true)
  end))
  onUpdate(f, function()
    local down = DB.class.columns[group]
    chip:SetOn(false)
    for i, dot in ipairs(dots) do
      dot:ClearAllPoints()
      dot:SetPoint("CENTER", down and 0 or (i - 2) * 6, down and (i - 2) * 6 or 0)
    end
  end)
end

local function groupRow(f, group)
  local row = CreateFrame("Frame", nil, f)
  row.group = group
  row:SetSize(INNER, ROW)
  row:SetPoint("TOPLEFT", PAD, -group * NEXT)
  Style.Box(row, "round10", "tile")
  row.Edge = Style.Box(row, "edge10", "accent", "OVERLAY")
  row.Edge:Hide()
  local name = Style.Text(row, 12)
  name:SetPoint("LEFT", EDGE, 0)
  name:SetText(group == EVERY and Copy.every or Copy.groupName:format(group))
  if group == EVERY then return row end
  local toggle = Widgets.Toggle(row, Copy.groupName:format(group))
  toggle:SetPoint("RIGHT", -EDGE, 0)
  toggle:SetScript("OnClick", Combat.Guard(function()
    DB.class.offGroups[group] = not DB.class.offGroups[group] or nil
    Page.Changed(true)
  end))
  onUpdate(f, function() toggle:SetOn(not DB.class.offGroups[group]) end)
  sizeChip(f, row, group)
  turnChip(f, row, group)
  return row
end

local function iconButton(f, item, group)
  local b = CreateFrame("Button", nil, f)
  b:SetSize(ICON, ICON)
  b.item, b.group = item, group
  Style.Picture(b, ICON, "disc", "tile", "BORDER"):SetPoint("CENTER")
  local icon, ring = Style.Icon(b, ICON - 8), Style.Picture(b, ICON + 2, "ring1", "accent", "OVERLAY")
  icon:SetPoint("CENTER")
  icon:Set(nil, Alerts.Spell(item), item.icon)
  ring:SetPoint("CENTER")
  Widgets.Tooltip(b, function() return item.name, not Alerts.IsOwn(item) and Copy.notYet or nil end)
  b:SetScript("OnClick", function()
    picked = item
    ns.Settings.Refresh()
  end)
  b:SetMovable(true)
  b:RegisterForDrag("LeftButton")
  b:SetScript("OnDragStart", Combat.Guard(function() take(b) end))
  b:SetScript("OnDragStop", function() letGo(held and target()) end)
  b:SetScript("OnHide", function() if held == b then letGo(nil) end end) -- the window was closed meanwhile
  function b:Update() ring:SetShown(item == picked) end
  return b
end

-- From one icon to the next.
local function stepFor(group, number)
  return math.min(STEP, (INNER - FIRST - ICON - (group == EVERY and EDGE or LAST)) / math.max(1, number - 1))
end

-- The icons of one row, side by side, closer when there are many. An icon is made when it is first needed.
local function fill(f, group, list)
  local icons, row = {}, rows[group]
  for _, b in pairs(row.Icons) do
    if b ~= held then b:Hide() end -- hiding the one that is dragged would let it go
  end
  for _, item in ipairs(list) do
    if group == EVERY or not DB.Proc(item.key).off and Alerts.In(item, group) then
      row.Icons[item.key] = row.Icons[item.key] or iconButton(f, item, group)
      icons[#icons + 1] = row.Icons[item.key]
    end
  end
  local step = stepFor(group, #icons)
  for i, b in ipairs(icons) do
    b:Show()
    b:Update()
    b:SetAlpha(DB.class.offGroups[group] and 0.4 or 1)
    if b ~= held then
      b:ClearAllPoints()
      b:SetPoint("LEFT", row, "LEFT", FIRST + (i - 1) * step, 0)
    end
  end
end

-- They follow the talents, so they are placed each time.
local function groupRows(f)
  for group = EVERY, DB.GROUPS do
    rows[group] = groupRow(f, group)
    rows[group].Icons = {}
  end
  onUpdate(f, function()
    local list = shownOnes()
    if not tContains(list, picked) then picked = list[1] end
    for group = EVERY, DB.GROUPS do fill(f, group, list) end
  end)
end

local function row(card, y, text, options, get, set)
  local control = Page.Named(card, Widgets.Switch(card, WIDE, options, get, set), text)
  control:SetPoint("TOPRIGHT", -EDGE, -y)
  control.Words = Widgets.Beside(control, text, EDGE)
  return control
end

-- The parts to show. Only those the proc has, so that every choice does something.
local function partChips(card, y)
  local chips = {}
  for i, part in ipairs({
    { text = Copy.procName, field = "noName", has = function() return not Alerts.IsReminder(picked) end },
    { text = Copy.procTime, field = "noTime", has = function()
      return not picked.timeless and not Alerts.IsReminder(picked) and not Alerts.IsOpening(picked)
    end },
    { text = Copy.procCount, field = "noCount", has = function() return picked.stacks end },
  }) do
    local chip = Widgets.Chip(card, part.text)
    chip.part = part
    chip:SetSize((WIDE - 2 * 6) / 3, CHIP)
    chip:SetScript("OnClick", Combat.Guard(function()
      save(part.field, not DB.Proc(picked.key)[part.field] or nil)
    end))
    chips[i] = chip
  end
  local words = Widgets.Beside(chips[1], Copy.procShow, EDGE)
  onUpdate(card, function()
    local x = WIDE
    words:SetShown(not Alerts.IsReminder(picked))
    for _, chip in ipairs(chips) do
      chip:SetShown(chip.part.has())
      chip:SetOn(not DB.Proc(picked.key)[chip.part.field])
      chip:SetPoint("TOPRIGHT", -EDGE - x + chip:GetWidth(), -y)
      if chip:IsShown() then x = x - chip:GetWidth() - 6 end
    end
  end)
end

-- "Lights up when it is time for Pyroblast.", when the name does not say so itself.
local function pressText()
  local spell = picked.press and C_Spell.GetSpellName(picked.press[1])
  return spell and spell ~= picked.name and Copy.procPress:format(spell) or ""
end

local function helpText()
  if not Alerts.IsOwn(picked) then return Copy.notYet end
  if picked.worn then return Copy.wornHelp end
  if Alerts.IsWarning(picked) then return Copy.warnHelp end
  if Alerts.IsOpening(picked) then return Copy.openHelp end
  if Alerts.IsShield(picked) then return picked.quiet and Copy.gaugeHelp or Copy.remindHelp end
  return pressText()
end

local function procCard(f, y)
  local card = Page.Card(f, y)
  local name = Style.Text(card, 13)
  name:SetPoint("TOPLEFT", EDGE, -16)
  local toggle = Widgets.Toggle(card, Copy.procs)
  toggle:SetPoint("TOPRIGHT", -EDGE, -14)
  toggle:SetHitRectInsets(-(INNER - 60), -EDGE, -8, -8)
  toggle:SetScript("OnClick", Combat.Guard(function() save("off", not DB.Proc(picked.key).off or nil) end))
  Widgets.Line(card, 46, EDGE)
  row(card, 56, Copy.size, { { Copy.small, 0.8 }, { Copy.normal, 1 }, { Copy.large, 1.25 } },
    function() return DB.Proc(picked.key).size end, function(size) save("size", size) end)
  partChips(card, 98)
  local remind = row(card, 98, Copy.showIt, { { Copy.inCombat, false }, { Copy.always, true } },
    function() return DB.Proc(picked.key).always == true end, function(always) save("always", always or nil) end)
  local gauges = { { Copy.ring, "ring" }, { Copy.arcs, "arcs" }, { Copy.off, "off" } }
  local gauge = row(card, 140, Copy.shieldLeft, gauges, function() return ns.ShieldGauge.Choice(picked) end,
    function(which) save("gauge", which ~= "ring" and which or nil) end)
  -- A click plays it, so that the player hears what it is.
  local sounds = { { Copy.off, "none" }, { Copy.soundSoft, "soft" }, { Copy.soundClear, "clear" } }
  local sound = row(card, 140, Copy.sound, sounds, function() return DB.Proc(picked.key).sound or "none" end, function(which)
    save("sound", which ~= "none" and which or nil)
    if which ~= "none" then PlaySoundFile(ns.Procs.SoundFile(which), "Master") end
  end)
  -- At how many, for one that is counted. Without a sound there would be nothing to hear, so it gets the soft one.
  local function chosen() return DB.Proc(picked.key).at or picked.counts and picked.counts.most end
  local ats, numbers = {}, {}
  for most = 1, 4 do -- a row for each number there can be at most
    numbers[most] = { tostring(most), most }
    for _, proc in ipairs(ns.Class.procs or {}) do
      if proc.counts and proc.counts.most == most and not ats[most] then
        ats[most] = row(card, 180, Copy.soundAt, numbers, chosen, function(number)
          local p = DB.Proc(picked.key)
          p.sound = p.sound or "soft"
          save("at", number)
          PlaySoundFile(ns.Procs.SoundFile(p.sound), "Master")
        end)
      end
    end
  end
  local help = Style.Text(card, 11, "muted")
  help:SetPoint("BOTTOMLEFT", EDGE, 12)
  card:SetHeight(218)
  onUpdate(card, function()
    name:SetText(picked.name)
    toggle:SetOn(not DB.Proc(picked.key).off)
    local remindOnly, counted = Alerts.IsShield(picked), picked.counts ~= nil
    -- The game plays a sound only for what it can look for by its number, and we for what is counted or lit by us.
    local heard = picked.auras ~= nil or counted or Alerts.IsOpening(picked)
    local parts = { [sound] = heard, [remind] = remindOnly, [gauge] = remindOnly }
    for most, at in pairs(ats) do parts[at] = counted and picked.counts.most == most end
    for control, shown in pairs(parts) do
      control:SetShown(shown)
      control.Words:SetShown(shown)
    end
    help:SetText(helpText())
    help:SetShown(not counted) -- the row with the numbers is there
  end)
  return card
end

local function hintText()
  if DB.ui.hide.procs then return Copy.procsOff end
  return DB.ui.locked and Copy.moveLocked or Copy.procMove
end

local function alertsPage(f)
  local y = (DB.GROUPS + 1) * NEXT + 6
  picked = shownOnes()[1]
  groupRows(f)
  local card = procCard(f, y)
  local hint = Page.Heading(f, "", PAD, y + card:GetHeight() + 12)
  hint:SetJustifyH("LEFT")
  hint:SetSpacing(4)
  onUpdate(f, function() hint:SetText(hintText()) end)
  return y + card:GetHeight() + 54
end

ns.Settings.AddPage(Copy.alerts, alertsPage, function() return #Alerts.All() > 0 end)

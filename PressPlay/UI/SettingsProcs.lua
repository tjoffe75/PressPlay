local _, ns = ...

-- The settings, page "Procs": a row of icons, and under it the choices for the one that is picked.
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local onUpdate = Page.OnUpdate
local PAD, INNER, EDGE, CHIP = Widgets.PAD, Page.INNER, Page.EDGE, Page.CHIP
local ICON, WIDE = 46, 220 -- an icon in the row, and a switch on the card

local picked -- the proc whose choices are shown

-- The player's own first one, until another is picked.
local function first()
  for _, proc in ipairs(ns.Class.procs) do
    if ns.Procs.IsOwn(proc) then return proc end
  end
  return ns.Class.procs[1]
end

local function iconButton(f, proc)
  local b = CreateFrame("Button", nil, f)
  b:SetSize(ICON, ICON)
  b.proc = proc
  Style.Picture(b, ICON, "disc", "tile", "BORDER"):SetPoint("CENTER")
  local icon, ring = Style.Icon(b, ICON - 8), Style.Picture(b, ICON + 2, "ring1", "accent", "OVERLAY")
  icon:SetPoint("CENTER")
  icon:Set(nil, proc.press and proc.press[1], proc.icon)
  ring:SetPoint("CENTER")
  Widgets.Tooltip(b, function() return proc.name, not ns.Procs.IsOwn(proc) and Copy.notYet or nil end)
  b:SetScript("OnClick", function()
    picked = proc
    ns.Settings.Refresh()
  end)
  onUpdate(f, function()
    local off = DB.Proc(proc.key).off
    icon:SetDesaturated(off == true)
    icon:SetAlpha(off and 0.4 or 1)
    ring:SetShown(proc == picked)
  end)
  return b
end

-- Saves a choice for the picked one, and shows it.
local function save(field, value)
  DB.Proc(picked.key)[field] = value
  Page.Changed(true)
end

local function row(card, y, text, options, field, set)
  local control = Page.Named(card, Widgets.Switch(card, WIDE, options, function()
    return DB.Proc(picked.key)[field] or "none"
  end, set), text)
  control:SetPoint("TOPRIGHT", -EDGE, -y)
  control.Words = Widgets.Beside(control, text, EDGE)
  return control
end

-- The parts to show. Only those the proc has, so that every choice does something.
local function partChips(card, y)
  local chips = {}
  for i, part in ipairs({
    { text = Copy.procName, field = "noName", has = function() return true end },
    { text = Copy.procTime, field = "noTime", has = function() return not picked.timeless end },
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
  Widgets.Beside(chips[1], Copy.procShow, EDGE)
  onUpdate(card, function()
    local x = WIDE
    for _, chip in ipairs(chips) do
      chip:SetShown(chip.part.has())
      chip:SetOn(not DB.Proc(picked.key)[chip.part.field])
      chip:SetPoint("TOPRIGHT", -EDGE - x + chip:GetWidth(), -y)
      if chip:IsShown() then x = x - chip:GetWidth() - 6 end
    end
  end)
end

-- "Lights up when it is time for Pyroblast.", when the name does not say so itself.
local function helpText()
  if not ns.Procs.IsOwn(picked) then return Copy.notYet end
  local spell = picked.press and C_Spell.GetSpellName(picked.press[1])
  return spell and spell ~= picked.name and Copy.procPress:format(spell) or ""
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
  row(card, 56, Copy.size, { { Copy.small, 0.8 }, { Copy.normal, 1 }, { Copy.large, 1.25 } }, "size",
    function(size) save("size", size) end)
  partChips(card, 98)
  -- A click plays it, so that the player hears what it is.
  local sounds = { { Copy.soundNone, "none" }, { Copy.soundSoft, "soft" }, { Copy.soundClear, "clear" } }
  local sound = row(card, 136, Copy.sound, sounds, "sound", function(which)
    save("sound", which ~= "none" and which or nil)
    if which ~= "none" then PlaySoundFile(ns.Procs.SoundFile(which), "Master") end
  end)
  local help = Style.Text(card, 11, "muted")
  help:SetPoint("BOTTOMLEFT", EDGE, 12)
  card:SetHeight(204)
  onUpdate(card, function()
    name:SetText(picked.name)
    toggle:SetOn(not DB.Proc(picked.key).off)
    sound:SetShown(picked.auras ~= nil) -- the game plays it only for what it can look for by its number
    sound.Words:SetShown(picked.auras ~= nil)
    help:SetText(helpText())
  end)
  return card
end

local function hintText()
  if DB.ui.hide.procs then return Copy.procsOff end
  return DB.ui.locked and Copy.moveLocked or Copy.procMove
end

local function procsPage(f)
  local list = ns.Class.procs
  picked = first()
  local step = math.min(66, #list > 1 and (INNER - ICON) / (#list - 1) or 0)
  for i, proc in ipairs(list) do iconButton(f, proc):SetPoint("TOPLEFT", PAD + (i - 1) * step, -2) end
  local card = procCard(f, ICON + 16)
  local hint = Page.Heading(f, "", PAD, ICON + 16 + card:GetHeight() + 14)
  onUpdate(f, function() hint:SetText(hintText()) end)
  return ICON + 16 + card:GetHeight() + 44
end

ns.Settings.AddPage(Copy.procs, procsPage, function() return ns.Class.procs ~= nil end)

local _, ns = ...

-- For the pages of the settings: a line to choose one of the player's own things, such as a profile or a theme, with New and
-- Edit beside it, and what lies over the page while one is made or changed.
--   label, list       what it is, and the list of them (see Core/NamedList.lua)
--   get(), set(id)    the one in use
--   words             new, change, taken, full, stays (why a fixed one cannot be changed), help (for New)
--   suggest()         a name for a new one
--   rows(sheet, update)  lines for the card, under the name. They call update() after a change
--   hint(id)          words under the card. id is nil for a new one, here and below
--   open(id)          it is opened
--   save(id, name)    create it, or change it
--   delete(id)
--   colors(id), closed()  optional: the colors to show in the list, and what to do when it is closed in any way
local Widgets, Style, Copy, Combat = ns.Widgets, ns.Style, ns.Copy, ns.Combat
local Page = ns.Settings.Page
local PAD, GAP, INNER, CHIP = Widgets.PAD, Widgets.GAP, Page.INNER, Page.CHIP
local SMALL, BUTTON = 60, 100 -- New and Edit, and the buttons under the card
Page.WIDE = 210 -- the controls on the card

local function newSheet(page, spec)
  local f = CreateFrame("Frame", nil, page)
  f:SetAllPoints()
  f:SetFrameLevel(page:GetFrameLevel() + 30)
  f:EnableMouse(true)
  f:EnableMouseWheel(true) -- nothing under it is changed
  f:Hide()
  f.Updates = {}
  Style.Box(f, "round6", "panel")
  local list, words = spec.list, spec.words
  local id, typed -- the one that is changed, and its name

  local function update()
    for _, fn in ipairs(f.Updates) do fn() end
  end
  local function close() f:Hide() end

  local name
  local rows = spec.rows(f, update)
  tinsert(rows, 1, { text = Copy.name, control = function(parent)
    name = Widgets.Field(parent, Page.WIDE, function() return typed end, function(text) typed = text end)
    name:SetMaxLetters(list.LETTERS)
    name:SetScript("OnTextChanged", function(_, byPlayer)
      if byPlayer then
        typed = name:GetText()
        update()
      end
    end)
    return Page.Named(f, name, Copy.name)
  end })
  local _, card = Page.Rows(f, 20, nil, rows)
  local title = Page.Heading(f, "", PAD, 0)
  local hint = Page.Heading(f, "", 0, 0)
  hint:ClearAllPoints()
  hint:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -10)
  hint:SetWidth(INNER)
  hint:SetJustifyH("LEFT")
  hint:SetSpacing(4)

  local ok, cancel = Widgets.Tile(f, ""), Widgets.Chip(f, Copy.cancel)
  ok.Label:ClearAllPoints()
  ok.Label:SetPoint("CENTER")
  ok:SetOn(true)
  ok:SetSize(BUTTON, CHIP)
  ok:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -56)
  ok:SetScript("OnClick", Combat.Guard(function()
    spec.save(id, typed)
    close()
  end, true))
  cancel:SetSize(BUTTON, CHIP)
  cancel:SetPoint("RIGHT", ok, "LEFT", -GAP, 0)
  cancel:SetScript("OnClick", close)
  local delete = Page.AskTwice(Widgets.Chip(f, ""), Copy.delete, function()
    spec.delete(id)
    close()
  end)
  delete:SetSize(BUTTON, CHIP)
  delete:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -56)

  Page.OnUpdate(f, function()
    title:SetText(id and words.change or words.new)
    ok.Label:SetText(id and Copy.save or Copy.create)
    hint:SetText(list.IsFree(typed, id) and spec.hint(id) or words.taken)
    Widgets.Allow(ok, list.IsName(typed, id))
    delete:SetShown(id ~= nil)
  end)
  f:SetScript("OnHide", function()
    close() -- also when another page was opened
    if spec.closed then spec.closed() end
  end)

  -- Changes that one, or makes a new one when which is nil.
  function f.Open(which, called)
    id, typed = which, called
    spec.open(id)
    update()
    f:Show()
    name:SetFocus()
  end
  return f
end

local function chip(f, text, x, y, press, tell)
  local b = Widgets.Chip(f, text)
  b:SetSize(SMALL, 30)
  b:SetPoint("TOPLEFT", x, -y)
  b:SetMotionScriptsWhileDisabled(true)
  b:SetScript("OnClick", Combat.Guard(press))
  Widgets.Tooltip(b, tell)
  return b
end

-- Gives back where the next part of the page begins.
function Page.Chooser(f, y, spec)
  local list, words, sheet = spec.list, spec.words, nil
  local function open(...)
    sheet = sheet or newSheet(f, spec)
    sheet.Open(...)
  end
  local function own() return list.Find(spec.get()) end
  Page.Heading(f, spec.label, PAD, y)
  y = y + 20
  local width = INNER - 2 * (SMALL + GAP)
  local picker = Page.Named(f, Widgets.Picker(f, width, list.List, spec.get, spec.set, spec.colors), spec.label)
  picker:SetPoint("TOPLEFT", PAD, -y)
  local new = chip(f, Copy.new, PAD + width + GAP, y, function() open(nil, spec.suggest()) end, function()
    return words.new, list.IsFull() and words.full:format(list.MOST) or words.help
  end)
  local edit = chip(f, Copy.edit, PAD + width + 2 * GAP + SMALL, y, function()
    open(spec.get(), own().name)
  end, function()
    return words.change, not own() and words.stays or nil
  end)
  Page.OnUpdate(f, function()
    Widgets.Allow(new, not list.IsFull())
    Widgets.Allow(edit, own() ~= nil)
  end)
  return y + 36 + GAP
end

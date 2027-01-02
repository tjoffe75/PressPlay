local _, ns = ...

-- The settings, at the top of the page "Look": which profile this character uses, and what lies over the page while a
-- profile is made or changed.
local Widgets, Style, Copy, Combat, Profiles = ns.Widgets, ns.Style, ns.Copy, ns.Combat, ns.Profiles
local Page = ns.Settings.Page
local PAD, GAP, INNER, CHIP = Widgets.PAD, Widgets.GAP, Page.INNER, Page.CHIP
local SMALL, WIDE, BUTTON = 60, 210, 100 -- New and Edit, the controls on the card, and the buttons under it
local NOTHING = "nothing" -- to start from

-- From now on this character uses this one.
local function use(id)
  Profiles.Use(id)
  ns.Move.Refresh()
  Page.ShowAll()
end

-- What lies over the page. Open(id) changes that profile, and Open() makes a new one.
local function newSheet(page)
  local f = CreateFrame("Frame", nil, page)
  f:SetAllPoints()
  f:SetFrameLevel(page:GetFrameLevel() + 30)
  f:EnableMouse(true)
  f:EnableMouseWheel(true) -- nothing under it is changed
  f:Hide()
  f.Updates = {}
  Style.Box(f, "round6", "panel")
  local id, typed, from -- the one that is changed, its name, and what a new one starts from

  local function update()
    for _, fn in ipairs(f.Updates) do fn() end
  end
  local function close() f:Hide() end
  local function save()
    if id then
      Profiles.Rename(id, typed)
      ns.Settings.Refresh()
    else
      use(Profiles.New(typed, from ~= NOTHING and from or nil))
    end
    close()
  end

  local name
  local _, card = Page.Rows(f, 20, nil, {
    { text = Copy.profileName, control = function(parent)
      name = Widgets.Field(parent, WIDE, function() return typed end, function(text) typed = text end)
      name:SetMaxLetters(Profiles.LETTERS)
      name:SetScript("OnTextChanged", function(_, byPlayer)
        if byPlayer then
          typed = name:GetText()
          update()
        end
      end)
      return Page.Named(f, name, Copy.profileName)
    end },
    { text = Copy.profileFrom, wanted = function() return not id end, control = function(parent)
      local function options()
        local list = Profiles.List()
        list[#list + 1] = { Copy.profileNothing, NOTHING }
        return list
      end
      local picker = Widgets.Picker(parent, WIDE, options, function() return from end, function(value)
        from = value
        update()
      end)
      picker:SetHeight(CHIP)
      return Page.Named(f, picker, Copy.profileFrom)
    end },
  })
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
  ok:SetScript("OnClick", Combat.Guard(save, true))
  cancel:SetSize(BUTTON, CHIP)
  cancel:SetPoint("RIGHT", ok, "LEFT", -GAP, 0)
  cancel:SetScript("OnClick", close)
  local delete = Page.AskTwice(Widgets.Chip(f, ""), Copy.profileDelete, function()
    Profiles.Delete(id)
    close()
    use(Profiles.Id())
  end)
  delete:SetSize(BUTTON, CHIP)
  delete:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -56)

  Page.OnUpdate(f, function()
    title:SetText(id and Copy.profileChange or Copy.profileNew)
    ok.Label:SetText(id and Copy.save or Copy.create)
    hint:SetText(Profiles.IsFree(typed, id) and (id and Copy.profileShared or Copy.profileHas) or Copy.profileTaken)
    Widgets.Allow(ok, Profiles.IsName(typed, id))
    delete:SetShown(id ~= nil)
  end)
  f:SetScript("OnHide", close) -- also when another page was opened

  function f.Open(which, called)
    id, from = which, Profiles.Id()
    typed = called or ""
    update()
    f:Show()
    name:SetFocus()
  end
  return f
end

local function chip(f, text, x, press, tell)
  local b = Widgets.Chip(f, text)
  b:SetSize(SMALL, 30)
  b:SetPoint("TOPLEFT", x, -20)
  b:SetMotionScriptsWhileDisabled(true)
  b:SetScript("OnClick", Combat.Guard(press))
  Widgets.Tooltip(b, tell)
  return b
end

-- A new one is called after the character, if there is none with that name.
local function suggested()
  local name = UnitName("player")
  return Profiles.IsFree(name) and name or ""
end

-- Gives back where the next part of the page begins.
function Page.Profile(f)
  local sheet
  local function open(...)
    sheet = sheet or newSheet(f)
    sheet.Open(...)
  end
  Page.Heading(f, Copy.profile, PAD, 0)
  local width = INNER - 2 * (SMALL + GAP)
  local picker = Page.Named(f, Widgets.Picker(f, width, Profiles.List, Profiles.Id, use), Copy.profile)
  picker:SetPoint("TOPLEFT", PAD, -20)
  local new = chip(f, Copy.new, PAD + width + GAP, function() open(nil, suggested()) end, function()
    return Copy.profileNew, Profiles.IsFull() and Copy.profileFull:format(Profiles.MOST) or Copy.profileHas
  end)
  local edit = chip(f, Copy.edit, PAD + width + 2 * GAP + SMALL, function()
    open(Profiles.Id(), ns.DB.ui.name)
  end, function()
    return Copy.profileChange, Profiles.Id() == Profiles.DEFAULT and Copy.profileStays or nil
  end)
  Page.OnUpdate(f, function()
    Widgets.Allow(new, not Profiles.IsFull())
    Widgets.Allow(edit, Profiles.Id() ~= Profiles.DEFAULT)
  end)
  return 56 + GAP
end

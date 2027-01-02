local ns = PressPlay

-- The window for who gives what in the group: a row for each paladin, and a column for each class and for the aura. It only
-- shows what is in Core/Blessings.lua, and hands on every click to it.
local Window = {
  button = { key = "blessings", label = "Blessings", picture = "Interface\\AddOns\\PressPlay_Paladin\\Media\\blessings" },
}
ns.BlessingsWindow = Window
ns.Classes.AddPart(Window)

local WORDS = {
  title = "Blessings: who gives what",
  aura = "Aura",
  told = "Connected",
  deaf = "No PallyPower",
  share = "Share out for me",
  shareHelp = "Gives every class what it has most use for, and nobody the same twice. "
    .. "You share with the paladins you may change.",
  clear = "Clear",
  clearHelp = "Takes away what is agreed. Then PressPlay picks for you again.",
  pale = "Pale: PressPlay picks for you.",
  clicks = "Left-click: another one.  Right-click: one player.",
  lead = "You lead: you decide for every paladin.",
  say = "Tell in chat",
  sayHelp = "Writes who gives what in the chat of your group, for paladins without PallyPower or PressPlay.",
  change = "another one",
  one = "one player gets another",
  none = "Nothing",
  automatic = "PressPlay picks this",
  forClass = "%s for %s",
  notYours = "Only this paladin, the leader and the assistants can change this.",
  nobodyHears = "This paladin has neither PallyPower nor PressPlay. Press Tell in chat when you are done.",
  nobody = "Nobody of this class is in your group.",
  asClass = "As the class",
}
local Style, Widgets, Copy, Combat = ns.Style, ns.Widgets, ns.Copy, ns.Combat
local Blessings = ns.Blessings
local CLASSES = Blessings.CLASSES

local PAD, NAME, CELL, AURA, ROW, ICON = Widgets.PAD, 122, 46, 62, 46, 30
local BUTTON = 112
local WIDTH, TOP = 2 * PAD + NAME + #CLASSES * CELL + AURA, 104 -- where the rows begin

local function className(class) return LOCALIZED_CLASS_NAMES_MALE[class] or class end

local function nameOf(what, key)
  local choice = key and Blessings.Choice(what, key)
  return choice and choice.name or WORDS.none
end

-- After a change, by the player or by somebody else in the group.
function Blessings.changed()
  ns.BigButton.Refresh()
  Window.Refresh()
end

-- What stands in a cell, and whether it is only what PressPlay picks.
local function inCell(name, class)
  if not class then return "aura", Blessings.Aura(name) end
  if name == Blessings.Me() and not Blessings.IsSet(name) then return "blessing", Blessings.Automatic(class), true end
  return "blessing", Blessings.Row(name).classes[class]
end

-- One player gets another -------------------------------------------------------

local People = {}

local function personRow(f, i)
  local b = CreateFrame("Button", nil, f)
  b:SetSize(170, 26)
  b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 26)
  Style.Hover(b, "round6")
  b.Icon = Style.Icon(b, 20)
  b.Icon:SetPoint("LEFT", 4, 0)
  b.Name = Style.Text(b, 11)
  b.Name:SetPoint("LEFT", 32, 0)
  b.Name:SetPoint("RIGHT", -4, 0)
  b.Name:SetJustifyH("LEFT")
  b.Name:SetWordWrap(false)
  Widgets.Tooltip(b, function()
    local key = Blessings.Row(f.paladin).people[b.player]
    return b.player, key and nameOf("blessing", key) or WORDS.asClass, Copy.leftClick:format(WORDS.change)
  end)
  b:SetScript("OnClick", Combat.Guard(function()
    Blessings.StepPerson(f.paladin, f.class, b.player)
  end))
  return b
end

-- key: what the class gets. It is pale, because this one has nothing of its own.
local function paintPerson(b, player, own, key)
  local choice = (own or key) and Blessings.Choice("blessing", own or key)
  b.player = player
  b.Icon:SetShown(choice ~= nil)
  if choice then b.Icon:Set(nil, choice.spells[1]) end
  b.Icon:SetAlpha(own and 1 or 0.35)
  b.Name:SetText(player)
  Style.Paint(b.Name, own and "text" or "muted")
  b:Show()
end

-- Gives back how many they are.
local function fillPeople()
  local f, n = People.frame, 0
  local _, key = inCell(f.paladin, f.class)
  for _, one in ipairs(Blessings.Others()) do
    if one.class == f.class then
      n = n + 1
      f.Rows[n] = f.Rows[n] or personRow(f, n)
      paintPerson(f.Rows[n], one.name, Blessings.Row(f.paladin).people[one.name], key)
    end
  end
  for i = n + 1, #f.Rows do f.Rows[i]:Hide() end
  f:SetSize(182, n * 26 + 12)
  return n
end

-- Opens under the cell, and a second click closes it.
local function togglePeople(cell)
  if not People.frame then
    People.frame = Widgets.Panel("PressPlayBlessingsPeople", "round10")
    People.frame.Rows = {}
  end
  local f = People.frame
  local same = f:IsShown() and f.cell == cell
  f:Hide()
  if same then return end
  f.cell, f.paladin, f.class = cell, cell.row.name, cell.class
  if fillPeople() == 0 then return end
  f:ClearAllPoints()
  f:SetPoint("TOP", cell, "BOTTOM", 0, 2)
  f:SetFrameLevel(Window.frame:GetFrameLevel() + 30)
  f:Show()
end

-- The rows ----------------------------------------------------------------------

local function cellHelp(cell)
  local name, class = cell.row.name, cell.class
  local what, key, automatic = inCell(name, class)
  local title = class and WORDS.forClass:format(nameOf(what, key), className(class)) or nameOf(what, key)
  if not Blessings.MayChange(name) then return title, WORDS.notYours end
  local note = automatic and WORDS.automatic or not Blessings.Row(name).told and WORDS.nobodyHears or nil
  return title, note, Copy.leftClick:format(WORDS.change),
    class and Copy.rightClick:format(WORDS.one) or nil
end

local function newCell(row, i)
  local b = CreateFrame("Button", nil, row)
  b.row, b.class = row, CLASSES[i] -- the last one has no class: it is the aura
  b:SetSize(ICON + 6, ICON + 6)
  b:SetPoint("CENTER", row, "LEFT", b.class and NAME + (i - 0.5) * CELL or WIDTH - 2 * PAD - AURA / 2, 0)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  Style.Hover(b, "round10")
  b.Icon = Style.Icon(b, ICON)
  b.Icon:SetPoint("CENTER")
  b.None = Style.Text(b, 14, "muted")
  b.None:SetPoint("CENTER")
  b.None:SetText("-")
  b.More = Style.Text(b, 11, "white", true) -- how many single players get another one
  b.More:SetPoint("BOTTOMRIGHT", 2, 0)
  Widgets.Tooltip(b, function() return cellHelp(b) end)
  b:SetScript("OnClick", Combat.Guard(function(_, mouse)
    if not Blessings.MayChange(row.name) then return end
    if mouse ~= "RightButton" then Blessings.Step(row.name, b.class) elseif b.class then togglePeople(b) end
  end))
  return b
end

local function newRow(f, i)
  local row = CreateFrame("Frame", nil, f)
  row:SetSize(WIDTH - 2 * PAD, ROW)
  row:SetPoint("TOPLEFT", PAD, -TOP - (i - 1) * (ROW + 6))
  Style.Box(row, "round10", "tile")
  row.Name = Style.Text(row, 12)
  row.Name:SetPoint("TOPLEFT", 12, -9)
  row.Name:SetWidth(NAME - 14)
  row.Name:SetJustifyH("LEFT")
  row.Name:SetWordWrap(false)
  row.Note = Style.Text(row, 10, "muted")
  row.Note:SetPoint("BOTTOMLEFT", 12, 8)
  row.Cells = {}
  for c = 1, #CLASSES + 1 do row.Cells[c] = newCell(row, c) end
  return row
end

-- members: the class of everybody else in the group, by name.
local function paintCell(cell, name, members)
  local what, key, automatic = inCell(name, cell.class)
  local choice, more = key and Blessings.Choice(what, key), 0
  for player in pairs(cell.class and Blessings.Row(name).people or {}) do
    if members[player] == cell.class then more = more + 1 end
  end
  cell.Icon:SetShown(choice ~= nil)
  cell.None:SetShown(choice == nil)
  if choice then cell.Icon:Set(nil, choice.spells[1]) end
  cell.Icon:SetAlpha(automatic and 0.4 or 1)
  cell.More:SetText(more > 0 and "+" .. more or "")
end

local function paintRow(row, name, members)
  local me = name == Blessings.Me()
  row.name = name
  row.Name:SetText(me and Copy.you or name)
  Style.Paint(row.Name, me and "accent" or "text")
  row.Note:SetText(me and Copy.title or Blessings.Row(name).told and WORDS.told or WORDS.deaf)
  for _, cell in ipairs(row.Cells) do paintCell(cell, name, members) end
  row:Show()
end

-- The window ---------------------------------------------------------------------

local function headings(f)
  f.Heads = {}
  for i = 1, #CLASSES + 1 do
    local class = CLASSES[i]
    local x = PAD + (class and NAME + (i - 0.5) * CELL or WIDTH - 2 * PAD - AURA / 2)
    local words = Style.Text(f, 9, "muted")
    words:SetPoint("TOP", f, "TOPLEFT", x, -TOP + 18)
    words:SetWidth(CELL)
    words:SetWordWrap(false)
    words:SetText(class and className(class) or WORDS.aura)
    if class then
      local icon = Style.Icon(f, 24)
      icon:SetPoint("CENTER", f, "TOPLEFT", x, -TOP + 36)
      icon:Set(nil, nil, "ClassIcon_" .. class:sub(1, 1) .. class:sub(2):lower())
      f.Heads[class] = icon
    end
  end
end

local function button(f, make, word, help, x, act)
  local b = make(f, word)
  b.Label:ClearAllPoints()
  b.Label:SetPoint("CENTER")
  b:SetSize(BUTTON, 28)
  b:SetPoint("BOTTOMLEFT", x, PAD)
  b:SetScript("OnClick", Combat.Guard(act))
  Widgets.Tooltip(b, function() return word, help end)
  return b
end

local function build()
  local f = Widgets.Window("PressPlayBlessings", WORDS.title, WIDTH)
  f:SetPoint("CENTER", 0, 60)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f:SetScript("OnHide", function() if People.frame then People.frame:Hide() end end)
  headings(f)
  f.Rows = {}
  f.Share = button(f, Widgets.Tile, WORDS.share, WORDS.shareHelp, PAD, Blessings.Share)
  f.Share:SetOn(true)
  f.Clear = button(f, Widgets.Tile, WORDS.clear, WORDS.clearHelp, PAD + BUTTON + 8, Blessings.ClearAll)
  f.Say = button(f, Widgets.Tile, WORDS.say, WORDS.sayHelp, PAD + 2 * (BUTTON + 8), Blessings.Say)
  f.Help = Style.Text(f, 11, "muted")
  f.Help:SetPoint("BOTTOMLEFT", PAD, PAD + 28 + 12)
  return f
end

-- The classes in the group. The player is a paladin. The others are pale.
local function paintHeads(heads, members)
  local there = { PALADIN = true }
  for _, class in pairs(members) do there[class] = true end
  for class, icon in pairs(heads) do
    icon:SetDesaturated(not there[class])
    icon:SetAlpha(there[class] and 1 or 0.35)
  end
end

-- How to use it, and what the player should know now.
local function help()
  local me = Blessings.Me()
  local second = not Blessings.IsSet(me) and WORDS.pale or Blessings.Leads(me) and WORDS.lead
  return WORDS.clicks .. (second and "  " .. second or "")
end

function Window.Refresh()
  local f = Window.frame
  if not f or not f:IsShown() then return end
  local members, all = {}, Blessings.Paladins()
  for _, one in ipairs(Blessings.Others()) do members[one.name] = one.class end
  paintHeads(f.Heads, members)
  for i, name in ipairs(all) do
    f.Rows[i] = f.Rows[i] or newRow(f, i)
    paintRow(f.Rows[i], name, members)
  end
  for i = #all + 1, #f.Rows do f.Rows[i]:Hide() end
  f.Help:SetText(help())
  Widgets.Allow(f.Say, next(members) ~= nil)
  f:SetHeight(TOP + #all * (ROW + 6) + 28 + 26 + 2 * PAD)
  if People.frame and People.frame:IsShown() and fillPeople() == 0 then People.frame:Hide() end
end

function Window.Hide()
  if Window.frame then Window.frame:Hide() end
end

Window.Toggle = Combat.Guard(function()
  Window.frame = Window.frame or build()
  Window.frame:SetShown(not Window.frame:IsShown())
  Window.Refresh()
end, true)

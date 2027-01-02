local _, ns = ...

-- The settings, page "Ready": a card for each need. What belongs to it, such as how much water to carry, is on
-- its card, so the page follows from the class.
local Style, Widgets, Copy, DB, Combat = ns.Style, ns.Widgets, ns.Copy, ns.DB, ns.Combat
local Page = ns.Settings.Page
local changed, onUpdate, newCard, named = Page.Changed, Page.OnUpdate, Page.Card, Page.Named
local GAP, INNER, EDGE, CHIP = Widgets.GAP, Page.INNER, Page.EDGE, Page.CHIP
local LINE = 44 -- the first line of a card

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
    local usable = part.learned() and not DB.IsOff(need)
    chip:SetOn(part.on())
    Widgets.Allow(chip, usable)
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

-- One for each kind of a buff, such as the armors. The one that is cast is on: the one picked, or else the first
-- one learned.
local function choiceChips(f, need)
  local chips = {}
  for i, choice in ipairs(need.choices) do
    chips[i] = pickChip(f, need, { name = choice.name, help = ns.Choices.Follow(need) and Copy.lastHelp or Copy.choiceHelp,
      learned = function() return ns.Needs.Best(choice.spells) ~= nil end,
      on = function() return ns.Choices.Now(need) == choice end,
      press = function() DB.char.choice[need.key] = choice.key end })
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

-- Two numbers to type, as a line to read: "Tell me when [5] are left", and "Make up to [20]" at the other end.
local function amountLine(card, need, y)
  local function word(text)
    local fs = Style.Text(card, 12, "muted")
    fs:SetText(text)
    return fs
  end
  local function field(text, help, saved, get)
    local e = named(card, Widgets.Number(card, DB.MOST, function() return get(need.key) end, function(n)
      DB.class[saved][need.key] = n
      changed()
    end), need.name .. ": " .. text)
    Widgets.Tooltip(e, function() return text, help end)
    return e
  end
  local when, low = word(Copy.lowWhen), field(Copy.lowWhen, Copy.lowHelp, "low", DB.Low)
  when:SetPoint("LEFT", card, "TOPLEFT", EDGE, -(y + 12))
  low:SetPoint("LEFT", when, "RIGHT", 7, 0)
  word(Copy.lowLeft):SetPoint("LEFT", low, "RIGHT", 7, 0)
  local full = field(Copy.fillTo, Copy.fillHelp, "amounts", DB.Amount)
  full:SetPoint("TOPRIGHT", -EDGE, -y)
  word(Copy.fillTo):SetPoint("RIGHT", full, "LEFT", -7, 0)
  return y + 24 + 10
end

local function orderSwitch(f, key)
  return named(f, Widgets.Switch(f, 1, { { Copy.strongest, false }, { Copy.weakest, true } },
    function() return DB.class.weakest[key] == true end, function(on)
      DB.class.weakest[key] = on or nil
      changed()
    end), Copy.useFirst)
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
    DB.Turn(need)
    changed()
  end))

  toggle:SetHitRectInsets(-(INNER - 60), -EDGE, -12, -8) -- the whole line can be clicked

  local height = LINE
  if need.want == "amount" then height = amountLine(card, need, height) end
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
    local on = not DB.IsOff(need)
    toggle:SetOn(on)
    icon:SetDesaturated(not on)
    icon:SetAlpha(on and 1 or 0.5)
    Style.Paint(name, on and "text" or "muted")
  end)
  return y + height + GAP
end

-- A small button with two spells: a list for each click.
local function pairCard(f, y, extra)
  local rows = {}
  for i, word in ipairs({ Copy.leftWord, Copy.rightWord }) do
    rows[i] = { text = word, control = function(card)
      local picker = Widgets.Picker(card, 200, function() return ns.Choices.Learned(extra) end, function()
        local choice = select(i, ns.Choices.Pair(extra))
        return choice and choice.key
      end, function(key)
        ns.Choices.SetPair(extra, i == 2, key)
        changed()
      end)
      picker:SetHeight(CHIP)
      return named(card, picker, extra.name .. ": " .. word)
    end }
  end
  return (Page.Rows(f, y, extra.name, rows))
end

local function readyPage(f)
  local y = 0
  for _, need in ipairs(ns.Class.needs) do y = needCard(f, y, need) end
  for _, extra in ipairs(ns.Class.extras or {}) do
    if extra.choices then y = pairCard(f, y, extra) end
  end
  return y
end

ns.Settings.AddPage(Copy.tabReady, readyPage)

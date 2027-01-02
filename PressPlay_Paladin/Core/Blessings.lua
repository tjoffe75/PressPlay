local ns = PressPlay

-- Who of the paladins in the group gives which blessing to which class, and which aura each has on. The player's own part is
-- what the big button gives. With nothing agreed it picks by itself, after suits in Paladin.lua.
--   rows[name] = { classes = { WARRIOR = "might", .. }, people = { [name] = "kings", .. }, aura, knows, auras, told, free }
--     people   single players who get another one than their class
--     knows, auras   the keys of what this paladin has learned. Nil when it is not known
--     told     this paladin has PallyPower or PressPlay, and so hears what is agreed
--     free     anybody may change what this paladin gives
-- The leader and the assistants decide for all, everybody else only for itself. PallyPower.lua tells the others, and
-- UI/BlessingsWindow.lua shows it. changed() is called after every change.
local Blessings = { rows = {}, changed = function() end }
ns.Blessings = Blessings
local Game, Best = ns.Game, ns.Needs.Best
local LETTERS = 255 -- the longest the game sends

-- In the order PallyPower numbers them.
Blessings.CLASSES = { "WARRIOR", "ROGUE", "PRIEST", "DRUID", "PALADIN", "HUNTER", "MAGE", "WARLOCK", "SHAMAN" }
Blessings.KEYS = { "wisdom", "might", "kings" }
Blessings.AURAS = { "devotion", "retribution", "concentration", "shadow", "frost", "fire", "sanctity" }

local function need(key)
  for _, one in ipairs(ns.Class.needs) do
    if one.key == key then return one end
  end
end

-- The blessing or the aura with this key. what: "blessing" or "aura".
function Blessings.Choice(what, key)
  for _, choice in ipairs(need(what).choices) do
    if choice.key == key then return choice end
  end
end

function Blessings.Me() return Game.FullName("player") end

-- What is saved of the player's own. The file can be edited by hand.
local function saved()
  local all = ns.DB.char
  local s = type(all.blessings) == "table" and all.blessings or {}
  all.blessings = s
  for _, part in ipairs({ "classes", "people" }) do
    s[part] = type(s[part]) == "table" and s[part] or {}
    for who, key in pairs(s[part]) do
      if not tContains(Blessings.KEYS, key) then s[part][who] = nil end
    end
  end
  return s
end

-- The player's own is the saved one, also after Reset all, and when the game tells the surname only some time after the start.
local function ownRow(me)
  local row = Blessings.rows[me]
  if row and row.saved and row.saved == ns.DB.char.blessings then return row end
  local mine = saved()
  row = { saved = mine, classes = mine.classes, people = mine.people, told = true }
  Blessings.rows[me] = row
  return row
end

function Blessings.Row(name)
  if name == Blessings.Me() then return ownRow(name) end
  local row = Blessings.rows[name] or { classes = {}, people = {} }
  Blessings.rows[name] = row
  return row
end

-- The player's own aura is the one picked in the settings, so that there is only one place for it.
function Blessings.Aura(name)
  if name == Blessings.Me() then return ns.DB.char.choice.aura end
  return Blessings.Row(name).aura
end

-- Has this paladin learned it? When nobody has told, the answer is yes.
function Blessings.Knows(name, what, key)
  if name == Blessings.Me() then return Best(Blessings.Choice(what, key).spells) ~= nil end
  local row = Blessings.Row(name)
  local known = what == "aura" and row.auras or what == "blessing" and row.knows
  return not known or known[key] == true
end

-- Everybody else in the group, as { name, class }.
function Blessings.Others()
  local list = {}
  for _, unit in ipairs(Game.Others()) do
    local name, _, class = Game.FullName(unit), Game.Who(unit)
    if name then list[#list + 1] = { name = name, class = class, unit = unit } end
  end
  return list
end

-- The names of the paladins, the player first.
function Blessings.Paladins()
  local list = { Blessings.Me() }
  for _, one in ipairs(Blessings.Others()) do
    if one.class == "PALADIN" then list[#list + 1] = one.name end
  end
  return list
end

-- May this one change what others give?
function Blessings.Leads(name)
  if name == Blessings.Me() then return UnitIsGroupLeader("player") or UnitIsGroupAssistant("player") end
  for _, one in ipairs(Blessings.Others()) do
    if one.name == name then return UnitIsGroupLeader(one.unit) or UnitIsGroupAssistant(one.unit) end
  end
  return false
end

-- May the player change what this paladin gives? The leader may do so also for one who has neither addon, and then says it
-- in the chat (see Blessings.Say).
function Blessings.MayChange(name)
  return name == Blessings.Me() or Blessings.Row(name).free == true or Blessings.Leads(Blessings.Me())
end

-- Is anything agreed for this paladin?
function Blessings.IsSet(name)
  local row = Blessings.Row(name)
  return next(row.classes) ~= nil or next(row.people) ~= nil
end

-- For the big button, see assigned in Core/OnePerGiver.lua. In a raid it is asked about everybody, so
-- it asks the game for little.
function Blessings.Agreed(unit, class)
  if not IsInGroup() then return nil end
  local row = ownRow(Blessings.Me())
  local single = next(row.people) ~= nil
  if not single and next(row.classes) == nil then return nil end
  local name = single and Game.FullName(unit)
  return name and row.people[name] or row.classes[class] or false
end

-- What the player gives a class when nothing is agreed.
function Blessings.Automatic(class)
  for _, key in ipairs(need("blessing").suits[class]) do
    if Blessings.Knows(Blessings.Me(), "blessing", key) then return key end
  end
end

-- From now on it is the player who decides, and it starts from what was given until now.
local function takeOver(name)
  local me = Blessings.Me()
  if name ~= me or Blessings.IsSet(me) then return end
  for _, class in ipairs(Blessings.CLASSES) do Blessings.Row(me).classes[class] = Blessings.Automatic(class) end
  ns.PallyPower.TellRow(me)
end

-- Takes away what is agreed for one.
function Blessings.Clear(name)
  local row = Blessings.Row(name)
  wipe(row.classes)
  wipe(row.people)
end

-- The next one that this paladin has learned. After the last one it is none.
local function after(name, what, now)
  local keys = what == "aura" and Blessings.AURAS or Blessings.KEYS
  for i = (now and tIndexOf(keys, now) or 0) + 1, #keys do
    if Blessings.Knows(name, what, keys[i]) then return keys[i] end
  end
end

function Blessings.SetAura(name, key)
  if name == Blessings.Me() then ns.DB.char.choice.aura = key else Blessings.Row(name).aura = key end
end

-- What the player does in the window ---------------------------------------------

-- Another blessing of this paladin for a class, or without a class another aura.
function Blessings.Step(name, class)
  if not Blessings.MayChange(name) then return end
  if class then
    takeOver(name)
    local classes = Blessings.Row(name).classes
    classes[class] = after(name, "blessing", classes[class])
    ns.PallyPower.TellClass(name, class)
  else
    Blessings.SetAura(name, after(name, "aura", Blessings.Aura(name)))
    ns.PallyPower.TellAura(name)
  end
  Blessings.changed()
end

-- Another one for a single player of this class. After the last it is the one of the class again.
function Blessings.StepPerson(name, class, player)
  if not Blessings.MayChange(name) then return end
  takeOver(name)
  local people = Blessings.Row(name).people
  people[player] = after(name, "blessing", people[player])
  ns.PallyPower.TellPerson(name, class, player, people[player])
  Blessings.changed()
end

-- The leader clears for all, anybody else only what is its own.
function Blessings.ClearAll()
  local me = Blessings.Me()
  if Blessings.Leads(me) then
    for _, name in ipairs(Blessings.Paladins()) do Blessings.Clear(name) end
    ns.PallyPower.TellClear()
  else
    for _, one in ipairs(Blessings.Others()) do
      if Blessings.Row(me).people[one.name] then ns.PallyPower.TellPerson(me, one.class, one.name, nil) end
    end
    Blessings.Clear(me)
    ns.PallyPower.TellRow(me)
  end
  Blessings.changed()
end

-- Of those who have nothing yet, the one who can give it and can do the least else.
local function giver(free, what, key)
  local found, fewest
  for name in pairs(free) do
    local n = 0
    for _, other in ipairs(what == "aura" and Blessings.AURAS or Blessings.KEYS) do
      if Blessings.Knows(name, what, other) then n = n + 1 end
    end
    if Blessings.Knows(name, what, key) and (not found or n < fewest or n == fewest and name < found) then
      found, fewest = name, n
    end
  end
  return found
end

-- Gives each of the free ones one of the keys, in order, but not one that is taken. Gives back key by name.
local function deal(free, what, keys, taken)
  local got = {}
  for _, key in ipairs(keys) do
    local name = not taken[key] and giver(free, what, key)
    if name then got[name], free[name] = key, nil end
  end
  return got
end

-- The blessings of one class. names: those who are to share, the others keep what they have.
local function shareClass(class, all, names)
  local free, taken = {}, {}
  for _, name in ipairs(all) do
    if names[name] then free[name] = true else taken[Blessings.Row(name).classes[class] or 0] = true end
  end
  local got = deal(free, "blessing", need("blessing").suits[class], taken)
  for name in pairs(names) do Blessings.Row(name).classes[class] = got[name] end
end

-- Only those with no aura, or with the same as somebody before them, get another one.
local function shareAuras(all, names)
  local free, taken = {}, {}
  for _, name in ipairs(all) do
    local aura = Blessings.Aura(name)
    if aura and not taken[aura] then taken[aura] = true elseif names[name] then free[name] = true end
  end
  for name, aura in pairs(deal(free, "aura", Blessings.AURAS, taken)) do Blessings.SetAura(name, aura) end
end

-- Shares out everything, so that nobody gets the same twice, among those the player may change.
function Blessings.Share()
  local all, list, names = Blessings.Paladins(), {}, {}
  for _, name in ipairs(all) do
    if Blessings.MayChange(name) then list[#list + 1], names[name] = name, true end
  end
  for _, class in ipairs(Blessings.CLASSES) do shareClass(class, all, names) end
  shareAuras(all, names)
  for _, name in ipairs(list) do
    ns.PallyPower.TellRow(name)
    ns.PallyPower.TellAura(name)
  end
  Blessings.changed()
end

-- No longer than the game sends, and without half a letter at the end: some letters are two or more signs.
local function cut(text)
  if #text <= LETTERS then return text end
  return (text:sub(1, LETTERS):gsub("[\192-\255][\128-\191]*$", ""))
end

-- What one paladin gives, in words: only for the classes that are there. Nil when it is nothing.
local function sentence(name, others, there)
  local row, parts = Blessings.Row(name), {}
  for _, key in ipairs(Blessings.KEYS) do
    local who = {}
    for _, class in ipairs(Blessings.CLASSES) do
      if there[class] and row.classes[class] == key then who[#who + 1] = LOCALIZED_CLASS_NAMES_MALE[class] end
    end
    for _, one in ipairs(others) do
      if row.people[one.name] == key then who[#who + 1] = one.name end
    end
    if #who > 0 then parts[#parts + 1] = Blessings.Choice("blessing", key).name .. ": " .. table.concat(who, ", ") end
  end
  local aura = Blessings.Aura(name)
  if aura then parts[#parts + 1] = "Aura: " .. Blessings.Choice("aura", aura).name end
  return #parts > 0 and cut(name .. " - " .. table.concat(parts, "; ")) or nil
end

-- Writes it all in the chat of the group, for those who have neither addon.
function Blessings.Say()
  if not IsInGroup() then return end
  local others, there = Blessings.Others(), { PALADIN = true }
  for _, one in ipairs(others) do
    if one.class then there[one.class] = true end
  end
  for _, name in ipairs(Blessings.Paladins()) do
    local text = sentence(name, others, there)
    if text then Game.TellGroup(text) end
  end
end

-- The group is gone, and what was agreed in it.
function Blessings.Forget()
  Blessings.Clear(Blessings.Me())
  for name in pairs(Blessings.rows) do
    if name ~= Blessings.Me() then Blessings.rows[name] = nil end
  end
end

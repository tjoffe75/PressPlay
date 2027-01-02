local _, ns = ...

-- The classes. Each one is an addon of its own beside this one, such as PressPlay_Mage, and the game does
-- not read any of it until Use asks for it. So a priest never loads anything for mages.
-- The class calls Register once; nothing else in the addon names a class.
--
--   token   the game's name for the class, such as "MAGE"
--   color   { r, g, b }, used for what is done
--   needs   what to keep ready, in order (see Core/Needs.lua)
--   small   optional: what the player calls the small buttons, such as "Food and gems"
--   combos  optional: things to use with one click, such as food and water (see Core/Combos.lua)
--   extras  optional: spells, forms or stances with a small button of their own (see UI/SmallButtons.lua)
--   holds   optional: spells that hold an enemy, such as Polymorph (see UI/Holds.lua)
--   dots    optional: spells that work on the enemy, or on the player, for a while (see UI/Dots.lua)
--   dotsName optional: what the player calls them, when they are not all on the target
--   procs   optional: what lights up for a while, such as a free spell (see UI/Procs.lua)
--   reminders optional: shields to keep up (see UI/Reminders.lua)
--   warnings optional: what should not be on, such as what a pet must not do in a group (see UI/Signals.lua)
--   openings optional: spells that can only be cast for a moment, such as after a dodge (see UI/Signals.lua)
--   counter optional: one thing whose number is always shown (see UI/Counter.lua)
--   totems  optional: the elements, each with its totems, for a row of their own (see Core/Totems.lua)
--   announce optional: a spell the group is told about (see Core/Announce.lua)
-- Anything else in the table is the class's own business.
local Classes = { list = {}, parts = {} }
ns.Classes = Classes

_G.PressPlay = ns -- how the part for a class reaches the shared code

Classes.MAX_NEEDS = 8 -- one picture for each number of parts in the ring

local function checkChoices(where, choices)
  for _, choice in ipairs(choices or {}) do
    assert(choice.key and choice.name and choice.spells, where .. "a choice needs key, name and spells")
  end
end

local function checkNeed(token, need, seen)
  local where = token .. "." .. tostring(need.key) .. ": "
  assert(need.key and need.name and need.short and need.icon, where .. "key, name, short or icon is missing")
  assert(not seen[need.key], where .. "this key is used twice")
  seen[need.key] = true
  local kind = assert(ns.Needs.kinds[need.kind], where .. "unknown kind")
  local problem = kind.Check and kind.Check(need)
  assert(not problem, where .. tostring(problem))
  checkChoices(where, need.choices)
  assert(not need.use or need.make and need.items and need.spells, where .. "use needs make, items and spells")
end

-- Each thing in the list must have all of these, and a key of its own.
local function checkList(token, list, fields, seen)
  for _, thing in ipairs(list or {}) do
    local key = tostring(thing.key)
    assert(not seen[key], token .. "." .. key .. ": this key is used twice")
    seen[key] = true
    for _, field in ipairs(fields) do
      assert(thing[field], token .. "." .. tostring(thing.key) .. ": " .. field .. " is missing")
    end
  end
end

local function checkTotems(token, totems, seen)
  if not totems then return end
  checkList(token, totems, { "key", "name", "slot", "choices" }, seen)
  for _, element in ipairs(totems) do checkChoices(token .. "." .. element.key .. ": ", element.choices) end
  checkList(token, { totems.call }, { "key", "name", "short", "does", "icon", "spells" }, seen)
end

function Classes.Register(class)
  assert(class.token and class.color and class.needs, "a class needs token, color and needs")
  assert(#class.needs <= Classes.MAX_NEEDS, class.token .. ": too many needs")
  local seen = {}
  for _, need in ipairs(class.needs) do checkNeed(class.token, need, seen) end
  for _, combo in ipairs(class.combos or {}) do
    local problem = ns.Combos.Check(combo, class.needs)
    assert(not problem, class.token .. "." .. tostring(combo.key) .. ": " .. tostring(problem))
  end
  checkList(class.token, class.extras, { "key", "name", "short", "icon" }, seen)
  for _, extra in ipairs(class.extras or {}) do
    assert(extra.spells or extra.choices, class.token .. "." .. extra.key .. ": spells or choices is missing")
  end
  checkTotems(class.token, class.totems, seen)
  checkList(class.token, class.holds, { "key", "name", "icon", "spells" }, {})
  checkList(class.token, class.dots, { "key", "name", "icon", "spells" }, {})
  local lights = {} -- the choices for both are saved together
  checkList(class.token, class.procs, { "key", "name", "icon", "talent" }, lights)
  checkList(class.token, class.reminders, { "key", "name", "icon", "spells" }, lights)
  checkList(class.token, class.warnings, { "key", "name", "icon", "spells" }, lights)
  for _, item in ipairs(class.warnings or {}) do
    assert(not item.worn or item.ends, class.token .. "." .. item.key .. ": ends is missing")
  end
  checkList(class.token, class.openings, { "key", "name", "icon", "press" }, lights)
  Classes.list[class.token] = class
end

-- For procs: what a spell with a long cooldown does for the player, while it does it. Its buff can have another number.
function Classes.Lasting(key, name, icon, spell, buff)
  return { key = key, name = name, icon = icon, group = 3, talent = { spell }, press = { spell }, auras = { buff or spell } }
end

-- A window or the like that only one class has, such as Travel. All of it is optional:
--   Refresh(), Hide(), CastStart(spell)  called when something has changed, before combat, at a cast
--   Keys(add)   calls add(id, name, read) for each key binding it has (see UI/Keys.lua)
--   button      { key, label, picture }: a button beside the big one, which calls Toggle().
--               key is also its word after /pp. One part can have it
--   Spells()    a list of spells that can be a row of buttons, in place of the button, in a look with room for it. What is in
--               the list is in UI/SpellRow.lua
function Classes.AddPart(part)
  Classes.parts[#Classes.parts + 1] = part
  if part.button then
    assert(not Classes.side, "only one part can have a button")
    Classes.side = part
  end
end

function Classes.Tell(what, ...)
  for _, part in ipairs(Classes.parts) do
    if part[what] then part[what](...) end
  end
end

local function folder(token) return "PressPlay_" .. token:sub(1, 1) .. token:sub(2):lower() end

-- The names of the classes that have a part, in the player's language.
function Classes.Ready()
  local names = {}
  for token, name in pairs(LOCALIZED_CLASS_NAMES_MALE) do
    if C_AddOns.DoesAddOnExist(folder(token)) then names[#names + 1] = name end
  end
  table.sort(names)
  return names
end

-- Loads the part for the player's class and makes it the one in use. False when there is none yet.
-- turnedOff is then the name of a part that exists, but is off in the AddOns list.
function Classes.Use(token)
  Classes.turnedOff = nil
  if not Classes.list[token] then
    local _, reason = C_AddOns.LoadAddOn(folder(token))
    if reason == "DISABLED" then Classes.turnedOff = folder(token) end
  end
  ns.Class = Classes.list[token]
  local c = RAID_CLASS_COLORS[token]
  Classes.token, Classes.color = token, ns.Class and ns.Class.color or c and { c.r, c.g, c.b } or { 1, 1, 1 }
  return ns.Class ~= nil
end

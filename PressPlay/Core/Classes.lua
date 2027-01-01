local _, ns = ...

-- The classes. Each one is an addon of its own beside this one, such as PressPlay_Mage, and the game does
-- not read any of it until Use asks for it. So a priest never loads anything for mages.
-- The class calls Register once; nothing else in the addon names a class.
--
--   token   the game's name for the class, such as "MAGE"
--   color   { r, g, b }, used for what is done
--   needs   what to keep ready, in order (see Core/Needs.lua)
--   holds   optional: spells that hold an enemy, such as Polymorph (see UI/Hold.lua)
-- Anything else in the table is the class's own business.
local Classes = { list = {}, parts = {} }
ns.Classes = Classes

_G.PressPlay = ns -- how the part for a class reaches the shared code

Classes.MAX_NEEDS = 8 -- one picture for each number of parts in the ring

local function checkNeed(token, need, seen)
  local where = token .. "." .. tostring(need.key) .. ": "
  assert(need.key and need.name and need.short and need.icon, where .. "key, name, short or icon is missing")
  assert(not seen[need.key], where .. "this key is used twice")
  seen[need.key] = true
  local kind = assert(ns.Needs.kinds[need.kind], where .. "unknown kind")
  local problem = kind.Check and kind.Check(need)
  assert(not problem, where .. tostring(problem))
  for _, choice in ipairs(need.choices or {}) do
    assert(choice.key and choice.name and choice.spells, where .. "a choice needs key, name and spells")
  end
  assert(not need.use or need.make and need.items and need.spells, where .. "use needs make, items and spells")
end

function Classes.Register(class)
  assert(class.token and class.color and class.needs, "a class needs token, color and needs")
  assert(#class.needs <= Classes.MAX_NEEDS, class.token .. ": too many needs")
  local seen = {}
  for _, need in ipairs(class.needs) do checkNeed(class.token, need, seen) end
  for _, hold in ipairs(class.holds or {}) do
    assert(hold.key and hold.name and hold.icon and hold.spells, class.token .. ": a hold needs key, name, icon and spells")
  end
  Classes.list[class.token] = class
end

-- A window or the like that only one class has, such as Travel. All of it is optional:
--   Refresh(), Hide(), CastStart(spell)  called when something has changed, before combat, at a cast
--   Keys(add)   calls add(id, name, read) for each key binding it has (see UI/Keys.lua)
--   right       { key, text }: a right-click of its own that can be turned off in the settings
--   button      { key, label, picture, show }: a button beside the big one, which calls Toggle().
--               key is also its word after /pp, and show its name in the settings. One part can have it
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

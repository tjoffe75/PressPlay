local _, ns = ...

-- Buffs of which each giver can have only one on each player, such as a paladin's blessings. So what somebody else gave does
-- not count as the player's own, but nobody needs the same one twice. A need has own = true and choices, and for others:
--   suits = { WARRIOR = { "might", "kings" }, .. }   what each class has use for, the best first. Of these the first one that
--     is learned and that nobody gave is given. A class that is not there, or not known, can have any
--   many, in a choice   { spells, items }: every rank of a spell that gives it to one class in the group, and what each uses up
--   assigned(unit, class)   optional: the key of what the player has agreed to give this one. It goes before suits, and takes
--     the place of another one from the player. False when it is nothing, nil when nothing is agreed
local OnePerGiver = {}
ns.OnePerGiver = OnePerGiver
local Needs, Choices = ns.Needs, ns.Choices
local Game = ns.Game

-- The names it can have: all ranks have the same, and the one for many has its own. In a raid they are asked for often.
local names = {}
local function namesOf(choice)
  local list = names[choice]
  if list then return list end
  list = { (C_Spell.GetSpellName(choice.spells[1])) }
  if choice.many then list[#list + 1] = C_Spell.GetSpellName(choice.many.spells[1]) end
  names[choice] = #list > 0 and list or nil -- the game may not know them yet
  return list
end

local function look(ask, unit, choice)
  for _, name in ipairs(namesOf(choice)) do
    local there, later = ask(unit, name)
    if there then return true, later end
  end
  return false
end

-- Has this one it now, from anybody?
function OnePerGiver.Has(unit, choice) return (look(Game.UnitHas, unit, choice)) end

-- What to give this one, or nil when nothing is missing. Then the other values are what the player gave, and when it must be
-- given again. wanted: the choices, best first. only: no other of the player's own will do.
function OnePerGiver.Next(need, unit, wanted, only)
  for _, choice in ipairs(only and wanted or need.choices) do
    local mine, later = look(Game.Mine, unit, choice)
    if mine and later and later <= 0 then return choice, nil, later end
    if mine then return nil, choice, later end
  end
  for _, choice in ipairs(wanted) do
    if Needs.Best(choice.spells) and not look(Game.UnitHas, unit, choice) then return choice end
  end
end

-- The choices with these keys. The list is made once for each list of keys.
local picked = setmetatable({}, { __mode = "k" })
local function pick(need, keys)
  if picked[keys] then return picked[keys] end
  local list = {}
  picked[keys] = list
  for _, key in ipairs(keys) do
    for _, choice in ipairs(need.choices) do
      if choice.key == key then list[#list + 1] = choice end
    end
  end
  return list
end

-- What is agreed for this one, as a list with one or nothing in it. Nil when nothing is.
local NOTHING, alone = {}, {}
local function agreed(need, class, unit)
  local key
  if need.assigned then key = need.assigned(unit, class) end
  if key == nil then return end
  for _, choice in ipairs(need.choices) do
    if choice.key == key then
      alone[choice] = alone[choice] or { choice }
      return alone[choice]
    end
  end
  return NOTHING
end

-- What this one is to have: a list, the best first. The second value is true when nothing else of the player's will do.
function OnePerGiver.For(need, class, unit)
  local list = agreed(need, class, unit)
  if list then return list, true end
  local keys = need.suits and need.suits[class]
  return keys and pick(need, keys) or need.choices, false
end

-- The player's own. Without a pick it is the first one that nobody else gives.
function OnePerGiver.Read(need, state)
  local one = Choices.Picked(need)
  local only = agreed(need, ns.Classes.token, "player") or one and { one }
  local give, has, later = OnePerGiver.Next(need, "player", only or need.choices, only ~= nil)
  state.unit, state.met, state.later = "player", not give, not give and later or nil
  state.spell = Needs.Best((give or has or Choices.Now(need)).spells) or state.spell
  state.name = C_Spell.GetSpellName(state.spell) or state.name
  if give and later then Needs.EndsSoon(state) end
end

-- What is wrong with the data of a class, if anything.
function OnePerGiver.Check(need)
  if not need.choices then return "own needs choices" end
  for _, keys in pairs(need.suits or {}) do
    if #pick(need, keys) ~= #keys then return "suits has a key that is not a choice" end
  end
end

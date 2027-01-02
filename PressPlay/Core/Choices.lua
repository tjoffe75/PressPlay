local _, ns = ...

-- When there is more than one of a thing to choose from, such as armors, pets or stones for the weapon: which one it is now.
-- A class lists them in choices (see Core/Needs.lua). What the player picks is saved for the character.
local Choices = {}
ns.Choices = Choices
local Needs = ns.Needs

-- The one the player has picked. Nil without a pick, and when it is not learned.
function Choices.Picked(need)
  local key = ns.DB.char.choice[need.key]
  for _, choice in ipairs(key and need.choices or {}) do
    if choice.key == key and Needs.Best(choice.spells) then return choice end
  end
end

-- The one picked, or else the one on the weapon, or else the first one learned.
function Choices.Now(need)
  local now = Choices.Picked(need) or need.swap and ns.Weapon.On(need)
  if now then return now end
  for _, choice in ipairs(need.choices) do
    if Needs.Best(choice.spells) then return choice end
  end
  return need.choices[1]
end

-- The next one the player has learned. Nil when there is no other.
function Choices.Next(need)
  local now, first, passed = Choices.Now(need), nil, false
  for _, choice in ipairs(need.choices) do
    if choice == now then
      passed = true
    elseif Needs.Best(choice.spells) then
      if passed then return choice end
      first = first or choice
    end
  end
  return first
end

-- For a small button with two of them: the one for a left-click, and the one for a right-click. The second is nil when only
-- one is learned. What the player picks for the second is saved under a key of its own.
local function secondKey(need) return need.key .. "_second" end
function Choices.Pair(need)
  local first, picked, other = Choices.Now(need), ns.DB.char.choice[secondKey(need)], nil
  for _, choice in ipairs(need.choices) do
    if choice ~= first and Needs.Best(choice.spells) then
      if choice.key == picked then return first, choice end
      other = other or choice
    end
  end
  return first, other
end

-- Picks one of the two. When it was the other one, they change places.
function Choices.SetPair(need, isSecond, key)
  local first, second = Choices.Pair(need)
  local a, b = first.key, second and second.key
  if isSecond then
    if key == a then a = b end
    b = key
  else
    if key == b then b = a end
    a = key
  end
  ns.DB.char.choice[need.key], ns.DB.char.choice[secondKey(need)] = a, b
end

-- Those the player has learned, as { name, key } for a list.
function Choices.Learned(need)
  local list = {}
  for _, choice in ipairs(need.choices) do
    if Needs.Best(choice.spells) then list[#list + 1] = { choice.name, choice.key } end
  end
  return list
end

-- Is it the last one the player used, and not only the one picked in the settings?
function Choices.Follow(need) return need.swap ~= nil or need.kind == "pet" end

-- The player has cast something. Was it a pet, or something for the weapon? Then that is the one to keep from now on.
function Choices.Cast(spell)
  if Needs.IsSecret(spell) then return end
  for _, need in ipairs(ns.Class.needs) do
    for _, choice in ipairs(Choices.Follow(need) and need.choices or {}) do
      if tContains(choice.spells, spell) or tContains(choice.applies or choice.spells, spell) then
        ns.DB.char.choice[need.key], ns.DB.char.called[need.key] = choice.key, choice.key
      end
    end
  end
end

-- Is the pet that is out the one it is now?
function Choices.IsOut(need) return Needs.api.HasPet() and ns.DB.char.called[need.key] == Choices.Now(need).key end

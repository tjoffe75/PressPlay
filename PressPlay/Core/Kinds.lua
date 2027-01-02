local _, ns = ...

-- The kinds of needs, all but "weapon", which is in Core/Weapon.lua. To add one, here or in the part for a class:
-- Needs.kinds.name = { Read, .. }.
--   Read(need, state, rank)  fills in state.met. It may also set:
--     kind, id, unit  what a click does, for Secure.Set. Without them it casts state.spell
--     item            its icon is shown in place of the spell's
--     have, want, name
--     later           in how many seconds it must be looked at again
--     wait            how well it can wait for other needs: 0 or nil not at all, 1 a little, 2 well
--     It gives back false when the player has no use for this now.
--   Check(need)  optional: gives back what is wrong with the data of a class, if anything
--   events       optional: more of the game's events after which it is looked at again. What is in the
--                bags, the buffs and the spells are always followed
local Needs = ns.Needs
local Game = ns.Game
local kinds = Needs.kinds

local function sameLength(a, b) return type(a) == "table" and type(b) == "table" and #a == #b end

local function anyAura(list)
  for _, id in ipairs(list or {}) do
    local has, later, uses = Game.HasAura(id)
    if has then return true, later, uses end
  end
  return false
end

-- It is there, but not for long: it is cast again, after all that is missing. text: why, when it is not the time.
function Needs.EndsSoon(state, text)
  text = text or ns.Copy.endsSoon
  state.met, state.wait, state.progress, state.brief = false, 0.25, text, text
end

local function needsSpells(need) return not (need.spells or need.choices) and "no spells" end

-- A buff on the player. Any rank counts, and so do those in auras. Of the choices only the one picked counts, so
-- that a new pick is cast at once; without a pick any of them will do. One that ends soon is cast again, after all
-- that is missing.
local function readBuff(need, state)
  state.unit = "player"
  local later, uses
  local function look(list)
    if not state.met then state.met, later, uses = anyAura(list) end
  end
  look(need.spells)
  look(need.auras)
  local picked = ns.Choices.Picked(need)
  for _, choice in ipairs(need.choices or {}) do
    if not picked or choice == picked then look(choice.spells) end
  end
  if later and later <= 0 then
    Needs.EndsSoon(state)
  elseif need.few and uses and uses <= need.few then
    Needs.EndsSoon(state, ns.Copy.allLeft:format(uses))
  else
    state.later = later
  end
end

kinds.buff = {
  Check = function(need)
    for _, part in ipairs(need.choices or { need }) do
      if part.taught and not sameLength(part.taught, part.spells) then return "one level for each rank" end
      if part.many and not sameLength(part.many.spells, part.many.items) then return "one item for each spell in many" end
    end
    return needsSpells(need) or need.own and ns.OnePerGiver.Check(need)
      or need.together and not sameLength(need.together.spells, need.together.items) and "one item for each spell in together"
  end,
  Read = function(need, state)
    if need.withPet and not Game.HasPet() then return false end
    local read = need.own and ns.OnePerGiver.Read or readBuff
    read(need, state)
  end,
}

local function wrongLevels(need) return need.levels and not sameLength(need.levels, need.items) and "one level for each item" end

-- When there is little left it is time to make more, and then until there is as much as the player wants. So it does
-- not ask again after every drink.
local filling = {}
local function enough(key, have, want)
  if have >= want then filling[key] = nil elseif have <= ns.DB.Low(key) then filling[key] = true end
  return not filling[key]
end

-- A number of one thing in the bags. With none it comes in its turn, with some after all that is missing,
-- and with half of it last. So 19 of 20 food never stands in the way of a mana gem.
kinds.item = {
  Check = function(need)
    return not sameLength(need.items, need.spells) and "one item for each rank" or not need.want and "want is missing"
      or wrongLevels(need)
  end,
  Read = function(need, state, rank)
    state.want = need.want == "amount" and ns.DB.Amount(need.key) or need.want
    state.have = Game.Count(need.items[rank])
    state.met = enough(need.key, state.have, state.want)
    state.wait = state.have == 0 and 0 or state.have * 2 < state.want and 1 or 2
  end,
}

-- One of each rank the player has picked, such as mana gems.
kinds.set = {
  Check = function(need)
    return not (sameLength(need.items, need.spells) and sameLength(need.names, need.spells))
      and "one item and name for each rank" or not need.label and "label is missing" or wrongLevels(need)
  end,
  Read = function(need, state)
    local ranks = Needs.Picked(need)
    local missing, have = Needs.FirstMissing(need, ranks)
    local rank = missing or ranks[1]
    state.want, state.have = #ranks, have
    state.spell, state.met = need.spells[rank], missing == nil
    state.name = (need.full or "%s"):format(need.names[rank])
  end,
}

-- A pet at the player's side, or one of auras: an effect that a new pet would take away. Nobody has one while
-- riding or on a flight.
local died = false -- it may be gone from the game's view, and is still dead

-- Is the pet dead, as far as we know?
function Needs.PetDied()
  if Game.HasPet() then died = Game.PetDead() end
  return died
end

-- What calls it, or revives it when it is dead, for Secure.Set. It can die in a fight, when a button cannot be changed, so
-- then the game looks at the click.
function Needs.CallPet(need)
  local call, revive = Needs.Best(Needs.Spells(need)), Needs.Best(need.revive)
  if not revive or not call then return "spell", call end
  if Needs.PetDied() then return "spell", revive end
  return "macro", ("/cast [@pet,dead] %s; %s"):format(C_Spell.GetSpellName(revive), C_Spell.GetSpellName(call))
end

kinds.pet = {
  Check = needsSpells,
  events = { "UNIT_PET", "PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED" },
  Read = function(need, state)
    if Game.Mounted() or Needs.Best(need.unless) then return false end
    local revive = Needs.PetDied() and Needs.Best(need.revive)
    state.met = not revive and (Game.HasPet() or anyAura(need.auras))
    if revive then state.spell, state.name = revive, C_Spell.GetSpellName(revive) end
  end,
}

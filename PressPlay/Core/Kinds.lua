local _, ns = ...

-- The kinds of needs. To add one, here or in the part for a class: Needs.kinds.name = { Read, .. }.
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
local api = Needs.api
local kinds = Needs.kinds

local function sameLength(a, b) return type(a) == "table" and type(b) == "table" and #a == #b end

local function anyAura(list)
  for _, id in ipairs(list or {}) do
    local has, later = api.HasAura(id)
    if has then return true, later end
  end
  return false
end

local function needsSpells(need) return not (need.spells or need.choices) and "no spells" end

-- A buff on the player. Any rank counts, and so do those in auras. Of the choices only the one picked counts, so
-- that a new pick is cast at once; without a pick any of them will do. One that ends soon is cast again, after all
-- that is missing.
kinds.buff = {
  Check = function(need)
    return needsSpells(need) or need.taught and not sameLength(need.taught, need.spells) and "one level for each rank"
      or need.together and not sameLength(need.together.spells, need.together.items) and "one item for each spell in together"
  end,
  Read = function(need, state)
    state.unit = "player"
    local later
    local function look(list)
      if not state.met then state.met, later = anyAura(list) end
    end
    look(need.spells)
    look(need.auras)
    local picked = Needs.PickedKind(need)
    for _, choice in ipairs(need.choices or {}) do
      if not picked or choice.spells == picked then look(choice.spells) end
    end
    if later and later <= 0 then
      state.met, state.wait, state.progress, state.brief = false, 0.25, ns.Copy.endsSoon, ns.Copy.endsSoon
    else
      state.later = later
    end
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
    state.have = api.Count(need.items[rank])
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
    state.spell, state.name, state.met = need.spells[rank], need.names[rank], missing == nil
  end,
}

-- A pet at the player's side. Nobody has one while riding.
kinds.pet = {
  Check = needsSpells,
  events = { "UNIT_PET", "PLAYER_MOUNT_DISPLAY_CHANGED" },
  Read = function(_, state)
    if api.Mounted() then return false end
    state.met = api.HasPet()
  end,
}

-- Something on a weapon: a spell, or with items in place of spells a thing from the bags, such as poison.
kinds.weapon = {
  Check = function(need)
    return need.hand ~= 16 and need.hand ~= 17 and "hand is 16 or 17" or not need.items and needsSpells(need)
  end,
  events = { "UNIT_INVENTORY_CHANGED" },
  Read = function(need, state)
    local weapon, treated = api.Weapon(need.hand)
    if not weapon then return false end
    state.met = treated
    if not need.items then return end
    state.item = Needs.Carried(need)
    if not state.item then return treated end -- none left: nothing to remind the player of
    state.kind, state.id = "macro", ("/use item:%d\n/use %d"):format(state.item, need.hand)
  end,
}

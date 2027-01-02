local _, ns = ...

-- Something on a weapon: a spell, a thing from the bags such as poison, or, with swap, something that is made first
-- and then put on. Of those there may be several choices. Each of them has, for each rank:
--   spells   make it
--   items    what they make
--   applies  the spells of those items, to see which one the player puts on
--   marks    the numbers the game has for it once it is on the weapon
-- The weapon itself is looked at, and no clock. So it is right for another weapon and after a new login too.
local Weapon = {}
ns.Weapon = Weapon
local Needs = ns.Needs
local Game = ns.Game

local function putOn(item, hand) return ("/use item:%d\n/use %d"):format(item, hand) end

-- What to do to have the best of this choice on the weapon: a kind and an id for Secure.Set, and the item when it is
-- made already. Nothing when it is there, when none of it is learned, and without a weapon.
function Weapon.Step(need, choice)
  local _, best = Needs.Best(choice.spells)
  local weapon, treated, mark = Game.Weapon(need.hand)
  if not weapon or not best then return end
  local on = treated and tIndexOf(choice.marks, mark) or 0
  if on >= best then return end
  for rank = #choice.items, on + 1, -1 do
    local item = choice.items[rank]
    if Game.Count(item) > 0 then return "macro", putOn(item, need.hand), item end
  end
  return "spell", choice.spells[best]
end

-- The choice that is on the weapon now, or nil.
function Weapon.On(need)
  local _, treated, mark = Game.Weapon(need.hand)
  for _, choice in ipairs(treated and need.choices or {}) do
    if tContains(choice.marks, mark) then return choice end
  end
end

local function readSwap(need, state, treated)
  local choice = ns.Choices.Now(need)
  state.name, state.met = choice.name, true
  if treated and not Weapon.On(need) then return end -- the player has put on something else
  local kind, id, item = Weapon.Step(need, choice)
  state.met = kind == nil
  if item then state.kind, state.id, state.item, state.progress = kind, id, item, ns.Copy.putOn end
end

local function wrong(need)
  if need.hand ~= 16 and need.hand ~= 17 then return "hand is 16 or 17" end
  if not (need.items or need.spells or need.choices) then return "no spells" end
  for _, choice in ipairs(need.swap and need.choices or {}) do
    for _, list in ipairs({ "items", "applies", "marks" }) do
      if not choice[list] or #choice[list] ~= #choice.spells then return "one of " .. list .. " for each rank" end
    end
  end
end

Needs.kinds.weapon = {
  Check = wrong,
  events = { "UNIT_INVENTORY_CHANGED" },
  Read = function(need, state)
    local weapon, treated = Game.Weapon(need.hand)
    if not weapon then return false end
    if need.swap then return readSwap(need, state, treated) end
    state.met = treated
    if not need.items then return end
    state.item = Needs.Carried(need)
    if not state.item then return treated end -- none left: nothing to remind the player of
    state.kind, state.id = "macro", putOn(state.item, need.hand)
  end,
}

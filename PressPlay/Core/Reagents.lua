local _, ns = ...

-- What a spell uses up, such as a rune for a portal.
local Reagents = {}
ns.Reagents = Reagents
local Game = ns.Game

-- The Legacy perk Reagent Economy. Every class can have it: no spell needs anything a vendor sells.
local PERK = 1225503

-- How many the player has left, or nil when the spell needs none. Only for what vendors sell.
-- A spell that can be cast with an empty bag is free as well, whatever the reason.
function Reagents.Left(item, spell)
  if Game.Known(PERK) then return end
  local n, hidden = Game.Count(item)
  if hidden or n == 0 and Game.Usable(spell) == true then return end
  return n
end

-- Has the player none of what this need costs? For what no vendor sells, so the perk does not help.
function Reagents.Lacks(need, spell)
  if need.free and need.free[spell] then return false end
  local n, hidden = Game.Count(need.costs.item)
  return not hidden and n == 0 and Game.Usable(spell) ~= true
end

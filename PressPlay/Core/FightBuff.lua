local _, ns = ...

-- A buff that is cast in a fight too, such as one that costs what only a fight gives. A need says so with lasts, in seconds.
-- The big button then stays with it in a fight, where the others wait. The game hides there what the player has on, so we
-- count from what was there when the fight began, and from the player's own casts.
local FightBuff = {}
ns.FightBuff = FightBuff
local Needs, Game, Copy = ns.Needs, ns.Game, ns.Copy

local SOON = 10 -- with fewer seconds left it is time to cast it again
local ends = 0

local function theNeed()
  for _, need in ipairs(ns.Class.needs) do
    if need.lasts and not ns.DB.IsOff(need) and Needs.Best(need.spells) then return need end
  end
end

-- How it is now, like a state from Needs.One. Nil for a player without such a buff.
function FightBuff.State()
  local need = theNeed()
  if not need then return end
  local left = ends - GetTime() - SOON
  local met = left > 0
  return { key = need.key, name = need.name, short = need.short, icon = need.icon, spell = Needs.Best(need.spells),
    met = met, later = met and left or nil, progress = met and Copy.isOn or nil }
end

-- When a fight begins.
function FightBuff.Enter()
  local need = theNeed()
  if not need or Game.AurasHidden() then return end
  ends = 0
  for _, id in ipairs(need.spells) do
    if Game.HasAura(id) then ends = Game.AuraEnds(id) or GetTime() + need.lasts end
  end
end

-- After a cast of the player.
function FightBuff.Cast(spell)
  local need = not Game.IsSecret(spell) and theNeed()
  if not need or not tContains(need.spells, spell) then return end
  ends = GetTime() + need.lasts
  if ns.BigButton.fighting then ns.BigButton.Refresh() end
end

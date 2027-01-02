local _, ns = ...

-- The game forbids most changes to casting buttons in combat. This is the only file that asks.
-- fighting: a fight goes on. It is true a moment before the game locks the buttons, so that they can still be made harmless,
-- and until they are free and look as they should again (see BigButton.EnterCombat and LeaveCombat).
local Combat = { fighting = false }
ns.Combat = Combat

function Combat.Locked() return InCombatLockdown() end

-- Gives back fn so that it does nothing in combat. With loud, the player is told why.
function Combat.Guard(fn, loud)
  return function(...)
    if Combat.Locked() then
      if loud then ns.Print(ns.Copy.notInCombat) end
      return
    end
    return fn(...)
  end
end

local _, ns = ...

-- Tells the group when the player has cast a spell that others must help with. A class has at most one:
--   announce = { name, spells, text }   text: what is written, with %s for the one it is for
local Announce = {}
ns.Announce = Announce
local CastTarget, Game = ns.CastTarget, ns.Game

-- The words for it in the settings. Nil for a class without one.
function Announce.Title()
  return ns.Class.announce and ns.Copy.announce:format(ns.Class.announce.name)
end

-- After a cast of the player.
function Announce.Cast(spell)
  local own = ns.Class.announce
  if not own or ns.DB.ui.hide.announce or Game.IsSecret(spell) or not tContains(own.spells, spell) then return end
  local name = CastTarget.Name() or Game.Open((UnitName("target")))
  if name and IsInGroup() and not CastTarget.Same(name, (UnitName("player"))) then Game.TellGroup(own.text:format(name)) end
end

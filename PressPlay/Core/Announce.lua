local _, ns = ...

-- Tells the group when the player has cast a spell that others must help with. A class has at most one:
--   announce = { name, spells, text }   text: what is written, with %s for the one it is for
local Announce = {}
ns.Announce = Announce
local Needs, Aimed = ns.Needs, ns.Aimed
local api = Needs.api

-- Writes to the player's own group, in the chat that group has.
function api.TellGroup(text)
  local chat = IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY"
  C_ChatInfo.SendChatMessage(text, chat)
end

-- The words for it in the settings. Nil for a class without one.
function Announce.Title()
  return ns.Class.announce and ns.Copy.announce:format(ns.Class.announce.name)
end

-- After a cast of the player.
function Announce.Cast(spell)
  local own = ns.Class.announce
  if not own or ns.DB.ui.hide.announce or Needs.IsSecret(spell) or not tContains(own.spells, spell) then return end
  local name = Aimed.Name() or Needs.Open((UnitName("target")))
  if name and IsInGroup() and not Aimed.Same(name, (UnitName("player"))) then api.TellGroup(own.text:format(name)) end
end

local ns = PressPlay

-- Every blessing as a button of its own: what each click gives. How it looks and where it is, is in UI/SpellRow.lua.
local WORDS = { class = "give it to the whole class of your target, or to yours", symbols = "Symbols of Kings" }

function ns.BlessingsWindow.Spells()
  local list = { tiles = {}, window = true }
  for _, key in ipairs({ "might", "wisdom", "kings" }) do
    local choice = ns.Blessings.Choice("blessing", key)
    list.costs = list.costs or { [ns.Secure.RIGHT] = { item = choice.many.items[1], name = WORDS.symbols } }
    list.tiles[#list.tiles + 1] = {
      name = choice.name, icon = "Spell_Holy_FistOfJustice",
      spells = { choice.spells, choice.many.spells }, does = { ns.Copy.castTarget, WORDS.class },
      onTarget = true, inCombat = true,
      On = function() return ns.OnePerGiver.Has("player", choice) end,
    }
  end
  return list
end

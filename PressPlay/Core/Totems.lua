local _, ns = ...

-- Totems: of each element one can stand at a time. Which one the player has chosen of each, and what is learned. A class
-- lists the elements in totems, in the order of the row (UI/TotemRow.lua):
--   key, name  such as "air" and "Air"
--   slot       the game's number for the element
--   choices    { key, name, spells }: first the one to begin with. The ranks are in order, the lowest first
-- and in totems.call, optional, the spell that puts down several at once: { key, name, short, does, icon, spells }.
local Totems = {}
ns.Totems = Totems
local Needs, Choices = ns.Needs, ns.Choices

function Totems.Any() return ns.Class.totems ~= nil end
function Totems.Title() return Totems.Any() and ns.Copy.totems or nil end
function Totems.Shown() return not ns.DB.ui.hide.totems end

-- What to cast for the chosen one, in its highest rank. Nil when none of the element is learned.
function Totems.Spell(element)
  local choice = Choices.Now(element)
  return Needs.Best(choice.spells), choice
end

-- From now on this is the one.
function Totems.Pick(element, choice) ns.DB.char.choice[element.key] = choice.key end

function Totems.Call() return ns.Class.totems.call and Needs.Best(ns.Class.totems.call.spells) end

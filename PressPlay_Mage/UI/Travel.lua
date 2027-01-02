local ns = PressPlay

-- One button for each city the player has learned. Left-click teleports, right-click opens a portal. The buttons are made in
-- UI/SpellRow.lua: here is what is in them, and the window.
local Travel = {
  button = { key = "travel", label = "Travel", picture = "travel" },
  spells = {},
}
ns.Travel = Travel
ns.Classes.AddPart(Travel)

local WORDS = {
  me = "teleport", group = "portal for the group",
  runes = "runes",
  none = "You have not learned a teleport yet.",
  key = { me = "Teleport: %s", group = "Portal: %s" },
}
local Combat, SpellRow = ns.Combat, ns.SpellRow

-- The name of a key. how is "me" for a teleport or "group" for a portal.
local function keyId(city, how) return city.name:gsub("%s", "") .. "_" .. how end

function Travel.Keys(add)
  for _, how in ipairs({ "me", "group" }) do
    for _, city in ipairs(ns.Class.travel.cities) do
      local spell = city[how]
      if spell then
        add(keyId(city, how), WORDS.key[how]:format(city.name),
          function() return "spell", ns.Game.Known(spell) and spell or nil end)
      end
    end
  end
end

-- What is in the window, and in the row that is always there in a look with room for it.
function Travel.Spells()
  local travel, list = ns.Class.travel, { tiles = {}, none = WORDS.none }
  list.costs = { { item = travel.runes.me, name = WORDS.runes }, { item = travel.runes.group, name = WORDS.runes } }
  for i, city in ipairs(travel.cities) do
    list.tiles[i] = {
      name = city.name, icon = city.icon, spells = { { city.me }, { city.group } },
      does = { WORDS.me, WORDS.group }, keys = { keyId(city, "me"), keyId(city, "group") },
    }
    Travel.spells[city.me] = true
    if city.group then Travel.spells[city.group] = true end
  end
  return list
end

-- Opens beside the button, on the side with more room.
local function place()
  local f, h = Travel.frame, ns.BigButton.Beside()
  local x = h:GetCenter()
  f:ClearAllPoints()
  if x and x * h:GetEffectiveScale() / UIParent:GetEffectiveScale() < UIParent:GetWidth() / 2 - 1 then
    f:SetPoint("LEFT", h, "RIGHT", 10, 0)
  else
    f:SetPoint("RIGHT", h, "LEFT", -10, 0)
  end
end

Travel.Hide = Combat.Guard(function()
  if Travel.frame then Travel.frame:Hide() end
end)

Travel.Toggle = Combat.Guard(function()
  if not ns.BigButton.look then return end
  if not Travel.frame then
    Travel.frame = SpellRow.Build(ns.Widgets.Panel("PressPlayTravel", "round10"), SpellRow.WINDOW, Travel.Spells())
  end
  if Travel.frame:IsShown() then
    Travel.frame:Hide()
    return
  end
  SpellRow.Fill(Travel.frame)
  place()
  Travel.frame:Show()
end, true)

Travel.Refresh = Combat.Guard(function()
  if Travel.frame and Travel.frame:IsShown() then SpellRow.Fill(Travel.frame) end
end)

-- The window closes when the cast begins, not at the click: a click is both down and up.
function Travel.CastStart(spell)
  if Travel.spells[spell] then Travel.Hide() end
end

_G.PressPlay_ToggleTravel = Travel.Toggle -- for the key binding
_G.BINDING_NAME_PRESSPLAY_TRAVEL = "Open or close Travel"

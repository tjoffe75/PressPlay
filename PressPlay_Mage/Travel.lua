local ns = PressPlay

-- One tile for each city the player has learned. Left-click teleports, right-click opens a portal.
local Travel = {
  button = { key = "travel", label = "Travel", picture = "travel", show = "Travel button" },
  right = { key = "portal", text = "Open portals" },
}
ns.Travel = Travel
ns.Classes.AddPart(Travel)

local WORDS = {
  me = "teleport", group = "portal for the group",
  notLearned = "portal, not learned yet",
  runes = "%s (%d runes)",
  none = "You have not learned a teleport yet.",
  key = { me = "Teleport: %s", group = "Portal: %s" },
}
local Style, Widgets, Copy, Combat = ns.Style, ns.Widgets, ns.Copy, ns.Combat
local Secure = ns.Secure

-- The size of the buttons in the game's own action bars.
local ICON, GAP, PAD = 36, 4, 6

-- The name of a key. how is "me" for a teleport or "group" for a portal.
local function keyId(city, how) return city.name:gsub("%s", "") .. "_" .. how end

function Travel.Keys(add)
  for _, how in ipairs({ "me", "group" }) do
    for _, city in ipairs(ns.Class.travel.cities) do
      local spell = city[how]
      if spell then
        add(keyId(city, how), WORDS.key[how]:format(city.name),
          function() return "spell", ns.Needs.api.Known(spell) and spell or nil end)
      end
    end
  end
end

-- The words for one click: what it does, the runes left for it, and its key.
local function help(line, city, how)
  local runes = ns.Needs.api.Count(ns.Class.travel.runes[how])
  return ns.Keys.With(line:format(WORDS.runes:format(WORDS[how], runes)), keyId(city, how))
end

local function cityButton(parent, city)
  local b = Secure.Create(nil, parent)
  b:SetSize(ICON, ICON)
  b.city = city
  local icon = Style.Icon(b, ICON)
  icon:SetPoint("CENTER")
  icon:Set(nil, city.me, city.icon)
  Style.Hover(b, "round16")
  Widgets.Tooltip(b, function()
    local left = help(Copy.leftClick, city, "me")
    if ns.DB.class.noRight.portal then return city.name, left end
    if not b.portal then return city.name, left, Copy.rightClick:format(WORDS.notLearned) end
    return city.name, left, help(Copy.rightClick, city, "group")
  end)
  Travel.spells[city.me] = true
  if city.group then Travel.spells[city.group] = true end
  return b
end

local function build()
  local f = Widgets.Panel("PressPlayTravel", "round10")
  f.Tiles, Travel.spells = {}, {}
  for i, city in ipairs(ns.Class.travel.cities) do f.Tiles[i] = cityButton(f, city) end
  f.None = Style.Text(f, 11, "muted")
  f.None:SetPoint("CENTER")
  f.None:SetText(WORDS.none)
  Travel.frame = f
end

-- Gives both clicks their spell. False when the player can not reach the city at all.
local function arm(tile)
  local known, city = ns.Needs.api.Known, tile.city
  local teleport = known(city.me) and city.me or nil
  local wanted = not ns.DB.class.noRight.portal and city.group
  tile.portal = wanted and known(wanted) and wanted or nil
  Secure.Set(tile, Secure.LEFT, "spell", teleport)
  Secure.Set(tile, Secure.RIGHT, "spell", tile.portal)
  local shown = teleport ~= nil or tile.portal ~= nil
  tile:SetShown(shown)
  return shown
end

-- One row, as long as the number of cities.
local function fill()
  local f, n = Travel.frame, 0
  for _, b in ipairs(f.Tiles) do
    if arm(b) then
      b:ClearAllPoints()
      b:SetPoint("LEFT", PAD + n * (ICON + GAP), 0)
      n = n + 1
    end
  end
  f.None:SetShown(n == 0)
  local inside = n > 0 and n * (ICON + GAP) - GAP or f.None:GetStringWidth() + 12
  f:SetSize(inside + 2 * PAD, ICON + 2 * PAD)
end

-- Opens beside the button, on the side with more room.
local function place()
  local f, h = Travel.frame, ns.Button.holder
  local x = h:GetCenter()
  f:ClearAllPoints()
  if x and x * h:GetScale() < UIParent:GetWidth() / 2 - 1 then
    f:SetPoint("LEFT", h, "RIGHT", 10, 0)
  else
    f:SetPoint("RIGHT", h, "LEFT", -10, 0)
  end
end

Travel.Hide = Combat.Guard(function()
  if Travel.frame then Travel.frame:Hide() end
end)

Travel.Toggle = Combat.Guard(function()
  if not ns.Button.look then return end
  if not Travel.frame then build() end
  if Travel.frame:IsShown() then
    Travel.frame:Hide()
    return
  end
  fill()
  place()
  Travel.frame:Show()
end, true)

Travel.Refresh = Combat.Guard(function()
  if Travel.frame and Travel.frame:IsShown() then fill() end
end)

-- The window closes when the cast begins, not at the click: a click is both down and up.
function Travel.CastStart(spell)
  if Travel.spells and Travel.spells[spell] then Travel.Hide() end
end

_G.PressPlay_ToggleTravel = Travel.Toggle -- for the key binding
_G.BINDING_NAME_PRESSPLAY_TRAVEL = "Open or close Travel"

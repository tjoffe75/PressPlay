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
local RUNE, RUNES = 14, 18 -- the small icons of the runes, and the height of their line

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

local function runesLeft(city, how) return ns.Reagents.Left(ns.Class.travel.runes[how], city[how]) end

-- The words for one click: what it does, the runes left for it, and its key.
local function help(line, city, how)
  local runes = runesLeft(city, how)
  return ns.Keys.With(line:format(runes and WORDS.runes:format(WORDS[how], runes) or WORDS[how]), keyId(city, how))
end

local function cityButton(parent, city)
  local b = Secure.Create(nil, parent)
  b:SetSize(ICON, ICON)
  b.city = city
  local icon = Style.Icon(b, ICON)
  icon:SetPoint("CENTER")
  icon:Set(nil, city.me, city.icon)
  Widgets.Tooltip(b, function()
    local left = help(Copy.leftClick, city, "me")
    if ns.DB.class.noRight.portal then return city.name, left end
    if not b.portal then return city.name, left, Copy.rightClick:format(WORDS.notLearned) end
    return city.name, left, help(Copy.rightClick, city, "group")
  end)
  Widgets.Live(b)
  Widgets.Wear(b, "round", b, icon)
  Travel.spells[city.me] = true
  if city.group then Travel.spells[city.group] = true end
  return b
end

-- The icon of a rune and how many are left.
local function runeCount(f, how)
  local r = CreateFrame("Frame", nil, f)
  r:SetSize(RUNE + 24, RUNE)
  r.how = how
  local icon = Style.Icon(r, RUNE)
  icon:SetPoint("LEFT")
  icon:Set(ns.Class.travel.runes[how])
  r.Text = Style.Text(r, 11)
  r.Text:SetPoint("LEFT", icon, "RIGHT", 4, 0)
  return r
end

local function build()
  local f = Widgets.Panel("PressPlayTravel", "round10")
  f.Tiles, Travel.spells = {}, {}
  for i, city in ipairs(ns.Class.travel.cities) do f.Tiles[i] = cityButton(f, city) end
  f.Runes = { runeCount(f, "me"), runeCount(f, "group") }
  f.None = Style.Text(f, 11, "muted")
  f.None:SetPoint("CENTER")
  f.None:SetText(WORDS.none)
  Travel.frame = f
end

-- Gives both clicks their spell. False when the player can not reach the city at all.
local function arm(tile)
  local known, city = ns.Needs.api.Known, tile.city
  tile.teleport = known(city.me) and city.me or nil
  local wanted = not ns.DB.class.noRight.portal and city.group
  tile.portal = wanted and known(wanted) and wanted or nil
  Secure.Set(tile, Secure.LEFT, "spell", tile.teleport)
  Secure.Set(tile, Secure.RIGHT, "spell", tile.portal)
  local shown = tile.teleport ~= nil or tile.portal ~= nil
  tile:SetShown(shown)
  return shown
end

-- The line under the cities: the runes for teleports and for portals. Each is only there when the player
-- has learned such a spell and needs runes for it. Gives back how wide the line is, or 0 without one.
local function showRunes(f, cities)
  local x = 0
  for _, r in ipairs(f.Runes) do
    local left = cities[r.how] and runesLeft(cities[r.how], r.how)
    r:SetShown(left ~= nil)
    if left then
      r.Text:SetText(left)
      Style.Paint(r.Text, left > 0 and "text" or "next")
      r:SetPoint("BOTTOMLEFT", PAD + x, PAD)
      x = x + r:GetWidth() + GAP
    end
  end
  return math.max(0, x - GAP)
end

-- One row, as long as the number of cities.
local function fill()
  local f, n, cities = Travel.frame, 0, {}
  for _, b in ipairs(f.Tiles) do
    if arm(b) then
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", PAD + n * (ICON + GAP), -PAD)
      n = n + 1
      if b.teleport then cities.me = b.city end
      if b.portal then cities.group = b.city end
    end
  end
  f.None:SetShown(n == 0)
  local inside = n > 0 and n * (ICON + GAP) - GAP or f.None:GetStringWidth() + 12
  local runes = showRunes(f, cities)
  f:SetSize(math.max(inside, runes) + 2 * PAD, ICON + 2 * PAD + (runes > 0 and RUNES or 0))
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

local ns = PressPlay

-- One tile for each city the player has learned. Left-click teleports, right-click opens a portal.
local Travel = {
  button = { key = "travel", label = "Travel", picture = "travel" },
  spells = {},
  Row = {},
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

-- The cities are in a window, or in a row of round buttons that is always there. The window has the size of the
-- buttons in the game's own action bars.
local WINDOW = { size = 36, icon = 36, gap = 4, pad = 6 }
local ROW = { size = ns.Round.SMALL, icon = ns.Round.SMALL - 6, gap = 8, pad = 0, round = true }
local RUNE, RUNEGAP, RUNES = 14, 4, 18 -- the small icons of the runes, between them, and the height of their line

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

local function cityButton(parent, city, kind)
  local b = Secure.Create(nil, parent)
  b:SetSize(kind.size, kind.size)
  b.city = city
  if kind.round then ns.Round.Disc(b, kind.size) end
  local icon = Style.Icon(b, kind.icon)
  icon:SetPoint("CENTER")
  icon:Set(nil, city.me, city.icon)
  Widgets.Tooltip(b, function()
    local left = help(Copy.leftClick, city, "me")
    if not b.portal then return city.name, left, Copy.rightClick:format(WORDS.notLearned) end
    return city.name, left, help(Copy.rightClick, city, "group")
  end)
  ns.Feedback.Add(b, kind.round and ns.Button.Free or nil)
  ns.Feedback.Wear(b, "round", b, icon)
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
  r.Text = Style.Text(r, 11, "text", f.kind.round)
  r.Text:SetPoint("LEFT", icon, "RIGHT", 4, 0)
  return r
end

local function build(f, kind)
  f.kind, f.Tiles = kind, {}
  for i, city in ipairs(ns.Class.travel.cities) do f.Tiles[i] = cityButton(f, city, kind) end
  f.Runes = { runeCount(f, "me"), runeCount(f, "group") }
  f.None = Style.Text(f, 11, "muted")
  f.None:SetPoint("CENTER")
  f.None:SetText(WORDS.none)
  return f
end

-- Gives both clicks their spell. False when the player can not reach the city at all.
local function arm(tile)
  local known, city = ns.Needs.api.Known, tile.city
  tile.teleport = known(city.me) and city.me or nil
  tile.portal = city.group and known(city.group) and city.group or nil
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
      Style.Paint(r.Text, left > 0 and (f.kind.round and "white" or "text") or "next")
      r:SetPoint("BOTTOMLEFT", f.kind.pad + x, f.kind.pad)
      x = x + r:GetWidth() + RUNEGAP
    end
  end
  return math.max(0, x - RUNEGAP)
end

-- One row, as long as the number of cities. Gives back how many they are.
local function fill(f)
  local n, cities, pad, step = 0, {}, f.kind.pad, f.kind.size + f.kind.gap
  for _, b in ipairs(f.Tiles) do
    if arm(b) then
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", pad + n * step, -pad)
      n = n + 1
      if b.teleport then cities.me = b.city end
      if b.portal then cities.group = b.city end
    end
  end
  f.None:SetShown(n == 0)
  local inside = n > 0 and n * step - f.kind.gap or f.None:GetStringWidth() + 12
  local runes = showRunes(f, cities)
  f:SetSize(math.max(inside, runes) + 2 * pad, f.kind.size + 2 * pad + (runes > 0 and RUNES or 0))
  return n
end

-- Opens beside the button, on the side with more room.
local function place()
  local f, h = Travel.frame, ns.Button.Beside()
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
  if not ns.Button.look then return end
  if not Travel.frame then Travel.frame = build(Widgets.Panel("PressPlayTravel", "round10"), WINDOW) end
  if Travel.frame:IsShown() then
    Travel.frame:Hide()
    return
  end
  fill(Travel.frame)
  place()
  Travel.frame:Show()
end, true)

Travel.Refresh = Combat.Guard(function()
  if Travel.frame and Travel.frame:IsShown() then fill(Travel.frame) end
  if Travel.Row.on then Travel.Row.Show(true) end
end)

-- For a look with room for all of them at once. Nothing is there before the first teleport is learned.
function Travel.Row.Build(parent)
  Travel.Row.frame = build(CreateFrame("Frame", nil, parent), ROW)
  return Travel.Row.frame
end

function Travel.Row.Show(on)
  local f = Travel.Row.frame
  Travel.Row.on = on
  f:SetShown(on and fill(f) > 0)
end

-- The window closes when the cast begins, not at the click: a click is both down and up.
function Travel.CastStart(spell)
  if Travel.spells[spell] then Travel.Hide() end
end

_G.PressPlay_ToggleTravel = Travel.Toggle -- for the key binding
_G.BINDING_NAME_PRESSPLAY_TRAVEL = "Open or close Travel"

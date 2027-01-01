local _, ns = ...

-- How much is left of a shield: a ring round its icon, or two arcs round the character, that empty from the top, and
-- the number. The player picks which. In combat the game tells no addon how strong the shield is, but a gauge and a
-- text may be given the hidden number. The game counts all shields together.
local ShieldGauge = {}
ns.ShieldGauge = ShieldGauge
local Style, Needs, DB, Alerts = ns.Style, ns.Needs, ns.DB, ns.Alerts

local RING, WIDE, HIGH = 76, 300, 200 -- the ring, and the arcs
local ROOM = 420 -- more than the arcs in the largest size. What is outside it is cut off
local JUST = 0.3 -- this many seconds after a cast, the next hidden change is the new shield

local views, examples, place = {}, {}, nil -- the gauges of each item, those in the settings, and where the arcs are

-- "ring", "arcs" or "off".
function ShieldGauge.Choice(item) return DB.Proc(item.key).gauge or "ring" end

-- A frame that lets through what is in Inside only while there is a shield, or with whenNone only while there is none.
-- It is a gauge nobody can see, and Inside is clipped to the part of it that is full, or is not.
function ShieldGauge.Gate(parent, room, whenNone)
  local gate = CreateFrame("Frame", nil, parent)
  gate:SetSize(room, room)
  gate:SetPoint("CENTER")
  local gauge = CreateFrame("StatusBar", nil, gate)
  gauge:SetPoint("TOPRIGHT")
  gauge:SetPoint("BOTTOMRIGHT")
  gauge:SetWidth(whenNone and 2 * room or room)
  gauge:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  gauge:SetMinMaxValues(whenNone and -1 or 0, 1)
  gauge:SetValue(0)
  local full, inside = gauge:GetStatusBarTexture(), CreateFrame("Frame", nil, gate)
  full:SetAlpha(0)
  inside:SetPoint("TOPLEFT", full, whenNone and "TOPRIGHT" or "TOPLEFT")
  inside:SetPoint("BOTTOMRIGHT", whenNone and gauge or full)
  inside:SetClipsChildren(true)
  gate.Gauge, gate.Inside = gauge, inside
  return gate
end

-- Drawing --------------------------------------------------------------------------------

local function bar(f, file, width, height)
  local back = Style.Picture(f, width, file, "panel", "BORDER")
  back:SetHeight(height)
  back:SetPoint("CENTER")
  f.Bar = CreateFrame("StatusBar", nil, f)
  f.Bar:SetSize(width, height)
  f.Bar:SetPoint("CENTER")
  f.Bar:SetOrientation("VERTICAL")
  f.Bar:SetStatusBarTexture(Style.Media(file))
  Style.Paint(f.Bar:GetStatusBarTexture(), "accent")
end

local draw = {}

function draw.ring(parent, at, item, group)
  local f = Alerts.Dress(parent, at, item, group, "accent")
  f.Ring:Hide()
  f.Name:Hide()
  bar(f, "gauge", RING, RING)
  f.Amount = f.Time
  f.Amount:ClearAllPoints()
  f.Amount:SetPoint("TOP", f, "BOTTOM", 0, -9)
  return f
end

function draw.arcs(parent, at)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(WIDE, HIGH)
  f:SetPoint("CENTER", at)
  bar(f, "arcs", WIDE, HIGH)
  f.Amount = Style.Text(f, 16, "white", true)
  f.Amount:SetPoint("TOP", f, "BOTTOM", 0, 14)
  return f
end

local function set(f, amount, top)
  f.Bar:SetMinMaxValues(0, top)
  f.Bar:SetValue(amount)
  f.Amount:SetText(amount)
end

-- How strong it was from the start ---------------------------------------------------------

local top, known, fresh = 1, false, 0

-- A number the game hides can be kept and handed on, but not compared.
function ShieldGauge.Changed()
  local now = Needs.api.Shield()
  local plain, more = not Needs.IsSecret(now), GetTime() < fresh
  if plain and (now or 0) == 0 then
    known = false
    return
  end
  if plain and not Needs.IsSecret(top) then more = now > top end
  if more or not known then top, known, fresh = now, true, 0 end
end

-- While nothing is listened to, it may be another shield.
function ShieldGauge.Forget() known = false end

-- The game may tell of the new shield before the cast or after it, so it is read now and at the next change.
function ShieldGauge.Cast(item, spell)
  if Needs.IsSecret(spell) or not tContains(item.spells, spell) then return end
  known = false
  ShieldGauge.Changed()
  fresh = GetTime() + JUST
end

-- Showing it -----------------------------------------------------------------------------

-- There is a ring in each group the item is in, but only one pair of arcs.
local function nameOf(choice, group) return choice == "arcs" and choice or choice .. group end

local function view(item, choice, group)
  local mine, name = views[item.key] or {}, nameOf(choice, group)
  views[item.key] = mine
  if not mine[name] then
    local arcs = choice == "arcs"
    local at = arcs and place or Alerts.End(item, group)
    local gate = ShieldGauge.Gate(at, ROOM)
    gate.Look = draw[choice](gate.Inside, at, item, group)
    gate.choice, gate.group = choice, group
    mine[name] = gate
  end
  return mine[name]
end
function ShieldGauge.View(item, choice, group) return views[item.key] and views[item.key][nameOf(choice, group)] end

-- Also in combat: none of this is a button.
function ShieldGauge.Show(item, shown, amount)
  for _, gate in pairs(views[item.key] or {}) do
    gate:SetShown(shown and gate.choice == ShieldGauge.Choice(item) and Alerts.Active(item, gate.group))
    if gate:IsShown() then
      gate.Gauge:SetValue(amount)
      set(gate.Look, amount, top)
    end
  end
end

local function makeRings(item)
  for group = 1, DB.GROUPS do
    if Alerts.IsOn(item, group) then view(item, "ring", group).Look:SetScale(Alerts.Size(item, group)) end
  end
end

-- After a change of the talents or the settings. Outside combat only. What is not chosen is never made.
function ShieldGauge.Refresh(items)
  local arcs
  for _, item in ipairs(items) do
    local choice, size = ShieldGauge.Choice(item), Alerts.Size(item)
    if Alerts.IsOn(item) and choice ~= "off" then
      if choice == "arcs" then
        arcs = size
        if not place then
          place = CreateFrame("Frame", nil, UIParent)
          place:SetFrameStrata("MEDIUM")
          local cover = ns.Move.Add(place, ns.Copy.shield, "arcs").cover
          cover:SetFrameLevel(cover:GetFrameLevel() - 10) -- a group may stand inside the arcs, and must be reached
        end
      end
      if choice == "arcs" then view(item, choice).Look:SetScale(size) else makeRings(item) end
    end
  end
  if not place then return end
  place:SetShown(arcs ~= nil)
  place:SetScale(DB.ui.scale)
  place:SetSize(WIDE * (arcs or 1), HIGH * (arcs or 1))
end

local function example(item, choice, group, shown)
  local mine, name = examples[item.key] or {}, nameOf(choice, group)
  examples[item.key] = mine
  if shown and not mine[name] then
    local arcs = choice == "arcs"
    mine[name] = draw[choice](arcs and place or Alerts.root, arcs and place or Alerts.Spot(item, group), item, group)
    set(mine[name], 450, 700)
  end
  if mine[name] then
    mine[name]:SetShown(shown)
    mine[name]:SetScale(Alerts.Size(item, group))
  end
end
function ShieldGauge.Example(item, choice, group) return examples[item.key] and examples[item.key][nameOf(choice, group)] end

-- While the settings are open: the one that is chosen, more than half full. True when it is where the icon is.
function ShieldGauge.Preview(item, shown)
  local choice = ShieldGauge.Choice(item)
  example(item, "arcs", nil, shown and choice == "arcs" and Alerts.IsOn(item))
  for group = 1, DB.GROUPS do example(item, "ring", group, shown and choice == "ring" and Alerts.IsOn(item, group)) end
  return choice == "ring"
end

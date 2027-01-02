local _, ns = ...

-- A bar that counts down while the player holds an enemy, such as with Polymorph. A class names the spells:
--   holds = { { key, name, icon, spells = { every rank and form } }, .. }   one bar for each of them
-- The game shows it and takes it away (see UI/AuraWatch.lua).
local Holds = { slots = {} }
ns.Holds = Holds
local Style, Needs = ns.Style, ns.Needs

local WIDTH, HEIGHT, GAP, ABOVE, BELOW = 200, 38, 6, 16, 56
local FILTER = "HARMFUL|PLAYER" -- only what the player has cast
local LONGEST = 60 -- seconds, a little more than any spell of this sort holds
local PLATES = 40

local function holds() return ns.Class.holds or {} end

local function isLearned(hold) return Needs.Best(hold.spells) ~= nil end

local function wanted() return not ns.DB.ui.hide.hold end

-- The bar itself. All copies look the same and have nothing see-through, because an enemy can be both the
-- target and a nameplate, and then two of them lie on top of each other.
local function dress(parent, hold, row)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(WIDTH, HEIGHT)
  f:SetPoint("BOTTOM", Holds.place, "BOTTOM", 0, (row - 1) * (HEIGHT + GAP))
  Style.Box(f, "round10", "panel")
  f.Icon = Style.Icon(f, 26)
  f.Icon:SetPoint("LEFT", 7, 0)
  f.Icon:Set(nil, hold.spells[1], hold.icon)
  f.Name = Style.Text(f, 12)
  f.Name:SetPoint("TOPLEFT", 42, -7)
  f.Name:SetText(hold.name)
  f.Time = Style.Text(f, 12)
  f.Time:SetPoint("TOPRIGHT", -10, -7)
  local track = CreateFrame("Frame", nil, f)
  track:SetPoint("BOTTOMLEFT", 42, 8)
  track:SetPoint("BOTTOMRIGHT", -10, 8)
  track:SetHeight(6)
  Style.Box(track, "round6", "empty"):SetTextureSliceMargins(3, 3, 3, 3)
  f.Bar = CreateFrame("StatusBar", nil, track)
  f.Bar:SetAllPoints()
  f.Bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  Style.Paint(f.Bar:GetStatusBarTexture(), "accent")
  return f
end

local function addSlot(container, unit, hold, row)
  local slot = { container = container, unit = unit, key = hold.key, on = true }
  ns.AuraWatch.Add(container, hold.key, FILTER, { spells = hold.spells }, function(b)
    local f = dress(b, hold, row)
    b:SetIcon(f.Icon)
    b:SetDurationBar(f.Bar, { direction = Enum.StatusBarTimerDirection.RemainingTime })
    b:SetDurationText(f.Time, {})
    slot.look = f
  end)
  Holds.slots[#Holds.slots + 1] = slot
end

local function build()
  local units = { "target", "focus" }
  for i = 1, PLATES do units[#units + 1] = "nameplate" .. i end
  Holds.containers = {}
  for _, unit in ipairs(units) do
    local c = ns.AuraWatch.Container(Holds.place, unit)
    Holds.containers[unit] = c
    for row, hold in ipairs(holds()) do addSlot(c, unit, hold, row) end
  end
end

-- While an enemy may be held ---------------------------------------------------------

local watch = CreateFrame("Frame")
local EVENTS = { "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }
local NAMES = { PLAYER_TARGET_CHANGED = "target", PLAYER_FOCUS_CHANGED = "focus" }

-- The game's frame does not notice by itself that "target" is somebody else now.
local function ask(unit)
  local c = Holds.containers[unit]
  if c then c:UpdateAllAuras() end
end

-- It does not notice either that the enemy died in combat.
local function checkDead()
  for _, slot in ipairs(Holds.slots) do
    local on = Needs.Open(UnitIsDead(slot.unit)) ~= true
    if on ~= slot.on then
      slot.on = on
      slot.container:SetAuraSlotEnabled(slot.key, on)
    end
  end
end

watch:SetScript("OnEvent", function(_, event, unit) ask(NAMES[event] or unit) end)

local function stop()
  Holds.ticker:Cancel()
  Holds.ticker = nil
  for _, event in ipairs(EVENTS) do watch:UnregisterEvent(event) end
end

-- After a cast of the player. Nothing of this runs at any other time.
function Holds.Cast(spell)
  if not Holds.containers or Needs.IsSecret(spell) then return end
  local ours = false
  for _, hold in ipairs(holds()) do ours = ours or tContains(hold.spells, spell) end
  if not ours then return end
  Holds.ends = GetTime() + LONGEST
  if Holds.ticker then return end
  for _, event in ipairs(EVENTS) do watch:RegisterEvent(event) end
  Holds.ticker = C_Timer.NewTicker(0.2, function()
    checkDead()
    if GetTime() > Holds.ends then stop() end
  end)
end

-- Showing it ---------------------------------------------------------------------------

-- While the settings are open, the bar is there to see, with a made-up time.
function Holds.Preview()
  if not Holds.place then return end
  local shown = wanted() and ns.Settings.IsOpen() and not ns.Button.fighting
  Holds.looks = Holds.looks or {}
  for row, hold in ipairs(holds()) do
    local f = Holds.looks[row]
    if shown and not f then
      f = dress(Holds.place, hold, row)
      f.Time:SetText("32s")
      f.Bar:SetMinMaxValues(0, 50)
      f.Bar:SetValue(32)
      Holds.looks[row] = f
    end
    if f then f:SetShown(shown and isLearned(hold)) end
  end
end

-- In the look "free" it is a part that the player can move.
local function isAlone() return ns.DB.ui.look == "free" and wanted() end

-- Until then, and in the other looks: right above the button, and it moves with it. Near the top of the screen it is below.
local function home(place)
  if ns.DB.ui.y > UIParent:GetHeight() / 2 - 140 then
    place:SetPoint("TOP", ns.Button.action, "BOTTOM", 0, -BELOW)
  else
    place:SetPoint("BOTTOM", ns.Button.holder, "TOP", 0, ABOVE)
  end
end

function Holds.Scale()
  if Holds.place then Holds.place:SetScale(ns.DB.ui.scale) end
end

-- Outside combat only. Nothing is made before the player has learned such a spell.
function Holds.Refresh()
  local list, learned = holds(), false
  for _, hold in ipairs(list) do learned = learned or isLearned(hold) end
  if not learned then return end
  if not Holds.place then
    Holds.place = CreateFrame("Frame", "PressPlayHold", UIParent)
    Holds.place:SetSize(WIDTH, #list * (HEIGHT + GAP) - GAP)
    Holds.place:SetFrameStrata("MEDIUM")
    Holds.Scale()
    ns.Move.Add(Holds.place, Holds.Title(), "hold", home, isAlone)
    ns.Move.Place()
  end
  if wanted() and not Holds.containers then xpcall(build, geterrorhandler()) end -- the button works without it
  for _, c in pairs(Holds.containers or {}) do c:SetEnabled(wanted()) end
  Holds.Preview()
end

-- The word for it in the settings. Nil when the class has nothing of the sort.
function Holds.Title()
  local list = holds()
  if #list > 0 then return #list == 1 and ns.Copy.holdOne:format(list[1].name) or ns.Copy.holdMany end
end

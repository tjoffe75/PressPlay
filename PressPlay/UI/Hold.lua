local _, ns = ...

-- A bar that counts down while the player holds an enemy, such as with Polymorph. A class names the spells:
--   holds = { { key, name, icon, spells = { every rank and form } }, .. }   one bar for each of them
--
-- In combat the game tells no addon what is on an enemy. But it has a frame of its own for this, the aura
-- container: it is told which spells to look for on which unit, and then the game itself shows the bar,
-- counts it down, and takes it away when the enemy wakes up. So the bar is never a guess. What is inside such
-- a frame can only be changed outside combat.
local Hold = { slots = {} }
ns.Hold = Hold
local Style, Needs = ns.Style, ns.Needs

local WIDTH, HEIGHT, GAP, ABOVE, BELOW = 200, 38, 6, 16, 56
local FILTER = "HARMFUL|PLAYER" -- only what the player has cast
local LONGEST = 60 -- seconds, a little more than any spell of this sort holds
local PLATES = 40

local function open(v) if not Needs.IsSecret(v) then return v end end

local function holds() return ns.Class.holds or {} end

function Hold.Learned(hold)
  for _, id in ipairs(hold.spells) do
    if Needs.api.Known(id) then return true end
  end
  return false
end

local function wanted() return not ns.DB.ui.hide.hold end

-- The bar itself. All copies look the same and have nothing see-through, because an enemy can be both the
-- target and a nameplate, and then two of them lie on top of each other.
local function dress(parent, row)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(WIDTH, HEIGHT)
  f:SetPoint("BOTTOM", Hold.place, "BOTTOM", 0, (row - 1) * (HEIGHT + GAP))
  Style.Box(f, "round10", "panel")
  f.Icon = Style.Icon(f, 26)
  f.Icon:SetPoint("LEFT", 7, 0)
  f.Name = Style.Text(f, 12)
  f.Name:SetPoint("TOPLEFT", 42, -7)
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

-- Gives the game its frame for one unit and one kind of hold. Its own place does not matter: what we draw in
-- it has a place of its own.
local function addSlot(container, unit, hold, row)
  local slot = { container = container, unit = unit, key = hold.key, on = true }
  local ids = {} -- the game wants them as keys
  for _, id in ipairs(hold.spells) do ids[id] = true end
  container:AddAuraSlot(hold.key, FILTER, {
    candidateFilters = { includeSpellIDs = ids },
    initializeFrame = function(b)
      b:SetSize(1, 1)
      b:SetPoint("CENTER", Hold.place)
      b:EnableMouse(false)
      local f = dress(b, row)
      f.Name:SetText(hold.name)
      f.Icon:Set(nil, hold.spells[1], hold.icon)
      b:SetIcon(f.Icon)
      b:SetDurationBar(f.Bar, { direction = Enum.StatusBarTimerDirection.RemainingTime })
      b:SetDurationText(f.Time, {})
      slot.look = f
    end,
  })
  Hold.slots[#Hold.slots + 1] = slot
end

local function build()
  C_AddOns.LoadAddOn("Blizzard_AuraContainer")
  local units = { "target", "focus" }
  for i = 1, PLATES do units[#units + 1] = "nameplate" .. i end
  Hold.containers = {}
  for _, unit in ipairs(units) do
    local c = CreateFrame("AuraContainer", nil, Hold.place, "CustomAuraContainerTemplate")
    Hold.containers[unit] = c
    c:SetUnit(unit)
    for row, hold in ipairs(holds()) do addSlot(c, unit, hold, row) end
  end
end

-- While an enemy may be held ---------------------------------------------------------

local watch = CreateFrame("Frame")
local EVENTS = { "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }
local NAMES = { PLAYER_TARGET_CHANGED = "target", PLAYER_FOCUS_CHANGED = "focus" }

-- The game's frame does not notice by itself that "target" is somebody else now.
local function ask(unit)
  local c = Hold.containers[unit]
  if c then c:UpdateAllAuras() end
end

-- It does not notice either that the enemy died in combat.
local function checkDead()
  for _, slot in ipairs(Hold.slots) do
    local on = open(UnitIsDead(slot.unit)) ~= true
    if on ~= slot.on then
      slot.on = on
      slot.container:SetAuraSlotEnabled(slot.key, on)
    end
  end
end

watch:SetScript("OnEvent", function(_, event, unit) ask(NAMES[event] or unit) end)

local function stop()
  Hold.ticker:Cancel()
  Hold.ticker = nil
  for _, event in ipairs(EVENTS) do watch:UnregisterEvent(event) end
end

-- After a cast of the player. Nothing of this runs at any other time.
function Hold.Cast(spell)
  if not Hold.containers or Needs.IsSecret(spell) then return end
  local ours = false
  for _, hold in ipairs(holds()) do ours = ours or tContains(hold.spells, spell) end
  if not ours then return end
  Hold.ends = GetTime() + LONGEST
  if Hold.ticker then return end
  for _, event in ipairs(EVENTS) do watch:RegisterEvent(event) end
  Hold.ticker = C_Timer.NewTicker(0.2, function()
    checkDead()
    if GetTime() > Hold.ends then stop() end
  end)
end

-- Showing it ---------------------------------------------------------------------------

-- While the settings are open, the bar is there to see, with a made-up time.
function Hold.Preview()
  if not Hold.place then return end
  local shown = wanted() and ns.Settings.IsOpen() and not ns.Button.fighting
  Hold.looks = Hold.looks or {}
  for row, hold in ipairs(holds()) do
    local f = Hold.looks[row]
    if shown and not f then
      f = dress(Hold.place, row)
      f.Name:SetText(hold.name)
      f.Icon:Set(nil, hold.spells[1], hold.icon)
      f.Time:SetText("32s")
      f.Bar:SetMinMaxValues(0, 50)
      f.Bar:SetValue(32)
      Hold.looks[row] = f
    end
    if f then f:SetShown(shown and Hold.Learned(hold)) end
  end
end

-- Right above the button, and it moves with it. Near the top of the screen it is below.
local function settle()
  local ui, place = ns.DB.ui, Hold.place
  place:SetScale(ui.scale)
  place:ClearAllPoints()
  if ui.y > UIParent:GetHeight() / 2 - 140 then
    place:SetPoint("TOP", ns.Button.action, "BOTTOM", 0, -BELOW)
  else
    place:SetPoint("BOTTOM", ns.Button.holder, "TOP", 0, ABOVE)
  end
end

-- Outside combat only. Nothing is made before the player has learned such a spell.
function Hold.Refresh()
  local list, learned = holds(), false
  for _, hold in ipairs(list) do learned = learned or Hold.Learned(hold) end
  if not learned then return end
  if not Hold.place then
    Hold.place = CreateFrame("Frame", "PressPlayHold", UIParent)
    Hold.place:SetSize(WIDTH, #list * (HEIGHT + GAP) - GAP)
    Hold.place:SetFrameStrata("MEDIUM")
  end
  settle()
  if wanted() and not Hold.containers then xpcall(build, geterrorhandler()) end -- the button works without it
  for _, c in pairs(Hold.containers or {}) do c:SetEnabled(wanted()) end
  Hold.Preview()
end

-- The word for it in the settings. Nil when the class has nothing of the sort.
function Hold.Title()
  local list = holds()
  if #list > 0 then return #list == 1 and ns.Copy.holdOne:format(list[1].name) or ns.Copy.holdMany end
end

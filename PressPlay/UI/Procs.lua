local _, ns = ...

-- A round icon that lights up while the player has a proc, with the time left and how many there are. The
-- icon is the spell to press, and the words are the name of the proc. A class names its procs:
--   procs = { { key, name, icon, .. }, .. }   name of the proc, icon of the spell to press, and then:
--     press    optional: the ranks of that spell, for its own icon
--     auras    the buffs that are the proc
--     longest  in place of auras for a harmful effect the player has on itself, which the game does not let
--              us look for by its number: the longest it can last. Only for a class with no other such effect
--     talent   what gives the proc. The player's own stand in the middle, and the others outside them
--     stacks   optional, true when there can be more than one
--     timeless optional, true when it stays until it is used
-- The game shows and hides them (see UI/Watch.lua), so nothing of ours runs in a fight.
local Procs = {}
ns.Procs = Procs
local Style, Combat, Copy, DB, Watch = ns.Style, ns.Combat, ns.Copy, ns.DB, ns.Watch

local SIZE, STEP, HEIGHT = 64, 112, 110

local function procs() return ns.Class.procs or {} end
local function wanted() return not DB.ui.hide.procs end
function Procs.IsOwn(proc) return ns.Needs.Best(proc.talent) ~= nil end
local isOwn = Procs.IsOwn
function Procs.SoundFile(name) return "Interface\\AddOns\\PressPlay\\Media\\" .. name .. ".mp3" end

-- What the player has chosen to see of it. What is not wanted is made clear, because the game itself writes and shows it.
local function fit(f, proc)
  local p = DB.Proc(proc.key)
  f:SetScale(p.size)
  f.Name:SetAlpha(p.noName and 0 or 1)
  f.Time:SetAlpha(p.noTime and 0 or 1)
  f.Count:SetAlpha(p.noCount and 0 or 1)
  -- The digits change all the time and are not equally wide, so its left edge stands still.
  f.Time:SetPoint("TOPLEFT", f, "BOTTOM", -15, p.noName and -6 or -22)
end

-- The icon, its light and its words.
local function dress(spot, parent, proc)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(SIZE, SIZE)
  f:SetPoint("CENTER", spot)
  local light = Style.Picture(f, 124, "glow", "accent", "BACKGROUND")
  light:SetPoint("CENTER")
  light:SetBlendMode("ADD")
  light:SetAlpha(0.45)
  Style.Picture(f, SIZE, "disc", "panel", "BORDER"):SetPoint("CENTER")
  f.Icon = Style.Icon(f, 50)
  f.Icon:SetPoint("CENTER")
  f.Icon:Set(nil, proc.press and proc.press[1], proc.icon)
  Style.Picture(f, SIZE + 2, "ring1", "accent", "OVERLAY"):SetPoint("CENTER")
  f.Name = Style.Text(f, 13, "white", true)
  f.Name:SetPoint("TOP", f, "BOTTOM", 0, -6)
  f.Name:SetText(proc.name)
  f.Time = Style.Text(f, 13, "white", true)
  f.Count = Style.Text(f, 20, "white", true)
  f.Count:SetPoint("BOTTOMRIGHT", 5, -3)
  fit(f, proc)
  return f
end

-- How the game is to write a number: nothing below the first step, and then in this format. Without it the game writes
-- the time in whole seconds, and how many there are from two and up.
local function written(step, format)
  local make = C_StringUtil and C_StringUtil.CreateNumericRuleFormatter
  if not make then return end
  local f = make()
  f:SetBreakpoints({ { threshold = 0, format = "" }, { threshold = step, step = step, format = format } })
  return f
end

local function build()
  local c = Watch.Container(Procs.place, "player")
  Procs.container, Procs.looks = c, {}
  local time, count = written(0.01, "%.2f"), written(1, "%.0f")
  for i, proc in ipairs(procs()) do
    local filter = proc.longest and "HARMFUL|PLAYER" or "HELPFUL"
    Watch.Add(c, proc.key, filter, { spells = proc.auras, longest = proc.longest }, function(b)
      local f = dress(Procs.spots[i], b, proc)
      b:SetDurationText(f.Time, { textFormatter = time })
      if proc.stacks then b:SetApplicationCount(f.Count, { formatter = count }) end
      Procs.looks[i] = f
    end)
  end
end

-- Own side by side around the middle, and the others outside them, on each side in turn.
local function line(own, other)
  local width = 0
  for _, spot in ipairs(own) do width = width + spot.room end
  local x = -width / 2
  for _, spot in ipairs(own) do
    spot:SetPoint("CENTER", x + spot.room / 2, 0)
    x = x + spot.room
  end
  local ends = { [1] = width / 2, [-1] = width / 2 } -- how far the row reaches on each side
  for i, spot in ipairs(other) do
    local side = i % 2 == 1 and 1 or -1
    spot:SetPoint("CENTER", side * (ends[side] + spot.room / 2), 0)
    ends[side] = ends[side] + spot.room
  end
  Procs.place:SetSize(math.max(width, 1), HEIGHT)
end

-- Places the spots in a row: each proc has a place of its own, because nothing can be moved in combat. The player's
-- own stand in the middle. The others go outside them, so that one is never lost if the game does not tell about
-- its talent. One that is turned off takes no room.
local function arrange()
  local own, other = {}, {}
  for i, proc in ipairs(procs()) do
    local spot, p = Procs.spots[i], DB.Proc(proc.key)
    spot.own, spot.room = isOwn(proc), p.off and 0 or STEP * p.size
    local list = spot.own and own or other
    list[#list + 1] = spot
  end
  if #own == 0 then
    own, other = other, own
    for _, spot in ipairs(own) do spot.own = true end
  end
  line(own, other)
end

local function example(spot, proc)
  local f = dress(spot, Procs.place, proc)
  f.Time:SetText(proc.timeless and "" or "8.25")
  f.Count:SetText(proc.stacks and "2" or "")
  return f
end

-- While the settings are open, the player's own are there to see and to drag, with a made-up time.
function Procs.Preview()
  local place = Procs.place
  if not place then return end
  local shown = wanted() and ns.Settings.IsOpen() and not ns.Button.fighting
  for i, proc in ipairs(procs()) do
    local spot = Procs.spots[i]
    local show = shown and spot.own and not DB.Proc(proc.key).off
    if show and not spot.Example then spot.Example = example(spot, proc) end
    if spot.Example then
      fit(spot.Example, proc)
      spot.Example:SetShown(show)
    end
  end
  if not Combat.Locked() then place:EnableMouse(shown) end
end

local function settle()
  local ui, place = DB.ui, Procs.place
  place:SetScale(ui.scale)
  place:ClearAllPoints()
  place:SetPoint("CENTER", UIParent, "CENTER", ui.procX / ui.scale, ui.procY / ui.scale)
end

local function drop(place)
  place:StopMovingOrSizing()
  local x, y = place:GetCenter()
  local px, py = UIParent:GetCenter()
  local ui = DB.ui
  if x and px then ui.procX, ui.procY = x * ui.scale - px, y * ui.scale - py end
  settle()
end

local function make()
  local place = CreateFrame("Frame", "PressPlayProcs", UIParent)
  place:SetFrameStrata("MEDIUM")
  place:SetMovable(true)
  place:SetClampedToScreen(true)
  place:RegisterForDrag("LeftButton")
  place:SetScript("OnDragStart", Combat.Guard(function()
    if not DB.ui.locked then place:StartMoving() end
  end))
  place:SetScript("OnDragStop", Combat.Guard(drop))
  ns.Widgets.Tooltip(place, function() return Copy.procs, not DB.ui.locked and Copy.moveHelp or nil end)
  Procs.place, Procs.spots, Procs.sounds = place, {}, {}
  for i = 1, #procs() do
    Procs.spots[i] = CreateFrame("Frame", nil, place)
    Procs.spots[i]:SetSize(SIZE, SIZE)
  end
end

-- Tells the game what the player has chosen to see.
local function choose()
  Procs.container:SetEnabled(wanted())
  for i, proc in ipairs(procs()) do
    if Procs.looks[i] then fit(Procs.looks[i], proc) end
    Procs.container:SetAuraSlotEnabled(proc.key, not DB.Proc(proc.key).off)
  end
end

-- Tells the game which sounds to play, when that has changed. If it says no, it is asked again the next time.
local function setSounds()
  for _, proc in ipairs(procs()) do
    local p, now = DB.Proc(proc.key), Procs.sounds[proc.key] or { handles = {} }
    local sound = wanted() and not p.off and proc.auras and p.sound or nil
    if sound ~= now.sound and Watch.Silence(now.handles) then
      now.sound = nil
      if sound then
        local done
        now.handles, done = Watch.Sound(proc.auras, Procs.SoundFile(sound), proc.stacks)
        now.sound = done and sound or nil
      end
    end
    Procs.sounds[proc.key] = now
  end
end

-- Outside combat only.
function Procs.Refresh()
  if #procs() == 0 then return end
  if not Procs.place then
    if not wanted() then return end
    make()
  end
  arrange()
  settle()
  if wanted() and not Procs.container then xpcall(build, geterrorhandler()) end -- the button works without it
  if Procs.container then choose() end
  setSounds()
  Procs.Preview()
end

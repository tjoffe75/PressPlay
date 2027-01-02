local _, ns = ...

-- The round icons that light up: the procs (UI/Procs.lua), the reminders (UI/Reminders.lua), and the warnings
-- and openings (UI/Signals.lua). This file draws them and gives each a place.
-- The player puts them in groups; a group is a row that is moved as one, and the same one can be in
-- more than one of them. Only what goes with the talents the player has is there, and what is turned off takes no room.
local Alerts = {}
ns.Alerts = Alerts
local Style, Copy, DB = ns.Style, ns.Copy, ns.DB

local SIZE, ROOM, LINE = 64, 112, 16 -- the icon, the room it has with its light and words, and a line of its name
local all, own, places = nil, nil, {} -- every item of the class, those that are no proc, and the row of each group
local spots, ends = {}, {} -- in each group: the spot of each item when all are lit, and where each reminder is in a fight

-- A reminder or a warning has spells. A proc has only a talent that gives it.
function Alerts.IsReminder(item) return item.spells ~= nil end
function Alerts.IsShield(item) return tContains(ns.Class.reminders or {}, item) end
function Alerts.IsWarning(item) return tContains(ns.Class.warnings or {}, item) end
function Alerts.IsOpening(item) return tContains(ns.Class.openings or {}, item) end
function Alerts.IsOwn(item) return ns.Needs.Best(item.talent or item.spells or item.press) ~= nil end
-- The spell whose own icon is shown, or nil for the icon named by the class.
function Alerts.Spell(item) return (item.press or item.spells or {})[1] end
function Alerts.Spot(item, group) return spots[group] and spots[group][item.key] end
function Alerts.End(item, group) return ends[group] and ends[group][item.key] end

-- Is it in this group?
function Alerts.In(item, group)
  local groups = DB.Proc(item.key).groups
  if groups then return groups[group] == true end
  return group == (item.group or Alerts.IsReminder(item) and 2 or 1)
end

-- Is it in this group, and the group is not turned off? Without a group: in any such group?
function Alerts.Active(item, group)
  if group then return Alerts.In(item, group) and not DB.class.offGroups[group] end
  for i = 1, DB.GROUPS do
    if Alerts.Active(item, i) then return true end
  end
  return false
end

-- Its own size, times that of the group. The arcs round the character are in no group.
function Alerts.Size(item, group)
  return DB.Proc(item.key).size * (group and DB.class.groupSizes[group] or 1)
end

-- Is it on, in this group or in any?
function Alerts.IsOn(item, group)
  return Alerts.Active(item, group) and not DB.ui.hide.procs and not DB.Proc(item.key).off and Alerts.IsOwn(item)
end

-- Into one more group. One that was off is then only in that one.
function Alerts.Put(item, group)
  local p, groups = DB.Proc(item.key), { [group] = true }
  for i = 1, DB.GROUPS do
    if not p.off and Alerts.In(item, i) then groups[i] = true end
  end
  p.groups, p.off = groups, nil
end

-- Out of a group. In none it is off, and remembers the last one.
function Alerts.Take(item, group)
  local p, groups = DB.Proc(item.key), {}
  for i = 1, DB.GROUPS do
    if i ~= group and Alerts.In(item, i) then groups[i] = true end
  end
  if next(groups) then p.groups = groups else p.off = true end
end

-- Those of UI/Signals.lua.
local signals
function Alerts.Signals()
  if not signals then
    signals = {}
    tAppendAll(signals, ns.Class.warnings or {})
    tAppendAll(signals, ns.Class.openings or {})
  end
  return signals
end

-- All but the procs: what is ours to show in a fight.
local function ours()
  if not own then
    own = {}
    tAppendAll(own, ns.Class.reminders or {})
    tAppendAll(own, Alerts.Signals())
  end
  return own
end

function Alerts.All()
  if not all then
    all = {}
    tAppendAll(all, ns.Class.procs or {})
    tAppendAll(all, ours())
  end
  return all
end

-- What the player has chosen to see of it. What is not wanted is made clear, because the game itself writes and shows it.
function Alerts.Fit(f, item, group)
  local p = DB.Proc(item.key)
  f:SetScale(Alerts.Size(item, group))
  f.Name:SetAlpha(p.noName and 0 or 1)
  f.Time:SetAlpha(p.noTime and 0 or 1)
  f.Count:SetAlpha(p.noCount and 0 or 1)
  local y = p.noName and -6 or -6 - LINE * f.Name:GetNumLines()
  if Alerts.IsReminder(item) then
    f.Time:SetPoint("TOP", f, "BOTTOM", 0, y)
  else -- the digits change all the time and are not equally wide, so its left edge stands still
    f.Time:SetPoint("TOPLEFT", f, "BOTTOM", -12, y)
  end
end

-- How wide and how high its room in the group is. Across the row all have the same, so that they stand in line.
function Alerts.Room(item, group)
  local along, across = ROOM * Alerts.Size(item, group), 0
  for _, other in ipairs(Alerts.All()) do
    if Alerts.IsOn(other, group) then across = math.max(across, ROOM * Alerts.Size(other, group)) end
  end
  if DB.class.columns[group] then return across, along end
  return along, across
end

-- The icon, its light and its words, with its middle on at. A reminder is yellow and says that something
-- is missing, unless it is given another color.
function Alerts.Dress(parent, at, item, group, other)
  local f, remind = CreateFrame("Frame", nil, parent), Alerts.IsReminder(item) and not other
  local color = other or remind and "next" or "accent"
  f:SetSize(SIZE, SIZE)
  f:SetPoint("CENTER", at)
  local light = Style.Picture(f, 124, "glow", color, "BACKGROUND")
  light:SetPoint("CENTER")
  light:SetBlendMode("ADD")
  light:SetAlpha(0.45)
  Style.Picture(f, SIZE, "disc", "panel", "BORDER"):SetPoint("CENTER")
  f.Icon = Style.Icon(f, 50)
  f.Icon:SetPoint("CENTER")
  f.Icon:Set(nil, Alerts.Spell(item), item.icon)
  f.Ring = Style.Picture(f, SIZE + 2, "ring1", color, "OVERLAY")
  f.Ring:SetPoint("CENTER")
  f.Name = Style.Text(f, 13, "white", true)
  f.Name:SetPoint("TOP", f, "BOTTOM", 0, -6)
  f.Name:SetWidth(ROOM - 4) -- a long name gets two lines
  f.Name:SetText(item.name)
  f.Time = Style.Text(f, 13, remind and "next" or "white", true)
  f.Time:SetText(remind and (Alerts.IsWarning(item) and Copy.isOn or Copy.missing) or "")
  f.Count = Style.Text(f, 20, "white", true)
  f.Count:SetPoint("BOTTOMRIGHT", 5, -3)
  Alerts.Fit(f, item, group)
  return f
end

local function make()
  local root = CreateFrame("Frame", "PressPlayAlerts", UIParent)
  root:SetFrameStrata("MEDIUM")
  root:SetSize(1, 1)
  root:SetPoint("CENTER")
  Alerts.root = root
end

-- template: of the game, for what is fastened to its row. It and all that is made in it may then not listen to its own size.
local function makeSpots(list, template)
  local made = {}
  for _, item in ipairs(list) do
    made[item.key] = CreateFrame("Frame", nil, Alerts.root, template)
    made[item.key]:SetSize(SIZE, SIZE)
    made[item.key]:SetPoint("CENTER")
  end
  return made
end

local function place(group)
  if not places[group] then
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetFrameStrata("MEDIUM")
    ns.Move.Add(f, Copy.groupName:format(group), group == 1 and "proc" or "group" .. group)
    places[group] = f
  end
  return places[group]
end
Alerts.Place = place

-- Puts frame at a distance from a point: to the right of it, or in a column below it.
local function put(frame, to, group, distance)
  local down = DB.class.columns[group]
  local edge = to == places[group] and "CENTER" or down and "BOTTOM" or "RIGHT"
  frame:ClearAllPoints()
  frame:SetPoint("CENTER", to, edge, down and 0 or distance, down and -distance or 0)
end

-- Those in a list that are on in the group, and how long they are together.
local function listed(list, group)
  local long, row = 0, {}
  for _, item in ipairs(list or {}) do
    if Alerts.IsOn(item, group) then
      row[#row + 1] = item
      long = long + ROOM * Alerts.Size(item, group)
    end
  end
  return row, long
end

-- Puts them one after another, from a distance x on.
local function line(row, frames, to, group, x)
  for _, item in ipairs(row) do
    local room = ROOM * Alerts.Size(item, group)
    put(frames[item.key], to, group, x + room / 2)
    x = x + room
  end
end

-- All of them around the middle, as they are seen while the settings are open.
local function arrange(group)
  local row, long = listed(Alerts.All(), group)
  if #row == 0 then
    if places[group] then places[group]:Hide() end
    return
  end
  spots[group] = spots[group] or makeSpots(Alerts.All())
  local f = place(group)
  local wide, high = Alerts.Room(row[1], group)
  f:SetScale(DB.ui.scale)
  if DB.class.columns[group] then high = long else wide = long end
  f:SetSize(wide, high)
  f:Show()
  line(row, spots[group], f, group, -long / 2)
end

-- In a fight the game moves the procs together, and no addon knows how many there are. The reminders are fastened to the
-- end of its row. The row stands so far to the side that all of it together is in the middle.
local function follow(group)
  local reminders, long = listed(ours(), group)
  local game = Alerts.Any(ns.Class.procs or {}, group) and ns.Procs.containers[group]
  if game then put(game, places[group], group, -long / 2) end
  if #reminders == 0 then return end
  ends[group] = ends[group] or makeSpots(ours(), "DisableUntrustedLayoutScriptsTemplate")
  line(reminders, ends[group], game or places[group], group, game and 0 or -long / 2)
end

local function example(item, group)
  local f = Alerts.Dress(Alerts.root, spots[group][item.key], item, group)
  if not Alerts.IsReminder(item) then f.Time:SetText((item.timeless or Alerts.IsOpening(item)) and "" or "8.2") end
  f.Count:SetText(item.stacks and "2" or "")
  return f
end

-- While the settings are open, the player's own are there to see and to drag, with a made-up time.
function Alerts.Preview()
  if not Alerts.root then return end
  local shown = ns.Settings.IsOpen() and not ns.Combat.fighting
  for _, item in ipairs(Alerts.All()) do
    local other = Alerts.IsShield(item) and ns.ShieldGauge.Preview(item, shown) or item.quiet
    for group, list in pairs(spots) do
      local spot, show = list[item.key], shown and not other and Alerts.IsOn(item, group)
      if show and not spot.Example then spot.Example = example(item, group) end
      if spot.Example then
        Alerts.Fit(spot.Example, item, group)
        spot.Example:SetShown(show)
      end
    end
  end
  ns.Reminders.Update()
  ns.Signals.Update()
end

-- Is any of them on, in this group or in any?
function Alerts.Any(list, group)
  for _, item in ipairs(list) do
    if Alerts.IsOn(item, group) then return true end
  end
  return false
end

-- After a change of the talents or the settings. Outside combat only. Nothing is made before there is something to show.
function Alerts.Refresh()
  if not Alerts.root then
    if not Alerts.Any(Alerts.All()) then return end
    make()
  end
  Alerts.root:SetScale(DB.ui.scale)
  for group = 1, DB.GROUPS do arrange(group) end
  ns.Procs.Refresh()
  for group = 1, DB.GROUPS do follow(group) end
  ns.Reminders.Refresh()
  ns.Signals.Refresh()
  ns.Move.Place()
  ns.Move.Refresh() -- one that is new can be dragged at once
  Alerts.Preview()
end

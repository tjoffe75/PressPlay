local _, ns = ...

-- The round icons that light up: the procs (UI/Procs.lua) and the reminders (UI/Reminders.lua). This file draws them and
-- gives each a place. The player puts them in groups; a group is a row that is moved as one, and the same one can be in
-- more than one of them. Only what goes with the
-- talents the player has is there, and what is turned off takes no room.
local Alerts = {}
ns.Alerts = Alerts
local Style, Copy, DB = ns.Style, ns.Copy, ns.DB

local SIZE, STEP, HEIGHT = 64, 112, 110
local all, places, spots = nil, {}, {} -- every item of the class, the row of each group, and in each group the spot of each item

-- A reminder has the spells to cast. A proc has a talent that gives it.
function Alerts.IsReminder(item) return item.spells ~= nil end
function Alerts.IsOwn(item) return ns.Needs.Best(item.talent or item.spells) ~= nil end
-- The spell whose own icon is shown, or nil for the icon named by the class.
function Alerts.Spell(item) return (item.press or item.spells or {})[1] end
function Alerts.Spot(item, group) return spots[group] and spots[group][item.key] end

-- Is it in this group?
function Alerts.In(item, group)
  local groups = DB.Proc(item.key).groups
  if groups then return groups[group] == true end
  return group == (Alerts.IsReminder(item) and 2 or 1)
end

-- Is it in this group, and the group is not turned off? Without a group: in any such group?
function Alerts.Active(item, group)
  if group then return Alerts.In(item, group) and not DB.class.offGroups[group] end
  for i = 1, DB.GROUPS do
    if Alerts.Active(item, i) then return true end
  end
  return false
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

function Alerts.All()
  if not all then
    all = {}
    tAppendAll(all, ns.Class.procs or {})
    tAppendAll(all, ns.Class.reminders or {})
  end
  return all
end

-- What the player has chosen to see of it. What is not wanted is made clear, because the game itself writes and shows it.
function Alerts.Fit(f, item)
  local p = DB.Proc(item.key)
  f:SetScale(p.size)
  f.Name:SetAlpha(p.noName and 0 or 1)
  f.Time:SetAlpha(p.noTime and 0 or 1)
  f.Count:SetAlpha(p.noCount and 0 or 1)
  local y = p.noName and -6 or -22
  if Alerts.IsReminder(item) then
    f.Time:SetPoint("TOP", f, "BOTTOM", 0, y)
  else -- the digits change all the time and are not equally wide, so its left edge stands still
    f.Time:SetPoint("TOPLEFT", f, "BOTTOM", -12, y)
  end
end

-- The icon, its light and its words, over the spot of the item in the group. A reminder is yellow and says that something
-- is missing, unless it is given another color.
function Alerts.Dress(parent, item, group, other)
  local f, remind = CreateFrame("Frame", nil, parent), Alerts.IsReminder(item) and not other
  local color = other or remind and "next" or "accent"
  f:SetSize(SIZE, SIZE)
  f:SetPoint("CENTER", spots[group][item.key])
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
  f.Name:SetText(item.name)
  f.Time = Style.Text(f, 13, remind and "next" or "white", true)
  f.Time:SetText(remind and Copy.missing or "")
  f.Count = Style.Text(f, 20, "white", true)
  f.Count:SetPoint("BOTTOMRIGHT", 5, -3)
  Alerts.Fit(f, item)
  return f
end

local function make()
  local root = CreateFrame("Frame", "PressPlayAlerts", UIParent)
  root:SetFrameStrata("MEDIUM")
  root:SetSize(1, 1)
  root:SetPoint("CENTER")
  Alerts.root = root
end

local function makeSpots(group)
  spots[group] = {}
  for _, item in ipairs(Alerts.All()) do
    local spot = CreateFrame("Frame", nil, Alerts.root)
    spot:SetSize(SIZE, SIZE)
    spot:SetPoint("CENTER")
    spots[group][item.key] = spot
  end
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

-- Side by side around the middle. Each has a place of its own, because nothing can be moved in combat.
local function arrange(group)
  local width, row = 0, {}
  for _, item in ipairs(Alerts.All()) do
    if Alerts.IsOn(item, group) then
      row[#row + 1] = item
      width = width + STEP * DB.Proc(item.key).size
    end
  end
  if #row == 0 then
    if places[group] then places[group]:Hide() end
    return
  end
  if not spots[group] then makeSpots(group) end
  local f, x = place(group), -width / 2
  f:SetScale(DB.ui.scale)
  f:SetSize(width, HEIGHT)
  f:Show()
  for _, item in ipairs(row) do
    local room = STEP * DB.Proc(item.key).size
    local spot = spots[group][item.key]
    spot:ClearAllPoints()
    spot:SetPoint("CENTER", f, "CENTER", x + room / 2, 0)
    x = x + room
  end
end

local function example(item, group)
  local f = Alerts.Dress(Alerts.root, item, group)
  if not Alerts.IsReminder(item) then f.Time:SetText(item.timeless and "" or "8.2") end
  f.Count:SetText(item.stacks and "2" or "")
  return f
end

-- While the settings are open, the player's own are there to see and to drag, with a made-up time.
function Alerts.Preview()
  if not Alerts.root then return end
  local shown = ns.Settings.IsOpen() and not ns.Button.fighting
  for _, item in ipairs(Alerts.All()) do
    local other = Alerts.IsReminder(item) and ns.ShieldGauge.Preview(item, shown)
    for group, list in pairs(spots) do
      local spot, show = list[item.key], shown and not other and Alerts.IsOn(item, group)
      if show and not spot.Example then spot.Example = example(item, group) end
      if spot.Example then
        Alerts.Fit(spot.Example, item)
        spot.Example:SetShown(show)
      end
    end
  end
  ns.Reminders.Update()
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
  ns.Reminders.Refresh()
  ns.Move.Place()
  ns.Move.Refresh() -- one that is new can be dragged at once
  Alerts.Preview()
end

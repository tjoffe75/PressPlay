local _, ns = ...

-- Saved settings. The files can be edited by hand, so every value is checked when it is loaded.
--   DB.account everything that is saved for the account
--   DB.ui     how it looks, where it is and what is shown: of the profile in use (see Core/Profiles.lua)
--   DB.class  for all characters of one class: what to keep ready, and how. Two classes may both have
--             an "armor", so they never share these
--   DB.char   for one character: what it has picked among the spells it knows
local DB = {}
ns.DB = DB

DB.LOOKS = { "circle", "bar", "free" }
DB.LOW, DB.MOST = 5, 1000 -- when to say that there is little left, until the player types another, and the most to type
DB.SCALES = { 0.8, 1, 1.25 } -- of one alert
DB.PERCENT = { 50, 200, 5 } -- the size of everything: the least, the most and the step
DB.GROUP_SIZES = { 0.75, 1, 1.25, 1.5 }
DB.GROUPS = 3 -- how many rows the procs and reminders can be put in
DB.GAUGES = { "arcs", "off" } -- how a shield is shown, when it is not as a ring
DB.DOTS = { "icons", "bars", "off" } -- how the player's own spells on the target are shown
DB.SOUNDS = { "soft", "clear" } -- the files in Media

local function oneOf(value, list, default)
  return tContains(list, value) and value or default
end

local function number(v, default)
  if type(v) == "number" and v == v and v > -10000 and v < 10000 then return v end
  return default
end

-- The player types it, so any whole number will do.
local function amount(v, default)
  if type(v) == "number" and v >= 1 and v <= DB.MOST and v % 1 == 0 then return v end
  return default
end

local function asTable(v) return type(v) == "table" and v or {} end

-- off: what not to keep ready, see DB.IsOff. amounts: how many to carry of each thing. low: at how many it is
-- time to make more. weakest: the sets, such as mana gems, where the weakest one is used first.
-- procs: the choices for each proc, see DB.Proc. hidden: the small buttons not to show.
-- offGroups, groupSizes and columns: the groups of procs that are turned off, the size of each, and those that go
-- downwards, by number.
local CLASS = { "off", "amounts", "low", "weakest", "procs", "hidden", "offGroups", "groupSizes", "columns" }

-- The groups it is in, as { [1] = true, .. }. The test versions of beta6 had only one, in group.
local function cleanGroups(groups, one)
  local clean = {}
  for i = 1, DB.GROUPS do clean[i] = (asTable(groups)[i] == true or type(groups) ~= "table" and one == i) or nil end
  return next(clean) and clean or nil
end

local function cleanProc(saved)
  local p = asTable(saved)
  for _, key in ipairs({ "off", "noName", "noTime", "noCount", "always" }) do p[key] = p[key] == true or nil end
  p.size = oneOf(p.size, DB.SCALES, 1)
  p.gauge = oneOf(p.gauge, DB.GAUGES, nil)
  p.sound = oneOf(p.sound, DB.SOUNDS, nil)
  p.at = oneOf(p.at, { 1, 2, 3, 4 }, nil)
  p.groups, p.group = cleanGroups(p.groups, p.group), nil
  return p
end

local function cleanClass(saved)
  local s = asTable(saved)
  for _, key in ipairs(CLASS) do s[key] = asTable(s[key]) end
  s.alone, s.noRight = nil, nil -- until beta5: buffs not for the group, and right-clicks turned off
  s.own, s.mended = nil, nil -- until beta6: a number beside the fixed ones
  for key, proc in pairs(s.procs) do s.procs[key] = cleanProc(proc) end
  local sizes = {}
  for i = 1, DB.GROUPS do sizes[i] = oneOf(s.groupSizes[i], DB.GROUP_SIZES, nil) end
  s.groupSizes = sizes
  return s
end

-- Before there was more than one class, its settings lay among the others. They were all a mage's.
local function moveOld(s)
  if type(s.classes) == "table" then return end
  local old = {}
  for _, key in ipairs(CLASS) do old[key], s[key] = s[key], nil end
  s.classes = { MAGE = old }
end

-- Of one profile. account: see Core/NamedList.lua.
function DB.CleanLook(s, account)
  if s.look == "ring" then s.look = "circle" end -- its name until beta5
  s.look = oneOf(s.look, DB.LOOKS, DB.LOOKS[1])
  if s.theme == "light" then s.theme = "arcane" end -- it was there until beta16
  if not ns.Themes.Has(s.theme, account) then s.theme = ns.Themes.order[1] end
  s.scale = number(s.scale, 1) -- of everything
  if s.scale * 100 < DB.PERCENT[1] or s.scale * 100 > DB.PERCENT[2] then s.scale = 1 end
  s.angle = number(s.angle, 200) -- where the minimap icon is
  s.locked = s.locked == true -- it cannot be moved
  s.swap = s.swap == true -- the class's own button on the other side
  s.x, s.y = number(s.x, 0), number(s.y, -180)
  -- Once moved, in Free.
  for _, part in ipairs({ "side", "small", "hold", "count", "totem" }) do
    for _, key in ipairs({ part .. "X", part .. "Y" }) do s[key] = number(s[key], nil) end
  end
  -- In Free: the class's own button as a row, the small ones as a column, and food and the like after the rest.
  for _, key in ipairs({ "sideRow", "column", "restFirst" }) do s[key] = s[key] == true end
  s.procX, s.procY = number(s.procX, 0), number(s.procY, 190) -- the middle of the first group of procs
  s.group2X, s.group2Y = number(s.group2X, 0), number(s.group2Y, 60)
  s.group3X, s.group3Y = number(s.group3X, 240), number(s.group3Y, 60)
  s.dots = oneOf(s.dots, DB.DOTS, DB.DOTS[1])
  s.dotsX, s.dotsY = number(s.dotsX, 230), number(s.dotsY, -40) -- beside the character
  s.arcsX, s.arcsY = number(s.arcsX, 0), number(s.arcsY, 0) -- round the character
  s.hide = asTable(s.hide) -- buttons the player has turned off
  return s
end

function DB.Clean(saved)
  local s = asTable(saved)
  moveOld(s)
  for token, class in pairs(s.classes) do s.classes[token] = cleanClass(class) end
  s.amount = amount(s.amount, 20) -- for everything without an amount of its own
  ns.Themes.own.Clean(s) -- before the profiles, which use them
  ns.Profiles.Clean(s)
  return DB.CleanLook(s, s)
end

-- picks: the ranks of a set to carry, and "best". choice: the kind of a buff, such as armor = "ice".
-- called: the pet that was called last, which may be another than the one picked. profile: the id of the one in use.
local function cleanChar(saved)
  local s = asTable(saved)
  s.picks, s.choice, s.called = asTable(s.picks), asTable(s.choice), asTable(s.called)
  for key, picks in pairs(s.picks) do
    if type(picks) ~= "table" then s.picks[key] = nil end
  end
  s.armor = nil -- from the first version
  return s
end

-- Until beta5 all the small buttons were hidden at once, and only in the ring.
local function hideEach()
  if DB.ui.hide.quick and DB.ui.look == "circle" and ns.Class then
    for _, list in ipairs({ ns.Class.needs, ns.Class.combos or {} }) do
      for _, thing in ipairs(list) do
        if thing.use then DB.class.hidden[thing.key] = true end
      end
    end
  end
  DB.ui.hide.quick = nil
end

-- After the class is known.
function DB.Load()
  _G.PressPlayDB, _G.PressPlayCharDB = DB.Clean(_G.PressPlayDB), cleanChar(_G.PressPlayCharDB)
  DB.account, DB.char = _G.PressPlayDB, _G.PressPlayCharDB
  ns.Profiles.Use(DB.char.profile)
  local token = ns.Classes.token
  DB.account.classes[token] = cleanClass(DB.account.classes[token])
  DB.class = DB.account.classes[token]
  hideEach()
end

-- Everything as it was from the start, for this character, its class and its profile. Other classes and profiles
-- keep what they have.
function DB.Reset()
  ns.Profiles.Reset()
  DB.account.classes[ns.Classes.token], DB.account.amount = nil, nil
  _G.PressPlayCharDB = { profile = DB.char.profile }
  DB.Load()
end

-- Has the player no wish for this need? One with offAtFirst is off until it is turned on. Only what is not as from the
-- start is saved.
function DB.IsOff(need)
  local saved = DB.class.off[need.key]
  if saved == nil then return need.offAtFirst == true end
  return saved
end

-- On when it was off, and off when it was on.
function DB.Turn(need)
  local off = not DB.IsOff(need)
  if off == (need.offAtFirst == true) then off = nil end
  DB.class.off[need.key] = off
end

-- How many the player wants of one thing, such as "water".
function DB.Amount(key)
  return amount(DB.class.amounts[key], DB.account.amount)
end

-- At how many it is time to make more of it.
function DB.Low(key)
  return amount(DB.class.low[key], DB.LOW)
end

-- The choices for one proc or reminder: off, size, groups (nil for where it is from the start), noName, noTime and
-- noCount for what not to show, and sound, nil for none. at: how many there are when a
-- counted one sounds, nil for the most. always: a reminder also outside combat. gauge: how a
-- shield is shown, nil for the ring.
function DB.Proc(key)
  local all = DB.class.procs
  all[key] = all[key] or cleanProc()
  return all[key]
end

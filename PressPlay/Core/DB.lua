local _, ns = ...

-- Saved settings. The files can be edited by hand, so every value is checked when it is loaded.
--   DB.ui     for the whole account: how it looks and where it is
--   DB.class  for all characters of one class: what to keep ready, and how. Two classes may both have
--             an "armor", so they never share these
--   DB.char   for one character: what it has picked among the spells it knows
local DB = {}
ns.DB = DB

DB.LOOKS = { "ring", "bar", "free" }
DB.AMOUNTS = { 20, 40, 60 }
DB.OWN, DB.MOST = 100, 1000 -- an amount of your own, until the player types another
DB.SCALES = { 0.8, 1, 1.25 }
DB.SOUNDS = { "soft", "clear" } -- the files in Media

local function oneOf(value, list, default)
  return tContains(list, value) and value or default
end

local function number(v, default)
  if type(v) == "number" and v == v and v > -10000 and v < 10000 then return v end
  return default
end

-- The player can also type an amount, so any whole number will do.
local function amount(v, default)
  if type(v) == "number" and v >= 1 and v <= DB.MOST and v % 1 == 0 then return v end
  return default
end

local function asTable(v) return type(v) == "table" and v or {} end

-- off: what not to keep ready. amounts: how many to carry of each thing. own: the last number the
-- player typed for it. weakest: the sets, such as mana gems, where the weakest one is used first.
-- procs: the choices for each proc, see DB.Proc. hidden: the small buttons not to show.
local CLASS = { "off", "amounts", "own", "weakest", "procs", "hidden" }

-- Until beta5 the amount of your own began at 400, and was saved though nobody had typed it. Forgets it once,
-- but not where it is the amount in use.
local function forget400(s)
  if s.mended == 6 then return end
  s.mended = 6
  for key, n in pairs(s.own) do
    if n == 400 and s.amounts[key] ~= 400 then s.own[key] = nil end
  end
end

local function cleanProc(saved)
  local p = asTable(saved)
  for _, key in ipairs({ "off", "noName", "noTime", "noCount" }) do p[key] = p[key] == true or nil end
  p.size = oneOf(p.size, DB.SCALES, 1)
  p.sound = oneOf(p.sound, DB.SOUNDS, nil)
  return p
end

local function cleanClass(saved)
  local s = asTable(saved)
  for _, key in ipairs(CLASS) do s[key] = asTable(s[key]) end
  s.alone, s.noRight = nil, nil -- until beta5: buffs not for the group, and right-clicks turned off
  forget400(s)
  for key, proc in pairs(s.procs) do s.procs[key] = cleanProc(proc) end
  return s
end

-- Before there was more than one class, its settings lay among the others. They were all a mage's.
local function moveOld(s)
  if type(s.classes) == "table" then return end
  local old = {}
  for _, key in ipairs(CLASS) do old[key], s[key] = s[key], nil end
  s.classes = { MAGE = old }
end

function DB.Clean(saved)
  local s = asTable(saved)
  moveOld(s)
  for token, class in pairs(s.classes) do s.classes[token] = cleanClass(class) end
  s.look = oneOf(s.look, DB.LOOKS, DB.LOOKS[1])
  s.theme = oneOf(s.theme, ns.Themes.order, ns.Themes.order[1])
  s.amount = amount(s.amount, 20) -- for everything without an amount of its own
  s.scale = oneOf(s.scale, DB.SCALES, 1)
  s.angle = number(s.angle, 200) -- where the minimap icon is
  s.locked = s.locked == true -- it cannot be moved
  s.swap = s.swap == true -- the class's own button on the other side
  s.x, s.y = number(s.x, 0), number(s.y, -180)
  for _, key in ipairs({ "sideX", "sideY", "smallX", "smallY" }) do s[key] = number(s[key], nil) end -- once moved, in Free
  -- In Free: the class's own button as a row, the small ones as a column, and food and the like after the rest.
  for _, key in ipairs({ "sideRow", "column", "restFirst" }) do s[key] = s[key] == true end
  s.procX, s.procY = number(s.procX, 0), number(s.procY, 190) -- the middle of the row of procs
  s.hide = asTable(s.hide) -- buttons the player has turned off
  return s
end

-- picks: the ranks of a set to carry, and "best". choice: the kind of a buff, such as armor = "ice".
local function cleanChar(saved)
  local s = asTable(saved)
  s.picks, s.choice = asTable(s.picks), asTable(s.choice)
  for key, picks in pairs(s.picks) do
    if type(picks) ~= "table" then s.picks[key] = nil end
  end
  s.armor = nil -- from the first version
  return s
end

-- Until beta5 all the small buttons were hidden at once, and only in the ring.
local function hideEach()
  if DB.ui.hide.quick and DB.ui.look == "ring" and ns.Class then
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
  DB.ui, DB.char = _G.PressPlayDB, _G.PressPlayCharDB
  local token = ns.Classes.token
  DB.ui.classes[token] = cleanClass(DB.ui.classes[token])
  DB.class = DB.ui.classes[token]
  hideEach()
end

-- Everything as it was from the start, for this character and its class. Other classes keep what they have.
function DB.Reset()
  local classes = DB.ui.classes
  classes[ns.Classes.token] = nil
  _G.PressPlayDB, _G.PressPlayCharDB = { classes = classes }, {}
  DB.Load()
end

-- How many the player wants of one thing, such as "water".
function DB.Amount(key)
  return amount(DB.class.amounts[key], DB.ui.amount)
end

-- The choices for one proc: off, size, noName, noTime and noCount for what not to show, and sound, nil for none.
function DB.Proc(key)
  local all = DB.class.procs
  all[key] = all[key] or cleanProc()
  return all[key]
end

function DB.IsPreset(n) return tContains(DB.AMOUNTS, n) end

-- The number on the player's own button. It stays there while another button is in use.
function DB.Own(key)
  local now = DB.Amount(key)
  return not DB.IsPreset(now) and now or amount(DB.class.own[key], DB.OWN)
end

function DB.SetAmount(key, n)
  local mine = DB.IsPreset(n) and DB.Own(key) or n
  DB.class.own[key] = mine ~= DB.OWN and mine or nil
  DB.class.amounts[key] = n
end

-- class: WARRIOR
-- A small game: a warrior of each level, in every look, who walks, fights, changes stance, shouts and dies. Here the game's own
-- functions are pretended and not ours, the events come as in the game, and in a fight it hides what it hides there.
-- After each step what the addon shows is compared with how it is.
local B, Q, DB, class, S, D = ns.BigButton, ns.SmallButtons, ns.DB, ns.Class, ns.Signals, ns.Dots
for name, fn in pairs(untouched) do ns.Game[name] = fn end
local seed = 11
local function rnd(n) seed = (seed * 16807) % 2147483647 return seed % n + 1 end
local function pick(list) return list[rnd(#list)] end

-- At which level each is learned, what it costs and in which stance it works (Wowhead, Forever).
local LEVELS = { [6673] = 1, [5242] = 12, [6192] = 22, [11549] = 32, [11550] = 42, [11551] = 52, [25289] = 60, [2457] = 1, [71] = 10, [2458] = 30,
  [7384] = 12, [7887] = 28, [11584] = 44, [11585] = 60, [6572] = 14, [6574] = 24, [7379] = 34, [11600] = 44, [11601] = 54, [25288] = 60,
  [5308] = 24, [20658] = 32, [20660] = 40, [20661] = 48, [20662] = 56, [402927] = 20, [772] = 4, [7386] = 10, [1160] = 14, [6343] = 6,
  [2565] = 16, [871] = 28, [20230] = 20, [1719] = 50, [676] = 18, [5246] = 22 }
local OPENS = { overpower = { rage = 5, [2457] = true }, revenge = { rage = 5, [71] = true }, execute = { rage = 15, [2457] = true, [2458] = true },
  victory = { rage = 0, [2457] = true, [71] = true, [2458] = true } }
local STANCES, keyOf = { 2457, 71, 2458 }, {}
for _, item in ipairs(class.openings) do for _, id in ipairs(item.press) do keyOf[id] = item.key end end

local now, level, rage, form, fighting, locked, shout, open, cools, vague = 1000, 1, 0, 2457, false, false, nil, {}, {}, false
local function can(id) return LEVELS[id] ~= nil and LEVELS[id] <= level end
local function best(list) local top for _, id in ipairs(list) do if can(id) then top = id end end return top end
local hide = function(v) if fighting then return secretwrap(v) end return v end
GetTime = function() return now end
InCombatLockdown = function() return locked end
C_Secrets.ShouldAurasBeSecret = function() return fighting end
C_SpellBook.IsSpellKnown = can IsPlayerSpell = can
C_UnitAuras.GetPlayerAuraBySpellID = function(id)
  if not shout or shout.id ~= id then return end
  if fighting then return end -- hidden: as if it was not there
  return { spellId = id, expirationTime = shout.ends, duration = 180, sourceUnit = shout.mine and "player" or "party1", applications = 0, charges = 0 }
end
GetShapeshiftForm = function() local n = tIndexOf(STANCES, form) return vague and secretwrap(n) or n end
GetShapeshiftFormInfo = function(n) return 1, true, true, STANCES[n] end
local function usable(id)
  local o = OPENS[keyOf[id]]
  if o then return open[keyOf[id]] == true and o[form] == true and rage >= o.rage, o[form] == true and rage < o.rage end
  if tContains(class.needs[1].spells, id) then return rage >= 10, rage < 10 end
  return true, false
end
C_Spell.IsSpellUsable = function(id) local a, b = usable(id) return hide(a), hide(b) end
-- Whether it can be cast, the game does tell in a fight: this is what the icons of its own bars show too.
C_Spell.IsSpellUsable = usable
C_Spell.GetSpellCooldown = function(id)
  local ends = cools[keyOf[id] or id] or 0
  return { isActive = ends > now, isOnGCD = false, startTime = hide(ends - 5), duration = hide(5) }
end
GetSpellBaseCooldown = function() return 5000, 0 end

local target
local Exists, Attack, Dead = UnitExists, UnitCanAttack, UnitIsDead
UnitExists = function(u) if u == "target" then return target ~= nil end return Exists(u) end
UnitCanAttack = function(a, u) if u == "target" then return target == "foe" end return Attack(a, u) end
UnitIsDead = function(u) if u == "target" then return target == "dead" end return Dead(u) end

-- Time, and what waits for it.
local waits = {}
local function wait(left, fn, again) local t = { at = now + left, fn = fn, again = again } t.Cancel = function() t.off = true end t.IsCancelled = function() return t.off == true end waits[#waits + 1] = t return t end
C_Timer.After = function(left, fn) wait(left, fn) end
C_Timer.NewTimer = function(left, fn) return wait(left, fn) end
C_Timer.NewTicker = function(every, fn) return wait(every, fn, every) end
local function pass(seconds)
  local stop = now + seconds
  while true do
    local first
    for i = #waits, 1, -1 do local t = waits[i] if t.off then table.remove(waits, i) elseif t.at <= stop and (not first or t.at < first.at) then first = t end end
    if not first then break end
    now = math.max(now, first.at)
    if first.again then first.at = first.at + first.again else first.off = true end
    first.fn(first)
  end
  now = stop
end
-- Only our own frames hear it: those of the game itself are not what is tried here.
local main, Create = nil, CreateFrame
CreateFrame = function(...) main = Create(...) return main end loadstring(mainFile)("PressPlay", ns) CreateFrame = Create
main:GetScript("OnEvent")(main, "PLAYER_LOGIN") pass(1)
local function event(name, ...)
  for _, f in ipairs({ main, S.watch, D.watch }) do if f:IsEventRegistered(name) then f:GetScript("OnEvent")(f, name, ...) end end
end

-- In a fight the game forbids changing a button that casts. Here that is an error of ours.
local broken = 0
local function guard(b)
  for _, what in ipairs({ "SetAttribute", "Show", "Hide", "SetPoint", "ClearAllPoints", "SetShown" }) do
    local real = b[what]
    b[what] = function(...) if locked then broken = broken + 1 seenBreak = seenBreak or what .. " of " .. tostring(b:GetName() or b.need and b.need.key) end return real(...) end
  end
end

local atStart, levelStart -- the best shout, and the level, when the fight began: what is learned in it comes after it
local things = {}
function things.rage() rage = math.min(100, rage + rnd(25)) event("SPELL_UPDATE_USABLE") end
function things.calm() rage = math.max(0, rage - rnd(30)) event("SPELL_UPDATE_USABLE") end
function things.time() pass(rnd(20)) end
function things.long() pass(60 + rnd(60)) end
function things.stance()
  local to = pick(STANCES)
  local b for _, c in ipairs(Q.column) do if c.need.spells[1] == to then b = c end end
  if not can(to) or fighting and LEVELS[to] > levelStart then return end -- a button for what is learned in a fight comes after it
  check("the button of the stance", b:GetAttribute("spell1"), to)
  form = to rage = math.min(rage, 25) event("UPDATE_SHAPESHIFT_FORM") event("SPELL_UPDATE_USABLE")
end
function things.press()
  local spell = armed()
  if not spell or rage < 10 then return end
  rage = rage - 10 shout = { id = spell, ends = now + 180, mine = true }
  event("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", spell) event("UNIT_AURA", "player", {}) event("SPELL_UPDATE_USABLE")
end
function things.friend() -- another warrior shouts between the fights
  if fighting then return end
  shout = { id = best(class.needs[1].spells), ends = now + 180, mine = false } event("UNIT_AURA", "player", {})
end
function things.target() target = pick({ "foe", "foe", "friend", "dead", false }) or nil event("PLAYER_TARGET_CHANGED") end
function things.opening()
  local key = pick({ "overpower", "revenge", "execute", "victory" })
  open[key] = not open[key] event("SPELL_UPDATE_USABLE")
end
function things.use() local key = pick({ "overpower", "revenge", "execute", "victory" }) if S.lit then return end cools[key] = now + 5 event("SPELL_UPDATE_COOLDOWN") wait(5, function() event("SPELL_UPDATE_COOLDOWN") end) end
function things.fight()
  if fighting then return end
  -- As in the game: the event comes first, and then the buttons are locked.
  event("PLAYER_REGEN_DISABLED") fighting, locked = true, true
end
function things.peace()
  if not fighting then return end
  fighting, locked = false, false event("PLAYER_REGEN_ENABLED") event("UNIT_AURA", "player", {})
end
function things.death() if not fighting then return end shout, rage = nil, 0 open = {} things.peace() end
function things.up() -- a new level in the middle of it
  if level < 60 then level = level + 1 event("SPELLS_CHANGED") event("SPELL_UPDATE_USABLE") end
end
function things.dim() vague = not vague event("UPDATE_SHAPESHIFT_FORM") if not vague then event("UPDATE_SHAPESHIFT_FORM") end end
local names = {} for name in pairs(things) do if name ~= "up" then names[#names + 1] = name end end table.sort(names)

local steps, faults, said = 0, 0, {}
local function fault(what, got, want)
  if got == want then return end
  faults = faults + 1
  if not said[what] and #failed < 12 then said[what] = true failed[#failed + 1] = ("%s (level %d, %s, fight %s): got %s, want %s"):format(what, level, DB.ui.look, tostring(fighting), tostring(got), tostring(want)) end
end
local function look()
  pass(0)
  steps = steps + 1
  local f = B.look.frame
  local spell = best(class.needs[1].spells)
  local left = shout and shout.ends - now or 0
  if shout and left <= 0 then shout = nil if not fighting then event("UNIT_AURA", "player", {}) pass(0) end end
  local bar = DB.ui.look == "bar"
  local words = (bar and f.Action.Over or f.Note):GetText() or ""
  if fighting then
    fault("fight: the shout is on the button", armed(), atStart)
    fault("fight: it is seen", B.holder:GetAlpha(), 1)
    if left > 11 then fault("fight: on", words, "Is on") elseif left < 9 then fault("fight: asks again", words ~= "Is on" and words ~= "", true) end
  elseif left > 31 or left > 0 and shout and not shout.mine then fault("peace: nothing to do before a sixth is left", armed(), nil)
  elseif left <= 0 and rage < 10 then fault("peace: no rage", words, bar and "No rage" or "Needs rage")
  elseif left <= 0 then fault("peace: the shout", armed(), spell) fault("peace: the words", words, bar and "Next" or "Press to cast") end
  if not vague then for _, b in ipairs(Q.column) do if can(b.need.spells[1]) then fault("ring of " .. b.need.key, b.mark ~= nil, b.need.spells[1] == form) end end end
  if D.place and D.place:IsShown() then
    local pages = 0 for _ in pairs(D.pages) do pages = pages + 1 end
    fault("one set of dots, for every stance", pages, 1) fault("dots with an enemy, target " .. tostring(target), D.pages.none:GetAlpha(), target == "foe" and 1 or 0)
  end
  for _, item in ipairs(class.openings) do
    local icon = S.Look(item, 1)
    local id = best(item.press)
    local since = fighting and LEVELS[item.press[1]] > levelStart -- learned in this fight
    local want = id ~= nil and (usable(id)) and (cools[item.key] or 0) <= now
    if (icon or id) and not since then fault(item.key .. " is lit", icon ~= nil and icon:IsShown(), want) end
  end
end
local function play(times, list) for _ = 1, times do local name = pick(list) if name == "fight" and not fighting then atStart, levelStart = best(class.needs[1].spells), level end local ok, err = pcall(things[name]) if not ok then fault("error in " .. name .. ": " .. tostring(err), true, false) end look() end end

local function begin(at, look)
  things.peace() level, rage, form, shout, open, cools, vague, target = at, 0, 2457, nil, {}, {}, false, nil
  DB.ui.look = look B.Dress() event("SPELLS_CHANGED") event("UPDATE_SHAPESHIFT_FORM") event("PLAYER_TARGET_CHANGED") pass(1)
end
B.Dress()
guard(B.action) for _, b in ipairs(Q.column) do guard(b) end for _, b in ipairs(ns.Keys.list) do guard(b) end
-- Learned in a fight: the icons are made when it is over, once.
begin(11, "circle") local made, Make = 0, ns.Alerts.Refresh ns.Alerts.Refresh = function() made = made + 1 Make() end
things.fight() level = 12 event("SPELLS_CHANGED") check("learned in a fight: not yet", made, 0) things.peace() pass(1) check("but after it", made, 1)
things.fight() things.peace() pass(1) check("and only once", made, 1) ns.Alerts.Refresh = Make
for at = 1, 60 do for _, look in ipairs(DB.LOOKS) do DB.ui.dots = at % 2 == 0 and "icons" or "bars" begin(at, look) play(45, names) end end
things.peace()
-- From level 1 to 60 in one go, without a /reload.
local all = { "up", "up" } for _, name in ipairs(names) do all[#all + 1] = name end
for _, look in ipairs(DB.LOOKS) do begin(1, look) for _ = 1, 1200 do play(1, all) end check(look .. ": played up to the top", level, 60) end
things.peace()
-- The game hides everything there is to ask about, in and out of a fight: nothing breaks, and the button still has the shout.
begin(40, "bar") local Usable, Form, Cool = C_Spell.IsSpellUsable, GetShapeshiftForm, C_Spell.GetSpellCooldown
C_Spell.IsSpellUsable = function(id) return secretwrap(true), secretwrap(false) end GetShapeshiftForm = function() return secretwrap(1) end
C_Spell.GetSpellCooldown = function() return { isActive = secretwrap(true), isOnGCD = secretwrap(false), startTime = secretwrap(1), duration = secretwrap(1) } end
local fine, err = pcall(function() event("SPELL_UPDATE_USABLE") event("UPDATE_SHAPESHIFT_FORM") pass(1) things.fight() event("SPELL_UPDATE_USABLE") event("SPELL_UPDATE_COOLDOWN") event("UPDATE_SHAPESHIFT_FORM") event("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", secretwrap(6673)) pass(200) end)
check("all is hidden: nothing breaks", fine or err, true) check("all is hidden: the shout is there", armed(), best(class.needs[1].spells))
check("all is hidden: no opening is lit", S.Look(class.openings[3], 1):IsShown(), false) things.peace() pass(1)
C_Spell.IsSpellUsable, GetShapeshiftForm, C_Spell.GetSpellCooldown = Usable, Form, Cool
-- A /reload in the middle of a fight: nothing is touched until it is over, and then all is there.
begin(40, "circle") rage = 50 B.look, fighting, locked = nil, true, true
fine, err = pcall(function() main:GetScript("OnEvent")(main, "PLAYER_LOGIN") event("PLAYER_ENTERING_WORLD") event("UPDATE_SHAPESHIFT_FORM") event("SPELL_UPDATE_USABLE") event("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 11549) event("SPELLS_CHANGED") pass(5) end)
check("a reload in a fight: nothing breaks", fine or err, true) things.peace() pass(1)
check("a reload in a fight: all is there after it", armed(), best(class.needs[1].spells)) check("and seen", B.look.frame:IsVisible(), true)
check("everything shown was right", faults, 0)
check("nothing that is locked was touched in a fight", tostring(broken) .. tostring(seenBreak or ""), "0")
note = " | " .. steps .. " steps"
report()

-- class: DRUID
-- A small game: a druid of each level, in every look, who changes form, fights, heals, and gets a new level. The game's own functions
-- are pretended and not ours, and in a fight it hides what it hides there. After each step what is shown is compared with how it is.
local B, Q, DB, class, D = ns.BigButton, ns.SmallButtons, ns.DB, ns.Class, ns.Dots
for name, fn in pairs(untouched) do ns.Game[name] = fn end
ns.Game.Members = function() return {} end -- alone: the pretend party of the simulator would want Mark too
local seed = 5
local function rnd(n) seed = (seed * 16807) % 2147483647 return seed % n + 1 end
local function pick(list) return list[rnd(#list)] end
-- At which level each is learned (Wowhead, Forever).
local LEVELS = { [1126] = 1, [5232] = 10, [6756] = 20, [5234] = 30, [8907] = 40, [9884] = 50, [9885] = 60, [467] = 6, [782] = 14, [1075] = 24, [8914] = 34,
  [9756] = 44, [9910] = 54, [5487] = 10, [9634] = 40, [768] = 20, [783] = 30, [1066] = 16, [24858] = 40, [8921] = 4, [5570] = 20, [1822] = 24, [1079] = 20,
  [1328617] = 25, [99] = 10, [770] = 18, [774] = 4, [8936] = 12, [339] = 8, [2637] = 18, [5211] = 14, [16864] = 20, [22812] = 44, [22842] = 36, [5217] = 24, [29166] = 40 }
local KEY = { [0] = "none", [5487] = "bear", [9634] = "bear", [768] = "cat", [783] = "travel", [1066] = "aquatic", [24858] = "moonkin" }
local now, level, form, fighting, on, target, vague, lastForm = 1000, 1, 0, false, {}, nil, false, 0
local function can(id) return LEVELS[id] ~= nil and LEVELS[id] <= level end
local function best(list) local top for _, id in ipairs(list) do if can(id) then top = id end end return top end
local function hide(v) if fighting then return secretwrap(v) end return v end
GetTime = function() return now end InCombatLockdown = function() return fighting end C_Secrets.ShouldAurasBeSecret = function() return fighting end
C_SpellBook.IsSpellKnown = can IsPlayerSpell = can
C_UnitAuras.GetPlayerAuraBySpellID = function(id) if fighting or not on[id] or on[id] <= now then return end return { spellId = id, expirationTime = on[id], duration = 600, sourceUnit = "player", applications = 0, charges = 0 } end
-- The bar of forms has one place for each that is learned, and the better bear stands in place of the first.
local function bar() local list = {} for _, id in ipairs({ can(9634) and 9634 or 5487, 1066, 768, 783, 24858 }) do if can(id) then list[#list + 1] = id end end return list end
GetShapeshiftForm = function() local n = tIndexOf(bar(), form) or 0 return vague and secretwrap(n) or n end
GetShapeshiftFormInfo = function(n) return 1, true, true, bar()[n] end
local Exists, Attack, Assist, Plays, Dead = UnitExists, UnitCanAttack, UnitCanAssist, UnitPlayerControlled, UnitIsDead
UnitExists = function(u) if u == "target" then return target ~= nil end return Exists(u) end
UnitCanAttack = function(a, u) if u == "target" then return target == "foe" end return Attack(a, u) end
UnitCanAssist = function(a, u) if u == "target" then return target ~= "foe" end return Assist(a, u) end
UnitPlayerControlled = function(u) if u == "target" then return target == "friend" end return Plays(u) end
UnitIsDead = function(u) if u == "target" then return hide(false) end return Dead(u) end
local waits = {}
local function wait(left, fn, again) local t = { at = now + left, fn = fn, again = again } t.Cancel = function() t.off = true end t.IsCancelled = function() return t.off == true end waits[#waits + 1] = t return t end
C_Timer.After = function(left, fn) wait(left, fn) end C_Timer.NewTimer = function(left, fn) return wait(left, fn) end C_Timer.NewTicker = function(every, fn) return wait(every, fn, every) end
local function pass(seconds)
  local stop = now + seconds
  while true do
    local first
    for i = #waits, 1, -1 do local t = waits[i] if t.off then table.remove(waits, i) elseif t.at <= stop and (not first or t.at < first.at) then first = t end end
    if not first then break end
    now = math.max(now, first.at) if first.again then first.at = first.at + first.again else first.off = true end first.fn(first)
  end
  now = stop
end
local main, Create = nil, CreateFrame
CreateFrame = function(...) main = Create(...) return main end loadstring(mainFile)("PressPlay", ns) CreateFrame = Create
main:GetScript("OnEvent")(main, "PLAYER_LOGIN") pass(1)
local function event(name, ...) for _, f in ipairs({ main, D.watch }) do if f:IsEventRegistered(name) then f:GetScript("OnEvent")(f, name, ...) end end end
-- What the game forbids in a fight is an error of ours.
local broken, which = 0, nil
local function guard(b)
  for _, what in ipairs({ "SetAttribute", "Show", "Hide", "SetPoint", "ClearAllPoints", "SetShown" }) do
    local real = b[what] b[what] = function(...) if fighting then broken = broken + 1 which = which or what .. " of " .. tostring(b:GetName() or b.need and b.need.key) end return real(...) end
  end
end
local levelStart
local things = {}
function things.time() pass(rnd(30)) end
function things.long() pass(200 + rnd(300)) end
function things.change()
  local list = { 0 } for _, id in ipairs(bar()) do if not fighting or LEVELS[id] <= levelStart then list[#list + 1] = id end end
  form = pick(list) event("UPDATE_SHAPESHIFT_FORM")
end
function things.press()
  local spell = armed() if not spell or fighting or form ~= 0 then return end
  on[spell] = now + (tContains(class.needs[1].spells, spell) and 3600 or 600)
  event("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", spell) event("UNIT_AURA", "player", {})
end
function things.target() target = pick({ "foe", "friend", "guard", false }) or nil event("PLAYER_TARGET_CHANGED") end
function things.turns() if target then target = target == "foe" and "friend" or "foe" event("UNIT_FACTION", "target") end end -- a duel begins or ends
function things.fight() if fighting then return end levelStart = level event("PLAYER_REGEN_DISABLED") fighting = true end
function things.peace() if not fighting then return end fighting = false event("PLAYER_REGEN_ENABLED") event("UNIT_AURA", "player", {}) end
function things.dim() vague = not vague event("UPDATE_SHAPESHIFT_FORM") end
local names = {} for name in pairs(things) do names[#names + 1] = name end table.sort(names)
function things.up() if level < 60 then level = level + 1 event("SPELLS_CHANGED") end end
local steps, faults, said = 0, 0, {}
local function fault(what, got, want)
  if got == want then return end
  faults = faults + 1
  if not said[what] and #failed < 12 then said[what] = true failed[#failed + 1] = ("%s (level %d, %s, form %s, fight %s): got %s, want %s"):format(what, level, DB.ui.look, KEY[form], tostring(fighting), tostring(got), tostring(want)) end
end
local function left(need) local most = 0 for _, id in ipairs(need.spells) do most = math.max(most, (on[id] or 0) - now) end return most end
local function look()
  pass(0) steps = steps + 1
  for id, ends in pairs(on) do if ends <= now and not fighting then on[id] = nil event("UNIT_AURA", "player", {}) pass(0) end end
  if not vague then lastForm = form end
  local known = KEY[lastForm]
  local mark, thorns = class.needs[1], class.needs[2]
  if not fighting then
    local first = left(mark) <= 0 and mark or best(thorns.spells) and left(thorns) <= 0 and thorns or nil
    if known ~= "none" then
      local states, following = ns.Needs.Read(class.needs)
      fault("a form: nothing is asked for", following == nil or following.calm == true, true)
      fault("a form: it is told", B.label, first and first.name or "Ready")
    elseif first then fault("the next thing", armed(), best(first.spells))
    elseif left(mark) > 301 and (left(thorns) > 101 or not best(thorns.spells)) then fault("nothing to do", armed(), nil) end
  else fault("a fight: the big button rests", armed(), nil) end
  for _, b in ipairs(Q.column) do if can(b.need.spells[1]) and not vague then fault("ring of " .. b.need.key, b.mark ~= nil, known == b.need.key) end end
  if D.place and D.place:IsShown() then
    local set = (known == "cat" or known == "bear") and known or "none"
    local want = target == "foe" and set or target == "friend" and set == "none" and "friend" or "nothing"
    for key, page in pairs(D.pages) do fault("dots of " .. key .. ", target " .. tostring(target), page:GetAlpha() > 0, key == want) end
  end
end
local function play(times, list) for _ = 1, times do local name = pick(list) local ok, err = pcall(things[name]) if not ok then fault("error in " .. name .. ": " .. tostring(err), true, false) end look() end end
local function begin(at, style)
  things.peace() lastForm = 0 level, form, on, target, vague = at, 0, {}, nil, false
  DB.ui.look = style B.Dress() event("SPELLS_CHANGED") event("UPDATE_SHAPESHIFT_FORM") event("PLAYER_TARGET_CHANGED") pass(1)
end
B.Dress() guard(B.action) for _, b in ipairs(Q.column) do guard(b) end for _, b in ipairs(ns.Keys.list) do guard(b) end
for at = 1, 60 do for _, style in ipairs(DB.LOOKS) do DB.ui.dots = at % 2 == 0 and "icons" or "bars" begin(at, style) play(45, names) end end
local all = { "up", "up" } for _, name in ipairs(names) do all[#all + 1] = name end
for _, style in ipairs(DB.LOOKS) do begin(1, style) for _ = 1, 1200 do play(1, all) end check(style .. ": played up to the top", level, 60) end
-- The game hides all there is to ask about.
begin(40, "circle") form = 768 event("UPDATE_SHAPESHIFT_FORM") target = "foe" event("PLAYER_TARGET_CHANGED") things.fight()
local A, H = UnitCanAttack, UnitCanAssist UnitCanAttack = function() return secretwrap(true) end UnitCanAssist = function() return secretwrap(true) end vague = true
local fine, err = pcall(function() for _, e in ipairs({ "UPDATE_SHAPESHIFT_FORM", "PLAYER_TARGET_CHANGED" }) do event(e) end event("UNIT_HEALTH", "target") pass(5) end)
check("all is hidden: nothing breaks", fine or err, true) check("all is hidden: still as a cat", D.pages.cat:GetAlpha(), 1) UnitCanAttack, UnitCanAssist, vague = A, H, false things.peace() pass(1)
-- A /reload in the middle of a fight.
begin(40, "circle") B.look, fighting = nil, true
fine, err = pcall(function() main:GetScript("OnEvent")(main, "PLAYER_LOGIN") event("PLAYER_ENTERING_WORLD") event("UPDATE_SHAPESHIFT_FORM") event("SPELLS_CHANGED") pass(5) end)
check("a reload in a fight: nothing breaks", fine or err, true) things.peace() pass(1) check("a reload in a fight: all is there after it", armed(), 8907)
check("everything shown was right", faults, 0) check("nothing that is locked was touched in a fight", tostring(broken) .. tostring(which or ""), "0")
note = " | " .. steps .. " steps" report()

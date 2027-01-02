-- class: SHAMAN
-- A small game: a shaman of each level and each tree of talents, in every look, who fights, loses charges, changes weapon and gets
-- Maelstrom Weapon. The game's own functions are pretended and not ours, and in a fight it hides what it hides there. After each
-- step what is shown, and each sound, is compared with how it is.
local B, DB, class, D = ns.BigButton, ns.DB, ns.Class, ns.Dots
for name, fn in pairs(untouched) do ns.Game[name] = fn end
ns.Game.Members = function() return {} end
local seed = 11
local function rnd(n) seed = (seed * 16807) % 2147483647 return seed % n + 1 end
local function pick(list) return list[rnd(#list)] end
-- At which level each is learned (Wowhead, Forever), and for a talent in which tree.
local LEVELS = { [403] = 1, [331] = 1, [324] = 8, [325] = 16, [905] = 24, [945] = 32, [8134] = 40, [10431] = 48, [10432] = 56, [8017] = 1, [8018] = 8, [8019] = 16,
  [10399] = 24, [16314] = 34, [16315] = 44, [16316] = 54, [8024] = 10, [8027] = 18, [8030] = 26, [16339] = 36, [16341] = 46, [16342] = 56, [8033] = 20, [8038] = 28,
  [10456] = 38, [16355] = 48, [16356] = 58, [8232] = 30, [8235] = 40, [10486] = 50, [16362] = 60, [8050] = 10, [8052] = 18, [8053] = 28, [10447] = 40, [10448] = 52,
  [29228] = 60, [16164] = 20, [16166] = 40, [408498] = 30, [17364] = 40, [425336] = 50, [408510] = 20, [16188] = 30, [408521] = 40, [1239242] = 50, [1239243] = 60 }
local TREE = { [16164] = "elemental", [16166] = "elemental", [408498] = "enhancement", [17364] = "enhancement", [425336] = "enhancement", [408510] = "restoration",
  [16188] = "restoration", [408521] = "restoration", [1239242] = "restoration", [1239243] = "restoration" }
local shield, weapon = class.needs[1], class.needs[2]
local now, level, tree, fighting, target = 1000, 1, "elemental", false, nil
local shieldOn, held, maelstrom, haste, swift = nil, nil, 0, 1, false -- held: the weapon in the hand, { ends, mark }
local function can(id) return LEVELS[id] ~= nil and LEVELS[id] <= level and (not TREE[id] or TREE[id] == tree) end
local function best(list) local top for _, id in ipairs(list) do if can(id) then top = id end end return top end
local function hide(v) if fighting then return secretwrap(v) end return v end
GetTime = function() return now end InCombatLockdown = function() return fighting end C_Secrets.ShouldAurasBeSecret = function() return fighting end
C_SpellBook.IsSpellKnown = can IsPlayerSpell = can
C_UnitAuras.GetPlayerAuraBySpellID = function(id)
  if fighting then return end
  if id == 408505 and maelstrom > 0 then return { spellId = id, expirationTime = now + 20, duration = 30, sourceUnit = "player", applications = maelstrom, charges = 0 } end
  if shieldOn and shieldOn.id == id then return { spellId = id, expirationTime = shieldOn.ends, duration = 600, sourceUnit = "player", applications = shieldOn.charges, charges = 0 } end
end
GetInventoryItemID = function(_, slot) if slot == 16 and held then return 36 end end
local Instant = C_Item.GetItemInfoInstant C_Item.GetItemInfoInstant = function(id) if id == 36 then return 36, "Weapon", "Mace", "INVTYPE_WEAPON", 1, 2, 4 end return Instant(id) end
GetWeaponEnchantInfo = function() if held and held.ends and held.ends > now then return true, (held.ends - now) * 1000, 0, held.mark end return false end
-- Lightning Bolt, and Healing Wave beside it. Whole milliseconds, as in the game.
local Info = C_Spell.GetSpellInfo
C_Spell.GetSpellInfo = function(id)
  local real = Info(id)
  if real and (id == 403 or id == 331) then real.castTime = swift and 0 or math.floor(1500 * haste * (id == 403 and 1 - 0.2 * maelstrom or 1) + 0.5) end
  return real
end
local heard = 0 PlaySoundFile = function() heard = heard + 1 end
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
local function changed() event("UNIT_AURA", "player", {}) pass(0.2) end -- it looks a moment after the buffs
local function inventory() event("UNIT_INVENTORY_CHANGED", "player") pass(0) end
local counted, expected = 0, 0 -- how many the addon can know of, and how many sounds there should be
local function stacks(n)
  maelstrom = n
  if not can(408498) then return changed() end
  if not swift then local at = DB.Proc("maelstrom").at or 5 if counted < at and n >= at then expected = expected + 1 end counted = n end
  changed()
end
local function again() if can(408498) then stacks(maelstrom) else changed() end end
local things = {}
function things.time() pass(rnd(30)) end
function things.long() pass(100 + rnd(900)) end
function things.press()
  local spell = armed() if not spell or fighting then return end
  if spell == 408510 or tContains(shield.choices[1].spells, spell) then shieldOn = { id = spell, ends = now + 600, charges = 3 }
  else held.ends, held.mark = now + 3600, spell inventory() end
  event("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", spell) changed()
end
things.press2 = things.press
function things.hit() if shieldOn then shieldOn.charges = shieldOn.charges - 1 if shieldOn.charges == 0 then shieldOn = nil end again() end end
function things.swap() held = pick({ {}, { ends = now + 1800, mark = 2628 }, false }) or nil inventory() end -- another weapon, one with an oil, none
function things.target() target = pick({ "foe", "friend", "guard", false }) or nil event("PLAYER_TARGET_CHANGED") end
function things.fight() if fighting then return end event("PLAYER_REGEN_DISABLED") fighting = true pass(0) end
function things.peace() if not fighting then return end fighting = false event("PLAYER_REGEN_ENABLED") again() end
function things.choose() if fighting then return end local need = pick(class.needs) DB.char.choice[need.key] = pick(need.choices).key event("BAG_UPDATE_DELAYED") B.Refresh() end
function things.hurry() haste = pick({ 1, 0.7, 0.9, 1.3 }) again() end
function things.swiftly() if can(16188) then swift = not swift again() end end
function things.storm() if can(408498) then stacks(math.min(5, maelstrom + rnd(2))) end end
things.storm2 = things.storm
function things.bolt() if maelstrom > 0 then stacks(0) end end
function things.at() if not fighting then DB.Proc("maelstrom").at = rnd(5) end end
-- The totems: at which level each rank is learned, what stands by element, and what the player has picked.
local TOTEMS = { [8071] = 4, [8154] = 14, [8155] = 24, [10406] = 34, [10407] = 44, [10408] = 54, [2484] = 6, [5730] = 8, [6390] = 18, [6391] = 28, [6392] = 38, [10427] = 48, [10428] = 58, [8075] = 10, [8160] = 24,
  [8161] = 38, [10442] = 52, [25361] = 60, [8143] = 18, [3599] = 10, [6363] = 20, [6364] = 30, [6365] = 40, [10437] = 50, [10438] = 60, [8190] = 26, [10585] = 36, [10586] = 46, [10587] = 56, [8227] = 28,
  [8249] = 38, [10526] = 48, [16387] = 58, [8181] = 24, [10478] = 38, [10479] = 54, [5394] = 20, [6375] = 30, [6377] = 40, [10462] = 50, [10463] = 60, [5675] = 26, [10495] = 36, [10496] = 46, [10497] = 56,
  [8166] = 22, [8170] = 38, [8184] = 28, [10537] = 42, [10538] = 58, [16190] = 30, [17354] = 38, [17359] = 48, [1325256] = 58, [8512] = 32, [10613] = 42, [10614] = 52, [8835] = 42, [10627] = 56,
  [25359] = 60, [8177] = 30, [10595] = 30, [10600] = 44, [10601] = 60, [15107] = 36, [15111] = 46, [15112] = 56, [6495] = 34, [66842] = 20 }
for id, at in pairs(TOTEMS) do LEVELS[id] = at end for _, id in ipairs({ 16190, 17354, 17359, 1325256 }) do TREE[id] = "restoration" end
local SHORT = { [5730] = 15, [2484] = 45, [8177] = 45, [3599] = 30, [8190] = 20, [16190] = 12 }
local row, stand, chosen, open = ns.TotemRow.row, {}, {}, nil
local function left(slot) local t = stand[slot] return t and t.ends > now and t or nil end
local none, icon -- what the game was asked last: what is hidden cannot be read back from the screen
GetTotemInfo = function(slot) local t = left(slot) icon = t and t.icon or 0 return hide(t ~= nil), hide(t and "x" or ""), hide(t and t.ends - 300 or 0), hide(t and 300 or 0), hide(t and t.icon or 0) end
GetTotemDuration = function(slot) local t = left(slot) return { IsZero = function() none = t == nil return hide(none) end, ends = t and t.ends or 0 } end
for _, b in ipairs(row.Buttons) do b.Timer = { SetDuration = function(_, d) b.given = d.ends end }
  for _, f in ipairs({ b.Standing, b.Empty }) do local real = f.SetAlphaFromBoolean f.SetAlphaFromBoolean = function(self, v, yes, no) f.seen = none and yes or not none and no real(self, v, yes, no) end end
  local real = b.Now.SetTexture b.Now.SetTexture = function(self, v) b.pictured = icon real(self, v) end
end
local function down(element, choice) -- the spell has gone off
  local id = best(choice.spells) stand[element.slot] = { icon = C_Spell.GetSpellTexture(id), ends = now + (SHORT[choice.spells[1]] or 300) } event("PLAYER_TOTEM_UPDATE", element.slot) end
local function first(element) local c = chosen[element.key] if c and best(c.spells) then return c end for _, o in ipairs(element.choices) do if best(o.spells) then return o end end end
function things.totem() local b = pick(row.Buttons) if first(b.element) then secureClick(b, "LeftButton") down(b.element, first(b.element)) end end
function things.list() local b = pick(row.Buttons) if b:IsVisible() then secureClick(b, "RightButton") open = open ~= b and b or nil end end
function things.other()
  if not open then return end
  local free = {} for _, t in ipairs(open.Menu.Tiles) do if t:IsVisible() then free[#free + 1] = t end end
  local b, t = open, pick(free) chosen[b.element.key], open = t.choice, nil secureClick(t, "LeftButton") down(b.element, t.choice)
end
function things.killed() local slot = rnd(4) if stand[slot] then stand[slot] = nil event("PLAYER_TOTEM_UPDATE", slot) end end
function things.recall() stand = {} for slot = 1, 4 do event("PLAYER_TOTEM_UPDATE", slot) end end
things.totem2, things.list2, things.other2 = things.totem, things.list, things.other
local names = {} for name in pairs(things) do names[#names + 1] = name end table.sort(names)
function things.up() if level < 60 and not fighting then level = level + 1 event("SPELLS_CHANGED") again() end end
local steps, faults, said = 0, 0, {}
local function fault(what, got, want)
  if got == want then return end
  faults = faults + 1
  if not said[what] and #failed < 12 then said[what] = true failed[#failed + 1] = ("%s (level %d, %s, %s, fight %s): got %s, want %s"):format(what, level, tree, DB.ui.look, tostring(fighting), tostring(got), tostring(want)) end
end
local function picked(need) for _, c in ipairs(need.choices) do if c.key == DB.char.choice[need.key] and best(c.spells) then return c end end end
local function cast(need) local c = picked(need) for _, other in ipairs(need.choices) do c = c or best(other.spells) and other end return c and best(c.spells) end
local function want()
  local there = shieldOn and shieldOn.ends > now and (not picked(shield) or tContains(picked(shield).spells, shieldOn.id))
  if not there and cast(shield) then return cast(shield) end
  if held and not (held.ends and held.ends > now) then return cast(weapon) end
  if there and (shieldOn.charges <= 1 or shieldOn.ends - now <= 100) then return cast(shield) end
end
local function look()
  steps = steps + 1
  if shieldOn and shieldOn.ends <= now then shieldOn = nil changed() end
  if held and held.ends and held.ends <= now then held.ends = nil inventory() end
  local edge = shieldOn and math.abs(shieldOn.ends - now - 100) < 1 -- the addon looks a moment after it is time
  if fighting then fault("a fight: the big button rests", armed(), nil)
  elseif not edge then
    fault("the next thing", armed(), want())
    if not want() then fault("it says so", B.label, "Ready") end
  end
  fault("sounds at the number picked", heard, expected) heard = expected
  if D.place and D.place:IsShown() then
    local page = target == "foe" and "none" or target == "friend" and "friend" or "nothing"
    for key, p in pairs(D.pages) do fault("what is on " .. key .. ", target " .. tostring(target), p:GetAlpha() > 0, key == page) end
  end
end
local function lookTotems()
  for slot, t in pairs(stand) do if t.ends <= now then stand[slot] = nil event("PLAYER_TOTEM_UPDATE", slot) end end
  local any = false
  for _, b in ipairs(row.Buttons) do
    local key, c, t = b.element.key, first(b.element), stand[b.element.slot] any = any or c ~= nil
    fault("is there: " .. key, b:IsVisible(), c ~= nil)
    fault("a click puts down " .. key, b:GetAttribute("type1") == "spell" and b:GetAttribute("spell1") or nil, c and best(c.spells))
    fault("it stands: " .. key, b.Standing.seen .. b.Empty.seen, t and "10" or "01") fault("for how long: " .. key, b.given, t and t.ends or 0)
    if t then fault("its picture: " .. key, b.pictured, t.icon) end
    fault("the list: " .. key, b.Menu:IsVisible(), b == open)
    for _, l in ipairs(b.Menu.Tiles) do fault("in the list: " .. l.choice.key, l:IsShown() and l:GetAttribute("spell1") or nil, best(l.choice.spells)) fault("marked: " .. l.choice.key, l.Fill:IsShown(), l.choice == (c or b.element.choices[1])) end
  end
  fault("the row", row:IsVisible(), any) fault("Call of the Elements", row.Call:IsVisible(), can(66842))
end
local function play(times, list) for _ = 1, times do local name = pick(list) local ok, err = pcall(things[name]) if not ok then fault("error in " .. name .. ": " .. tostring(err), true, false) end look() lookTotems() end end
local function begin(at, what, style)
  things.peace() stand, chosen = {}, {} if open then secureClick(open, "RightButton") open = nil end level, tree, target, shieldOn, held, haste, swift = at, what, nil, nil, {}, 1, false
  maelstrom, counted, DB.char.choice = 0, 0, {} DB.Proc("maelstrom").sound, DB.Proc("maelstrom").at = "soft", nil
  DB.ui.look = style B.Dress() things.recall() event("SPELLS_CHANGED") inventory() event("PLAYER_TARGET_CHANGED") stacks(0) pass(1) heard, expected = 0, 0
end
B.Dress() guard(B.action) for _, b in ipairs(ns.Keys.list) do guard(b) end guard(row) row.SetAttribute = nil for _, b in ipairs(row.All) do guard(b) if b.Menu then guard(b.Menu) for _, t in ipairs(b.Menu.Tiles) do guard(t) end end end
local TREES = { "elemental", "enhancement", "restoration" }
for at = 1, 60 do for i, what in ipairs(TREES) do DB.ui.dots = at % 2 == 0 and "icons" or "bars" begin(at, what, DB.LOOKS[(at + i) % #DB.LOOKS + 1]) play(45, names) end end
local all = { "up", "up", "up" } for _, name in ipairs(names) do all[#all + 1] = name end
for i, what in ipairs(TREES) do begin(1, what, DB.LOOKS[i]) play(2000, all) check(what .. ": played up to the top", level, 60) end
-- Each list has every rank that was looked up, in the order they are learned, and each is for the right target.
local function ranks(what, list, ...)
  local wanted = { ... } check(what .. ": how many ranks", #list, #wanted)
  for i, id in ipairs(wanted) do check(what .. ": rank " .. i, list[i], id) check(what .. ": later than the one before", i == 1 or LEVELS[id] > LEVELS[wanted[i - 1]], true) end
end
local function of(list, key) for _, x in ipairs(list) do if x.key == key then return x end end end
ranks("Lightning Shield", of(shield.choices, "lightning").spells, 324, 325, 905, 945, 8134, 10431, 10432) ranks("Water Shield", of(shield.choices, "water").spells, 408510)
ranks("Windfury", of(weapon.choices, "windfury").spells, 8232, 8235, 10486, 16362) ranks("Flametongue", of(weapon.choices, "flame").spells, 8024, 8027, 8030, 16339, 16341, 16342)
ranks("Rockbiter", of(weapon.choices, "rock").spells, 8017, 8018, 8019, 10399, 16314, 16315, 16316) ranks("Frostbrand", of(weapon.choices, "frost").spells, 8033, 8038, 10456, 16355, 16356)
ranks("Flame Shock", of(class.dots, "flame").spells, 8050, 8052, 8053, 10447, 10448, 29228) ranks("Riptide", of(class.dots, "riptide").spells, 408521, 1239242, 1239243)
local listed = 0 for _, e in ipairs(class.totems) do for _, c in ipairs(e.choices) do for i, id in ipairs(c.spells) do listed = listed + 1 check("totem " .. id .. " in order", TOTEMS[id] ~= nil and (i == 1 or TOTEMS[id] > TOTEMS[c.spells[i - 1]]), true) end end end
check("every totem is listed", listed, 68) for id in pairs(TOTEMS) do if not C_Spell.GetSpellName(id) then check("unknown " .. id, false, true) end end
check("only Riptide is for a friend", of(class.dots, "riptide").onFriend and not of(class.dots, "flame").onFriend, true)
-- Level 5, as it is there: only Rockbiter, and nothing else is spoken of.
begin(5, "elemental", "circle") check("level 5: Rockbiter", armed(), 8017) things.press() check("level 5: then ready", B.label, "Ready")
-- A /reload in the middle of a fight.
begin(60, "enhancement", "circle") B.look, fighting = nil, true
local fine, err = pcall(function() main:GetScript("OnEvent")(main, "PLAYER_LOGIN") event("PLAYER_ENTERING_WORLD") event("SPELLS_CHANGED") pass(5) end)
check("a reload in a fight: nothing breaks", fine or err, true) things.peace() pass(1) check("a reload in a fight: all is there after it", armed(), 10432)
check("everything shown and heard was right", faults, 0) check("nothing that is locked was touched in a fight", tostring(broken) .. tostring(which or ""), "0")
note = " | " .. steps .. " steps" report()

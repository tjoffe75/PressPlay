-- The settings, page "Alerts": each choice does something at once, and the sounds are handed to the game.
local P, L, DB = ns.Procs, ns.Alerts, ns.DB
local sounds, next, refuse, played = {}, 0, false, nil -- what the game has been asked to play
local times = 0
ns.Game.AddSound = function(when, s) if refuse then error("not now") end next = next + 1 if when == 1 then times = times + 1 else sounds[next] = s end return next end
ns.Game.RemoveSound = function(h) if refuse then error("not now") end sounds[h] = nil end
PlaySoundFile = function(file, channel) played = file .. " " .. channel return true end
local function asked() local t = {} for _, s in pairs(sounds) do t[#t + 1] = s.spellID .. " " .. s.soundFileName:match("(%a+)%.mp3") end table.sort(t) return table.concat(t, ", ") end
auras[1459] = true known[11213], known[400624] = true, true ns.BigButton.Dress() ns.Settings.Toggle() openPage("Alerts")
local icons = setmetatable({}, { __index = function(_, key) for _, c in ipairs(settingsParts()) do if c.item and c.group == 0 and c.item.key == key then return c end end end }) local at, example = {}, {}
for i, proc in ipairs(ns.Class.procs) do at[proc.key] = L.Spot(proc, 1) example[proc.key] = function() return L.Spot(proc, 1).Example end end
local function control(text) for _, c in ipairs(settingsParts()) do if c.text == text and c:IsVisible() then return c end end end
local function chip(text) for _, c in ipairs(settingsParts()) do if c.part and c.part.text == text then return c end end end
check("no sound from the start", asked(), "")
-- Off, one at a time.
local slotOff local set = P.containers[1].SetAuraGroupEnabled P.containers[1].SetAuraGroupEnabled = function(c, key, on) if key == "heating" then slotOff = on end return set(c, key, on) end
icons.heating:Click() local toggle = control("Procs") toggle:Click()
check("Heating Up is off", example.heating():IsVisible(), false) check("Clearcasting is not", example.clearcasting():IsVisible(), true)
check("the game does not show it", slotOff, false)
check("the one left is in the middle", math.floor(at.clearcasting:GetCenter() - L.Place(1):GetCenter() + 0.5), 0)
toggle:Click() check("on again", example.heating():IsVisible(), true)
-- Size: that one only, and they do not touch.
control("Size").Buttons[3]:Click() check("large", example.heating():GetScale(), 1.25) check("the other is as it was", example.clearcasting():GetScale(), 1)
check("the game's own as well", P.looks[1][5]:GetScale(), 1.25)
check("room between them", at.heating:GetCenter() - at.clearcasting:GetCenter() > 120, true)
-- The size of a whole group: all in it, on top of the size each has, and not those in another group.
local function sizeOf(group) for _, c in ipairs(settingsParts()) do if c.sizeOf == group then return c end end end
L.Put(ns.Class.procs[5], 2) ns.BigButton.Dress() ns.Settings.Refresh() local wide, high = L.Place(1):GetSize()
check("from the start", sizeOf(1).Label:GetText(), "100%") sizeOf(1):Click() check("larger", sizeOf(1).Label:GetText(), "125%")
check("both sizes count", example.heating():GetScale(), 1.25 * 1.25) check("all in the group", example.clearcasting():GetScale(), 1.25) check("the game's own in the group", P.looks[1][5]:GetScale(), 1.25 * 1.25)
check("not in another group", L.Spot(ns.Class.procs[5], 2).Example:GetScale(), 1.25) check("the game's own there", P.looks[2][5]:GetScale(), 1.25)
local wider, higher = L.Place(1):GetSize() check("more room, so they do not touch", wider / wide .. " " .. higher / high, "1.25 1.25")
sizeOf(1):Click("RightButton") check("smaller again", sizeOf(1).Label:GetText(), "100%") sizeOf(1):Click("RightButton") check("smallest", example.clearcasting():GetScale(), 0.75)
sizeOf(1):Click("RightButton") check("round to the largest", example.clearcasting():GetScale(), 1.5) sizeOf(1):Click() sizeOf(1):Click() check("and back", example.clearcasting():GetScale(), 1)
local locked = InCombatLockdown InCombatLockdown = function() return true end sizeOf(1):Click() InCombatLockdown = locked check("not in a fight", sizeOf(1).Label:GetText(), "100%")
L.Take(ns.Class.procs[5], 2) ns.BigButton.Dress() ns.Settings.Refresh()
local sizes = DB.Clean({ classes = { MAGE = { groupSizes = { 1.5, 7, "x", 1.25 } } } }).classes.MAGE.groupSizes check("odd sizes are mended", sizes[1] .. tostring(sizes[2]) .. tostring(sizes[3]) .. tostring(sizes[4]), "1.5nilnilnil")
-- Side by side or under each other.
local function turn(group) for _, c in ipairs(settingsParts()) do if c.turnOf == group then return c end end end
local function from(key) local x, y = at[key]:GetCenter() local px, py = L.Place(1):GetCenter() return math.floor(x - px + 0.5), math.floor(y - py + 0.5) end
local w, h = L.Place(1):GetSize() local _, level = from("heating") check("side by side", level == 0 and w > h, true)
turn(1):Click() local w2, h2 = L.Place(1):GetSize() local across, below = from("heating") check("under each other", across == 0 and below < 0, true) check("the group stands", w2 == h and h2 == w, true) check("saved", DB.class.columns[1], true)
turn(1):Click() local _, back = from("heating") check("and back", back, 0) check("nothing is saved for how it is from the start", DB.class.columns[1], nil)
-- What to show.
chip("Name"):Click() check("no name", example.heating().Name:GetAlpha(), 0) check("the game's own has none", P.looks[1][5].Name:GetAlpha(), 0)
chip("Time"):Click() check("no time", P.looks[1][5].Time:GetAlpha(), 0) chip("Number"):Click() check("no number", P.looks[1][5].Count:GetAlpha(), 0)
chip("Name"):Click() check("the name is back", example.heating().Name:GetAlpha(), 1)
icons.clearcasting:Click() check("only one at a time: no number", chip("Number"):IsShown(), false) check("it has a time", chip("Time"):IsShown(), true)
known[12043], known[400574], known[400588] = true, true, true ns.BigButton.Dress() ns.Settings.Refresh() icons.presence:Click() check("no time where there is none", chip("Time"):IsShown(), false)
-- Sound.
-- One that is counted: a sound at a certain number of casts, in the time from the first one until they are gone.
local clock, now = GetTime, 1000 GetTime = function() return now end
local function casts(n) local t = "" for i = 1, n do played = nil P.Cast(400574) if played then t = t .. i end now = now + 2 end now = now + 20 return t end
local function helps() for _, c in ipairs(settingsParts()) do for _, t in ipairs({ c:GetRegions() }) do local w = t.GetText and t:GetText() if w and w:find("^Lights up when it is time") and t:IsVisible() then return true end end end return false end
icons.heating:Click() check("no help under the last row", helps(), false) known[400588] = true ns.BigButton.Dress() ns.Settings.Refresh() icons.barrage:Click() check("help where there is room", helps(), true)
icons.clearcasting:Click() check("not counted: no number to choose", control("Sound at"), nil)
icons.blast:Click() check("Arcane Blast: up to 4", #control("Sound at").Buttons, 4) icons.heating:Click() check("Heating Up: up to 3", #control("Sound at").Buttons, 3)
icons.blast:Click() check("no sound from the start", casts(5), "") control("Sound").Buttons[2]:Click() check("the game is not asked", asked(), "")
check("at the fourth, and only once", casts(6), "4") check("fewer: none", casts(3), "") check("they are gone: from the beginning", casts(4), "4")
control("Sound at").Buttons[2]:Click() check("heard at once", played, P.SoundFile("soft") .. " Master") check("at the second", casts(5), "2")
P.Cast(133) check("another spell does not count", casts(2), "2")
ns.Combat.fighting = true check("also in a fight", casts(4), "2") ns.Combat.fighting = false
control("Procs"):Click() check("turned off: silent", casts(4), "") control("Procs"):Click()
control("Sound").Buttons[1]:Click() check("no sound", casts(4), "") control("Sound at").Buttons[4]:Click() check("a number gives it a sound", casts(4), "4") GetTime = clock
check("odd numbers are mended", tostring(DB.Clean({ classes = { MAGE = { procs = { blast = { at = 9 } } } } }).classes.MAGE.procs.blast.at), "nil")
-- One that makes a spell faster: counted from how long that takes to cast, next to one it does nothing for.
do
  local api, after, heat, haste = ns.Game, C_Timer.After, ns.Class.procs[5], 1 local cast = api.CastTime
  local time = { [11366] = 6000, [133] = 1500 } api.CastTime = function(id) return time[id] and time[id] * haste end
  C_Timer.After = function(_, f) f() end
  local function becomes(part) auras[400625] = part < 1 or nil time[11366] = 6000 * part played = nil P.Auras() return played ~= nil end
  icons.heating:Click() check("no sound from the start", becomes(0.25), false) becomes(1)
  control("Sound").Buttons[2]:Click() check("heard at once", played, P.SoundFile("soft") .. " Master") check("the game is not asked", asked(), "") becomes(1)
  check("1: silent", becomes(0.75), false) check("2: silent", becomes(0.5), false) check("3: sound", becomes(0.25), true) check("still 3: only once", becomes(0.25), false)
  becomes(1) check("used, and two at once: silent", becomes(0.5), false) check("then the third", becomes(0.25), true) becomes(1)
  control("Sound at").Buttons[2]:Click() becomes(1) check("at 2: not at 1", becomes(0.75), false) check("at 2", becomes(0.5), true) check("not at 3 too", becomes(0.25), false)
  becomes(1) check("from 1 past 2", becomes(0.75) == false and becomes(0.25), true) becomes(1)
  control("Sound at").Buttons[1]:Click() becomes(1) check("at 1", becomes(0.75), true) becomes(1) control("Sound at").Buttons[3]:Click() becomes(1)
  check("a quarter of what is left each time: 2", becomes(0.5625), false) check("and 3", becomes(0.421875), true) becomes(1)
  haste = 0.7 check("all spells faster: that is none of it", becomes(1), false) check("faster, and 2", becomes(0.5), false) check("faster, and 3", becomes(0.25), true) haste = 1 becomes(1)
  -- In a fight. What was learned before it is used, also when the buffs are hidden.
  local locked = InCombatLockdown InCombatLockdown = function() return true end
  check("a fight: 2", becomes(0.5), false) check("a fight: 3", becomes(0.25), true) becomes(1)
  local was = time[133] time[133] = 0 time[11366] = 0 P.Auras() check("the next one at once: not counted", played, nil) time[133] = was
  api.CastTime = function() end check("the game does not tell: silent", becomes(0.25), false) api.CastTime = function(id) return time[id] and time[id] * haste end becomes(1)
  InCombatLockdown = locked
  toggle:Click() check("turned off: silent", becomes(0.25), false) becomes(1) toggle:Click()
  -- What another class could have: two steps of a half each.
  local own = heat.counts heat.counts = { most = 2, faster = 11366, beside = 133, part = 0.5 } DB.Proc("heating").at = nil
  becomes(1) check("another class: 1 of 2", becomes(0.5), false) check("another class: 2 of 2, at once", becomes(0), true) becomes(1) check("2 of 2, as a part of the rest", becomes(0.25), true)
  becomes(1) heat.counts = own control("Sound").Buttons[1]:Click() C_Timer.After, api.CastTime = after, cast
end
-- One the game has a number for: it plays the sound itself.
icons.clearcasting:Click() toggle = control("Procs") control("Sound").Buttons[2]:Click()
check("soft: asked for", asked(), "12536 soft") check("and heard at once", played, P.SoundFile("soft") .. " Master")
control("Sound").Buttons[3]:Click() check("clear: in place of soft", asked(), "12536 clear")
local before = next ns.BigButton.Dress() check("nothing new: not asked again", next, before)
toggle:Click() check("off: no sound", asked(), "") toggle:Click() check("on: sound", asked(), "12536 clear")
DB.ui.hide.procs = true ns.BigButton.Dress() check("all off: no sound", asked(), "") DB.ui.hide.procs = nil ns.BigButton.Dress() check("all on: sound", asked(), "12536 clear")
refuse = true control("Sound").Buttons[1]:Click() check("a boss: the game says no", asked(), "12536 clear")
refuse = false ns.BigButton.Dress() check("after the boss it is done", asked(), "")
refuse = true control("Sound").Buttons[2]:Click() check("no again", asked(), "") refuse = false ns.BigButton.Dress() check("and then yes", asked(), "12536 soft")
icons.barrage:Click() control("Sound").Buttons[2]:Click() check("every number of it", asked(), "12536 soft, 1326083 soft, 400589 soft") check("only when it comes", times, 0)
known[400647] = true ns.BigButton.Dress() ns.Settings.Refresh() icons.fingers:Click() control("Sound").Buttons[2]:Click() check("Fingers of Frost: also when there are more", times > 0, true) known[400647] = nil ns.BigButton.Dress() ns.Settings.Refresh()
-- Saved by hand, or from another version.
local p = DB.Clean({ classes = { MAGE = { procs = { heating = { size = 9, sound = "bang", off = "x", noName = true }, blast = 3 } } } }).classes.MAGE.procs
check("wrong values are mended", p.heating.size .. tostring(p.heating.sound) .. tostring(p.heating.off) .. tostring(p.heating.noName), "1nilniltrue") check("not a table", p.blast.size, 1)
known[12043], known[400574], known[400588] = nil, nil, nil DB.Reset() ns.BigButton.Dress() check("reset all: no sound", asked(), "") check("and the first size", P.looks[1][5]:GetScale(), 1)
DB.Proc("presence").off = true DB.Proc("heating").sound = "clear" DB.Proc("heating").size = 1.25 known[400574] = true L.Put(ns.Class.procs[5], 2) L.Put(ns.Class.procs[1], 3) DB.class.offGroups[3] = true DB.class.groupSizes[2] = 1.5 DB.Proc("blast").sound = "soft" ns.BigButton.Dress() ns.Settings.Refresh() icons.heating:Click() -- for the picture
local window, row = ns.Settings.frame, L.Place(1) check("the window does not lie over them", window:GetRight() * window:GetEffectiveScale() < row:GetLeft() * row:GetEffectiveScale(), true)
report()

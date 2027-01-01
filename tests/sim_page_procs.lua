-- The settings, page "Procs": each choice does something at once, and the sounds are handed to the game.
local P, DB = ns.Procs, ns.DB
local sounds, next, refuse, played = {}, 0, false, nil -- what the game has been asked to play
local times = 0
ns.Needs.api.AddSound = function(when, s) if refuse then error("not now") end next = next + 1 if when == 1 then times = times + 1 else sounds[next] = s end return next end
ns.Needs.api.RemoveSound = function(h) if refuse then error("not now") end sounds[h] = nil end
PlaySoundFile = function(file, channel) played = file .. " " .. channel return true end
local function asked() local t = {} for _, s in pairs(sounds) do t[#t + 1] = s.spellID .. " " .. s.soundFileName:match("(%a+)%.mp3") end table.sort(t) return table.concat(t, ", ") end
auras[1459] = true known[11213], known[400624] = true, true ns.Button.Dress() ns.Settings.Toggle() openPage("Procs")
local icons, at, example = {}, {}, {}
for _, c in ipairs(settingsParts()) do if c.proc then icons[c.proc.key] = c end end
for i, proc in ipairs(ns.Class.procs) do at[proc.key] = P.spots[i] example[proc.key] = function() return P.spots[i].Example end end
local function control(text) for _, c in ipairs(settingsParts()) do if c.text == text and c:IsVisible() then return c end end end
local function chip(text) for _, c in ipairs(settingsParts()) do if c.part and c.part.text == text then return c end end end
check("no sound from the start", asked(), "")
-- Off, one at a time.
local slotOff local set = P.container.SetAuraSlotEnabled P.container.SetAuraSlotEnabled = function(c, key, on) if key == "heating" then slotOff = on end return set(c, key, on) end
icons.heating:Click() local toggle = control("Procs") toggle:Click()
check("Heating Up is off", example.heating():IsVisible(), false) check("Clearcasting is not", example.clearcasting():IsVisible(), true)
check("the game does not show it", slotOff, false)
check("the one left is in the middle", math.floor(at.clearcasting:GetCenter() - P.place:GetCenter() + 0.5), 0)
toggle:Click() check("on again", example.heating():IsVisible(), true)
-- Size: that one only, and they do not touch.
control("Size").Buttons[3]:Click() check("large", example.heating():GetScale(), 1.25) check("the other is as it was", example.clearcasting():GetScale(), 1)
check("the game's own as well", P.looks[5]:GetScale(), 1.25)
check("room between them", at.heating:GetCenter() - at.clearcasting:GetCenter() > 120, true)
-- What to show.
chip("Name"):Click() check("no name", example.heating().Name:GetAlpha(), 0) check("the game's own has none", P.looks[5].Name:GetAlpha(), 0)
chip("Time"):Click() check("no time", P.looks[5].Time:GetAlpha(), 0) chip("Number"):Click() check("no number", P.looks[5].Count:GetAlpha(), 0)
chip("Name"):Click() check("the name is back", example.heating().Name:GetAlpha(), 1)
icons.clearcasting:Click() check("only one at a time: no number", chip("Number"):IsShown(), false) check("it has a time", chip("Time"):IsShown(), true)
icons.presence:Click() check("no time where there is none", chip("Time"):IsShown(), false)
-- Sound.
icons.blast:Click() check("no sound for a harmful one", control("Sound"), nil)
icons.heating:Click() control("Sound").Buttons[2]:Click()
check("soft: asked for", asked(), "400625 soft") check("and heard at once", played, P.SoundFile("soft") .. " Master")
control("Sound").Buttons[3]:Click() check("clear: in place of soft", asked(), "400625 clear")
local before = next ns.Button.Dress() check("nothing new: not asked again", next, before)
toggle:Click() check("off: no sound", asked(), "") toggle:Click() check("on: sound", asked(), "400625 clear")
DB.ui.hide.procs = true ns.Button.Dress() check("all off: no sound", asked(), "") DB.ui.hide.procs = nil ns.Button.Dress() check("all on: sound", asked(), "400625 clear")
refuse = true control("Sound").Buttons[1]:Click() check("a boss: the game says no", asked(), "400625 clear")
refuse = false ns.Button.Dress() check("after the boss it is done", asked(), "")
refuse = true control("Sound").Buttons[2]:Click() check("no again", asked(), "") refuse = false ns.Button.Dress() check("and then yes", asked(), "400625 soft")
icons.barrage:Click() control("Sound").Buttons[2]:Click() check("every number of it", asked(), "1326083 soft, 400589 soft, 400625 soft")
check("also when Heating Up goes to 2 and 3, but not for one without a number", times > 0, true)
local t = times icons.barrage:Click() control("Sound").Buttons[3]:Click() check("Missile Barrage: only when it comes", times, t)
-- Saved by hand, or from another version.
local p = DB.Clean({ classes = { MAGE = { procs = { heating = { size = 9, sound = "bang", off = "x", noName = true }, blast = 3 } } } }).classes.MAGE.procs
check("wrong values are mended", p.heating.size .. tostring(p.heating.sound) .. tostring(p.heating.off) .. tostring(p.heating.noName), "1nilniltrue") check("not a table", p.blast.size, 1)
DB.Reset() ns.Button.Dress() check("reset all: no sound", asked(), "") check("and the first size", P.looks[5]:GetScale(), 1)
DB.Proc("presence").off = true DB.Proc("heating").sound = "clear" DB.Proc("heating").size = 1.25 icons.heating:Click() ns.Button.Dress() ns.Settings.Refresh()
local window, row = ns.Settings.frame, P.place check("the window does not lie over them", window:GetRight() * window:GetEffectiveScale() < row:GetLeft() * row:GetEffectiveScale(), true)
report()

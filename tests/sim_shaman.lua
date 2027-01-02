-- class: SHAMAN
-- The shield and the weapon, with what the player picks for each, and what lights up in a fight.
local G, DB, B, D, S, class = ns.Game, ns.DB, ns.BigButton, ns.Dots, ns.DotSets, ns.Class
-- Level 1: only the weapon. Then the shield comes first.
known = { [8017] = true } weapons[16] = false refresh() check("level 1: Rockbiter", armed(), 8017) check("its name", B.label, "Weapon")
known[324], known[325] = true, true refresh() check("the shield first, in the highest rank", armed(), 325)
auras[324] = true refresh() check("any rank of it counts", armed(), 8017) weapons[16] = true refresh() check("all done", B.label, "Ready")
-- The weapon: anything on it counts, also an oil, and without a weapon there is nothing to do.
marks[16] = 2628 refresh() check("an oil is left alone", B.label, "Ready") weapons[16] = nil refresh() check("no weapon", B.label, "Ready") weapons[16], marks[16] = false, nil
known[8024] = true refresh() check("Flametongue before Rockbiter", armed(), 8024) known[8033] = true refresh() check("and before Frostbrand", armed(), 8024)
known[8232], known[8235] = true, true refresh() check("Windfury before all", armed(), 8235)
DB.char.choice.weapon = "rock" refresh() check("what is picked", armed(), 8017) weapons[16] = true
-- The shields: only one at a time, so either will do until one is picked.
known[408510] = true auras = { [408510] = true } refresh() check("Water Shield will do", B.label, "Ready")
DB.char.choice.shield = "lightning" refresh() check("the other one picked", armed(), 325) DB.char.choice.shield = "water" refresh() check("and back", B.label, "Ready")
auras = {} refresh() check("Water Shield is cast", armed(), 408510)
-- One charge left: after all that is missing.
local Has = G.HasAura G.HasAura = function(id) if id == 408510 then return true, 500, 1 end return false end
weapons[16] = false refresh() check("one left: the weapon first", armed(), 8017) weapons[16] = true refresh() check("then the shield", armed(), 408510)
G.HasAura = function(id) if id == 408510 then return true, 500, 2 end return false end refresh() check("two left will do", B.label, "Ready") G.HasAura = Has
-- On the target and on the player.
for _, dot in ipairs(class.dots) do known[dot.spells[1]] = true end
local asked, Add = {}, ns.AuraWatch.Add ns.AuraWatch.Add = function(c, key, filter, ...) asked[key] = filter Add(c, key, filter, ...) end
D.place, D.pages, D.containers, D.mine, D.looks, D.lacks, D.examples, D.spots = nil, {}, {}, {}, {}, {}, {}, {}
DB.ui.look = "circle" B.Dress() ns.AuraWatch.Add = Add
check("the shield on me", asked.shield, "HELPFUL|PLAYER") check("my Flame Shock", asked.flame, "HARMFUL|PLAYER") check("my Riptide on a friend", asked.riptide, "HELPFUL|PLAYER")
local function inSet(key) local list = {} for _, set in ipairs(S.All()) do if set.key == key then for _, p in ipairs(set.places) do list[#list + 1] = p.dot.key end end end return table.concat(list, " ") end
check("an enemy", inSet("none"), "shield flame strike") check("a friend", inSet("friend"), "riptide")
check("how many charges", D.looks[DB.ui.dots].shield.Count ~= nil, true)
-- Maelstrom Weapon: the sound comes at five, when Lightning Bolt takes no time at all.
local maelstrom for _, proc in ipairs(class.procs) do known[proc.talent[1]] = true if proc.key == "maelstrom" then maelstrom = proc end end
B.Dress() DB.Proc("maelstrom").sound = "glass"
local cast, after, play, bolt, heal, heard = G.CastTime, C_Timer.After, PlaySoundFile, 1, 1, 0
G.CastTime = function(id) return id == 403 and 1500 * bolt or id == 331 and 1500 * heal or nil end C_Timer.After = function(_, fn) fn() end PlaySoundFile = function() heard = heard + 1 end
local function becomes(b, h) bolt, heal = b, h or 1 auras[408505] = b < 1 or nil local was = heard ns.Procs.Auras() return heard > was end
check("none", becomes(1), false) check("four", becomes(0.2), false) check("five", becomes(0), true) check("still five", becomes(0), false) check("used", becomes(1), false)
check("all spells at once: that is something else", becomes(0, 0), false) check("all spells faster", becomes(0.7, 0.7), false) check("five again", becomes(0), true)
maelstrom.counts = { most = 3, faster = 403, beside = 331, part = 0.25 } becomes(1) check("three of a quarter never make it instant: something else did", becomes(0), false)
G.CastTime, C_Timer.After, PlaySoundFile = cast, after, play
-- What is in the lists is in the game. Lightning Mastery had another name in the data of the simulator.
for _, dot in ipairs(class.dots) do if dot.key ~= "shield" then for _, id in ipairs(dot.spells) do check("dot " .. id, C_Spell.GetSpellName(id), dot.name) end end end
for _, proc in ipairs(class.procs) do if proc.key ~= "mastery" then check("lights up " .. proc.key, C_Spell.GetSpellName(proc.auras[1]), proc.name) end end
DB.char.choice = {} ns.Settings.Toggle() openPage("Ready") report()

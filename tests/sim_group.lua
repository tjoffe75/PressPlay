-- Arcane Intellect for the party and the raid.
local DB, N, B, G, api = ns.DB, ns.Needs, ns.Button, ns.Group, ns.Needs.api
local AI, AB = C_Spell.GetSpellName(1459), C_Spell.GetSpellName(23028)
for _, id in ipairs({ 1461, 10156, 10157 }) do known[id] = true end
local function add(name, class, level) group[#group + 1] = { unit = "party" .. #group + 1, name = name, class = class, level = level or 60, has = {} } return group[#group] end
local war, anna, rogue, bo = add("Gorm", "WARRIOR"), add("Anna", "PRIEST"), add("Skugga", "ROGUE"), add("Bo", "DRUID", 20)
local a = B.action
local function unit() return a:GetAttribute("unit1") end
local function read() local states, following = N.Read(ns.Class.needs, DB.class.off) return states[1], following end
refresh()
check("the player first", unit(), "player")
auras[1459] = true refresh()
check("then what the player has nothing of", N.Best(ns.Class.needs[2].choices[1].spells), armed())
check("the armor is before the group", unit(), "player")
auras[168] = true bags[5350], bags[5349] = 1, 1
for _, need in ipairs(ns.Class.needs) do for _, item in ipairs(need.items or {}) do bags[item] = 1 end end
refresh()
check("one of everything: the group, before filling up", unit(), "party2")
check("in the highest rank", armed(), 10157)
check("who and how many", read().progress, "Anna  ·  4 left")
check("the fighters are counted", read().have, 4)
check("the name of the buff", B.label, "Arcane Intellect")
anna.has[AI] = true refresh()
check("the next with mana", unit(), "party4")
check("a rank that works on level 20", armed(), 1461)
bo.level = 3 refresh() check("and on level 3", armed(), 1459)
bo.level = 4 refresh() check("level 4 can have rank 2", armed(), 1460)
bo.level = nil refresh() check("a hidden level: the best", armed(), 10157)
bo.level = -1 refresh() check("an unknown level: the best", armed(), 10157)
bo.name = nil check("a hidden name", read().progress, "Your group  ·  3 left") bo.name = "Bo"
-- The cast fails, such as behind a wall.
refresh()
check("another spell failed: nothing", G.Failed(133), false)
check("it failed on Bo", G.Failed(10157), true) refresh()
check("then somebody else", unit(), "party1")
G.Forget() refresh() check("a new group: Bo again", unit(), "party4")
bo.has[AB] = true refresh()
check("the group version counts too, and now the warrior", unit(), "party1")
war.far = true refresh() check("too far away: the rogue", unit(), "party3")
check("only who can be reached is counted", read().have, 1)
rogue.has[AI] = true refresh() check("nobody left: on with filling up", unit() ~= "party3" and unit() ~= "party1", true)
check("the part is met", read().met, true)
war.far = nil refresh() check("back in reach", unit(), "party1")
-- It sees by itself if there is a group: there is nothing to choose, only on and off.
local all = group
group = {} refresh() check("alone: the buff is done", read().met, true) check("alone: on with the next thing", unit() ~= "party1", true)
group = all refresh() check("in a group: the others too", unit(), "party1")
DB.class.off.intellect = true refresh() check("off: nobody gets it", unit() ~= "party1", true) check("off: nothing to look for", G.Used(ns.Class), false)
DB.class.off.intellect = nil refresh() check("on again", unit(), "party1")
check("the old choice is forgotten", DB.Clean({ classes = { MAGE = { alone = { intellect = true } } } }).classes.MAGE.alone, nil)
-- The small button in the bar still works on the target, and on the player.
DB.ui.look = "bar" B.Dress()
local cell for _, b in ipairs(ns.Quick.casts) do if b.need.key == "intellect" then cell = b end end
check("right-click in the bar: still on me", cell:GetAttribute("unit2"), "player")
check("right-click in the bar: my rank", cell:GetAttribute("spell2"), 10157)
-- Combat.
B.EnterCombat() check("nothing in combat", a:GetAttribute("type1"), nil) check("nobody is looked at", read().met, true)
B.LeaveCombat() check("after combat", unit(), "party1")
-- The game's own functions, on the simulator's party.
local units = real.Members()
check("the party", #units, 4)
check("name and class", (real.Who("party1")) == UnitName("party1") and select(2, real.Who("party1")), select(2, UnitClass("party1")))
check("in reach", type(real.Reach("party1", 1459)), "boolean")
check("has the buff or not", type(real.UnitHas("party1", AI)), "boolean")
-- A full raid.
group = {} for i = 1, 39 do group[i] = { unit = "raid" .. i, name = "P" .. i, class = i % 2 == 0 and "MAGE" or "WARRIOR", level = 60, has = {} } end
refresh() check("raid: first with mana", unit(), "raid2") check("raid: all are counted", read().have, 39)
local t = debugprofilestop() for _ = 1, 200 do refresh() end
note = (" | raid of 40: %.3f ms"):format((debugprofilestop() - t) / 200)
-- For the picture.
group = {} add("Annabellatri", "PRIEST") add("Bo", "DRUID") add("Gorm", "WARRIOR")
DB.ui.y = -100 B.Dress()
check("a long name fits in the bar", B.looks.bar.frame.Action.Over:GetStringWidth() <= 79, true)
report()

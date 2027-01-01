-- Arcane Brilliance: for the whole group at once.
local DB, N, B, G = ns.DB, ns.Needs, ns.Button, ns.Group
local AI = C_Spell.GetSpellName(1459)
local AB, POWDER, PERK = 23028, 17020, 1225503
known[10157], auras[168] = true, true
local function add(name, class, level) group[#group + 1] = { unit = "party" .. #group + 1, name = name, class = class, level = level or 60, has = {} } return group[#group] end
local anna, gorm, skugga = add("Anna", "PRIEST"), add("Gorm", "WARRIOR"), add("Skugga", "ROGUE")
local function unit() return B.action:GetAttribute("unit1") end
local function read() return (N.Read(ns.Class.needs, DB.class.off))[1] end
for _, need in ipairs(ns.Class.needs) do for _, item in ipairs(need.items or {}) do bags[item] = 1 end end
refresh() check("not learned: the player first", armed(), 10157) check("on the player", unit(), "player")
auras[1459] = true refresh() check("not learned: one by one", unit(), "party1")
known[AB] = true refresh() check("no powder: one by one", unit(), "party1") check("with the single spell", armed(), 10157)
bags[POWDER] = 12 refresh()
check("powder: for all", armed(), AB) check("cast on the player", unit(), "player") check("its name", B.label, "Arcane Brilliance")
check("fighters count, and the powder", read().progress, "3 left  ·  12 powder")
auras[1459] = nil refresh() check("the player misses it too: one cast for all", armed(), AB) check("the player is counted", read().have, 4)
anna.has[AI] = true refresh() check("two and the player: three", armed(), AB)
gorm.has[AI] = true refresh() check("one and the player: the player first", armed(), 10157) check("on me", unit(), "player")
auras[1459] = true refresh() check("then the last one", unit(), "party3")
anna.has[AI], gorm.has[AI] = nil, nil
-- Who cannot be reached is not counted.
gorm.far = true refresh() check("too far away: only two", armed(), 10157) gorm.far = nil
-- After the cast, those it did not work on get it one by one.
refresh() check("offered", armed(), AB)
G.Cast(133) refresh() check("another spell: still offered", armed(), AB)
G.Cast(AB) refresh() check("not twice in a row", armed(), 10157) check("but one by one", unit(), "party1")
G.Forget() refresh() check("somebody new in the group: offered again", armed(), AB)
-- Free with the perk.
bags[POWDER], known[PERK] = nil, true refresh() check("Reagent Economy: no powder needed", armed(), AB) check("and no number", read().progress, "3 left")
known[PERK], bags[POWDER] = nil, 12
DB.class.alone.intellect = true auras[1459] = nil refresh() check("only me: never for all", armed(), 10157) DB.class.alone.intellect, auras[1459] = nil, true
B.EnterCombat() check("nothing in combat", B.action:GetAttribute("type1"), nil) B.LeaveCombat()
-- A raid, and the picture.
group = {} for i = 1, 39 do group[i] = { unit = "raid" .. i, name = "P" .. i, class = "MAGE", level = 60, has = {} } end
bags[POWDER] = 120 DB.ui.look = "bar" B.Dress()
check("raid: one cast", armed(), AB) check("raid: all are counted", read().have, 39)
local a = B.looks.bar.frame.Action
check("the words fit in the bar", a.Over:GetStringWidth() <= 79 and a.Label:GetStringWidth() <= 79, true)
check("the powder is in the tooltip", B.tip, "Arcane Brilliance\n39 left  ·  120 powder")
report()

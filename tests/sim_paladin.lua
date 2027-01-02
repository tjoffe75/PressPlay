-- class: PALADIN
-- A paladin: what only the first class with its own buffs, two seals and a judgement needs.
local DB, N, B, Q, C, D, K = ns.DB, ns.Needs, ns.BigButton, ns.SmallButtons, ns.Choices, ns.Dots, ns.Keys
local function name(id) return C_Spell.GetSpellName(id) end
local function unit() return B.action:GetAttribute("unit1") end
local function add(who, class, level) group[#group + 1] = { unit = "party" .. #group + 1, name = who, class = class, level = level or 60, has = {}, mine = {} } return group[#group] end
known = {} for _, id in ipairs({ 465, 10290, 7294, 19740, 19834, 19835 }) do known[id] = true end
B.Dress()
-- The player's own aura, and then a blessing.
check("first the aura", armed(), 10290) check("its name", B.label, name(465))
auras[10290] = true refresh() check("then the blessing", armed(), 19835) check("on the player", unit(), "player")
auras[10290], auras[7294] = nil, true refresh() check("without a pick any aura of the player's will do", armed(), 19835)
DB.char.choice.aura = "devotion" refresh() check("a pick is cast at once", armed(), 10290) DB.char.choice.aura = nil
-- What somebody else gave.
auras[7294], auras[465], theirs[465] = nil, true, true refresh() check("somebody else has that aura on: the next one", armed(), 7294)
DB.char.choice.aura = "devotion" refresh() check("and nothing when it is the one picked", armed(), 19835) DB.char.choice.aura = nil
auras[465], theirs[465], auras[10290] = nil, nil, true
auras[25782], theirs[25782] = true, true refresh() check("Might from another, for many at once: nothing more to give", armed(), nil)
known[19742] = true refresh() check("learned Wisdom: that one", armed(), 19742)
known[20217] = true DB.char.choice.blessing = "kings" refresh() check("picked Kings", armed(), 20217) DB.char.choice.blessing = nil
auras[25782], theirs[25782] = nil, nil auras[19835] = true refresh() check("my own Might: done", armed(), nil)
mineLater = 0 refresh() check("it ends soon: again", armed() == 10290 or armed() == 19835, true) check("and says so", N.Read(ns.Class.needs)[2].progress, "Ends soon")
mineLater = 300 refresh() check("not yet", armed(), nil) check("it knows when to look again", N.Read(ns.Class.needs)[2].later, 300) mineLater = nil
-- The others, each after their class.
local gorm, anna, bo = add("Gorm", "WARRIOR"), add("Anna", "PRIEST"), add("Bo", "DRUID")
local function gives(who) for i, m in ipairs(group) do m.far = m ~= who end refresh() return armed() end
check("a warrior: Might", gives(gorm), 19835) check("who", unit(), "party1")
check("a priest: Wisdom", gives(anna), 19742) check("its own name", B.label, name(19742)) check("who and how many", N.Read(ns.Class.needs)[2].progress, "Anna  ·  1 left")
check("a druid: Kings", gives(bo), 20217)
gorm.has[name(19740)] = true check("a warrior with Might from another: Kings", gives(gorm), 20217)
gorm.mine[name(20217)] = true check("with mine: done", gives(gorm), nil)
gorm.mine[name(20217)] = 0 check("mine ends soon: again", gives(gorm), 20217)
gorm.mine = { [name(19742)] = true } check("another one of mine is not replaced", gives(gorm), nil) gorm.mine = {}
gorm.has[name(20217)] = true check("has all there is use for", gives(gorm), nil) gorm.has = { [name(25782)] = true } check("the one for many counts as it", gives(gorm), 20217)
gorm.has, gorm.level = {}, 1 check("a low level: the first rank", gives(gorm), 19740) gorm.level = nil check("a hidden level: the best", gives(gorm), 19835)
anna.class = nil check("a hidden class: the first of all", gives(anna), 19835) anna.class = "PRIEST"
for _, m in ipairs(group) do m.far = nil end refresh() check("all are counted", N.Read(ns.Class.needs)[2].have, 3)
B.EnterCombat() check("nothing in combat", B.action:GetAttribute("type1"), nil) B.LeaveCombat()
check("the game's own answer", type(real.Mine("player", name(19740))), "boolean")
group = {} refresh()
-- Righteous Fury is for those who want it.
known[25780] = true refresh() check("off from the start", armed(), nil) DB.Turn(ns.Class.needs[3]) refresh() check("turned on", armed(), 25780) DB.Turn(ns.Class.needs[3]) refresh()
-- The small button with two seals.
local seal, shield, hands for _, b in ipairs(Q.extras) do if b.need.key == "seal" then seal = b elseif b.need.key == "shield" then shield = b else hands = b end end
local need = seal.need
check("no seal: no button", seal:IsVisible(), false)
known[21084] = true B.Dress() check("one seal: a button", seal:IsVisible(), true) check("left: it", seal:GetAttribute("spell1"), 21084) check("nothing on the right", seal:GetAttribute("type2"), nil)
known[20287], known[21082], known[20165] = true, true, true refresh()
check("left: the first, in the best rank", seal:GetAttribute("spell1"), 20287) check("right: the next", seal:GetAttribute("spell2"), 21082)
C.SetPair(need, true, "light") refresh() check("another on the right", seal:GetAttribute("spell2"), 20165) check("the left is the same", seal:GetAttribute("spell1"), 20287)
C.SetPair(need, false, "light") refresh() check("the other one on the left: they change places", seal:GetAttribute("spell1") .. " " .. seal:GetAttribute("spell2"), "20165 20287")
C.SetPair(need, true, "light") refresh() check("and back", seal:GetAttribute("spell1") .. " " .. seal:GetAttribute("spell2"), "20287 20165")
check("keys", PressPlayKey_seal_1:GetAttribute("spell1") .. " " .. PressPlayKey_seal_2:GetAttribute("spell1"), "20287 20165")
local _, left, right = need.name, select(2, Q.extras[1].sort.Tip(need)) check("the help", left .. " / " .. right, "Left-click: cast " .. name(21084) .. " / Right-click: cast " .. name(20165))
B.EnterCombat() check("they work in a fight", seal:GetAttribute("spell1") .. " " .. seal:GetAttribute("spell2"), "20287 20165") B.LeaveCombat()
known[20165] = nil refresh() check("not known any more: another", seal:GetAttribute("spell2"), 21082) known[20165] = true
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress() check(look .. ": the button is there", seal:IsVisible(), true) end
known[498] = true refresh() check("Divine Protection first", shield:GetAttribute("spell1") .. shield:GetAttribute("unit1"), "498player")
known[642] = true refresh() check("then Divine Shield", shield:GetAttribute("spell1"), 642)
known[633] = true refresh() check("Lay on Hands on the player only", hands:GetAttribute("spell1") .. hands:GetAttribute("unit1"), "633player") check("no right-click", hands:GetAttribute("type2"), nil)
-- The lists in the settings.
ns.Settings.Toggle() openPage("Ready")
local lists = {} for _, c in ipairs(settingsParts()) do if c.Edge and c.text and c.text:find("^Seal: ") then lists[#lists + 1] = c end end
check("a list for each click", #lists, 2) check("the first shows its seal", lists[1].Label:GetText(), "Righteousness")
check("only the learned ones", #C.Learned(need), 3) lists[1]:Click() for _, b in ipairs(lists[1].List.Rows) do if b.Label:GetText() == "The Crusader" then b:Click() break end end
check("picked in the list", seal:GetAttribute("spell1"), 21082) check("the list shows it", lists[1].Label:GetText(), "The Crusader")
DB.Reset() B.Dress() check("Reset all forgets it", DB.char.choice.seal_second or DB.char.choice.seal, nil)
-- The time left for the seal and the judgement.
local foe = false ns.Game.IsFoe = function(u) return u == "target" and foe end
check("their name", D.Title(), "Seal and Judgement") check("the seal is looked for on the player", D.mine.icons.none ~= nil and D.mine.icons.none:IsEnabled(), true)
check("both have a place", D.looks.icons.seal ~= nil and D.looks.icons.judgement ~= nil, true)
DB.ui.dots = "off" D.Refresh() check("off: the game does not look", D.mine.icons.none:IsEnabled(), false) DB.ui.dots = "icons" D.Refresh()
known = { [21084] = true } B.Dress() local function lack(key) local f = D.lacks.icons[key] return f ~= nil and f:IsVisible() end
check("only a seal that leaves nothing: no judgement", tostring(lack("seal")) .. tostring(lack("judgement")), "truefalse")
-- The data.
for key, what in pairs({ infusion = "Infusion of Light", favor = "Divine Favor" }) do
  for _, proc in ipairs(ns.Class.procs) do if proc.key == key then for _, id in ipairs(proc.auras) do check(key .. " " .. id .. " is in the game", name(id), what) end end end
end
-- The simulator does not know the numbers of Echo of Light and of Wisdom (1328198 and 1328206). They are in the game.
for _, id in ipairs({ 1311701, 1311703, 1311704, 1311705 }) do check("echo " .. id, (name(id) or ""):find("^Echo of ") ~= nil and tContains(ns.Class.procs[1].auras, id), true) end
-- For the picture.
for _, list in ipairs({ ns.Class.needs, ns.Class.extras, ns.Class.dots }) do for _, t in ipairs(list) do for _, part in ipairs(t.choices or { t }) do for _, id in ipairs(part.spells) do known[id] = true end end end end
auras = {} DB.ui.look = "circle" B.Dress() ns.Settings.Refresh() openPage("Ready")
report()

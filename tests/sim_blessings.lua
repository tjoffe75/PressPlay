-- class: PALADIN
-- Who gives which blessing: the plan, the words PallyPower uses, the big button and the window.
local DB, N, B, P, T, W, api = ns.DB, ns.Needs, ns.BigButton, ns.Blessings, ns.PallyPower, ns.BlessingsWindow, ns.Game
local function name(id) return C_Spell.GetSpellName(id) end
local function unit() return B.action:GetAttribute("unit1") end
-- What is sent, and the clock.
local sent, lead, later = {}, {}, {}
api.TellAddons = function(text) sent[#sent + 1] = text end
IsInGroup = function() return #group > 0 end
UnitIsGroupLeader = function(u) return lead[u] == true end UnitIsGroupAssistant = function() return false end
local After = C_Timer.After
local function wait() for _ = 1, 60 do local all = later if #all == 0 then return end later = {} for _, fn in ipairs(all) do fn() end end end
local function said() wait() local text = table.concat(sent, "; ") wipe(sent) return text end
C_Timer.After = function(_, fn) later[#later + 1] = fn end
local function add(who, class) group[#group + 1] = { unit = "party" .. #group + 1, name = who:match("%a+"), full = who, class = class, level = 60, has = {}, mine = {} } return group[#group] end
known = {} for _, need in ipairs(ns.Class.needs) do for _, c in ipairs(need.choices or {}) do known[c.spells[1]] = true end end
auras[465] = true B.Dress()
check("alone: nothing is sent", said(), "")
local anna, bo, gorm, mia = add("Anna Ljung", "PALADIN"), add("Bo Ek", "PALADIN"), add("Gorm Sten", "WARRIOR"), add("Mia Ros", "MAGE")
-- Nothing agreed: it picks by itself, as before.
check("nothing agreed", P.Agreed("party3", "WARRIOR"), nil) refresh()
-- Somebody comes into the group.
T.frame:GetScript("OnEvent")(T.frame, "GROUP_JOINED")
check("it tells all, and asks", said(), "SELF 101010nnnnnn@nnnnnnnnn; ASELF 10101010101010@0; FREEASSIGN NO | SYMCOUNT 0 | COOLDOWNS:n:n:n:n; REQ")
-- Only what is new for the others is sent.
local function event(...) T.frame:GetScript("OnEvent")(T.frame, ...) return said() end
check("a loading screen: nothing is sent", event("PLAYER_ENTERING_WORLD", false, false), "")
check("after a reload: it tells all, and asks", event("PLAYER_ENTERING_WORLD", false, true):find("^SELF .*REQ$"), 1)
check("no new spell: nothing is sent", event("SPELLS_CHANGED"), "") known[19850] = true
check("a better blessing: the others are told", event("SPELLS_CHANGED"), "SELF 201010nnnnnn@nnnnnnnnn; ASELF 10101010101010@0")
check("once", event("SPELLS_CHANGED"), "") known[19850] = nil event("SPELLS_CHANGED")
T.Hear("Anna Ljung-Here", "REQ") T.Hear("Bo Ek", "REQ") check("many ask: one answer", select(2, said():gsub("SELF 1", "")), 2)
T.Hear("Me Myself", "ASSIGN Me Myself 1 3") check("its own echo is nothing", P.IsSet("Me Myself"), false)
check("not known yet", P.Row("Anna Ljung").told, nil) check("not the leader: not hers", P.MayChange("Anna Ljung"), false)
T.Hear("Anna Ljung", "SELF 71nnnnnnnnnn@11n3nnnnn") T.Hear("Anna Ljung", "ASELF 70nn10nnnnnnnn@3") T.Hear("Anna Ljung", "FREEASSIGN NO | SYMCOUNT 12 | COOLDOWNS:n:n:n:n")
local a = P.Row("Anna Ljung")
check("what Anna gives", a.classes.WARRIOR .. a.classes.ROGUE .. tostring(a.classes.PRIEST) .. a.classes.DRUID, "wisdomwisdomnilkings") check("her aura", a.aura, "concentration")
check("what she knows", tostring(P.Knows("Anna Ljung", "blessing", "wisdom")) .. tostring(P.Knows("Anna Ljung", "blessing", "kings")), "truefalse")
check("what nobody has told is a yes", P.Knows("Bo Ek", "blessing", "kings"), true)
-- Who may change what.
T.Hear("Anna Ljung", "ASSIGN Me Myself 1 3") check("anybody may not change mine", P.IsSet("Me Myself"), false)
lead.party1 = true T.Hear("Anna Ljung", "ASSIGN Me Myself 1 3") check("the leader may", P.Row("Me Myself").classes.WARRIOR, "kings") check("and it is saved", DB.char.blessings.classes.WARRIOR, "kings")
T.Hear("Anna Ljung", "PASSIGN Me Myself@2n1nnnnnn") check("a whole row", P.Row("Me Myself").classes.WARRIOR .. P.Row("Me Myself").classes.PRIEST, "mightwisdom") check("none is none", P.Row("Me Myself").classes.ROGUE, nil)
T.Hear("Anna Ljung", "NASSIGN Me_Myself 1 Gorm_Sten 1@Me_Myself 7 Mia_Ros 3") check("single players", P.Row("Me Myself").people["Gorm Sten"] .. P.Row("Me Myself").people["Mia Ros"], "wisdomkings")
T.Hear("Anna Ljung", "NASSIGN Me_Myself 7 Mia_Ros 0") check("and back", P.Row("Me Myself").people["Mia Ros"], nil)
T.Hear("Anna Ljung", "AASSIGN Me Myself 2") check("my aura is the one in the settings", DB.char.choice.aura, "retribution")
T.Hear("Anna Ljung", "MASSIGN Me Myself 2") check("all classes", P.Row("Me Myself").classes.SHAMAN, "might")
T.Hear("Anna Ljung", "CLEAR SKIP") check("cleared", P.IsSet("Me Myself") or P.IsSet("Anna Ljung"), false) check("the aura stays", DB.char.choice.aura, "retribution")
T.Hear("Anna Ljung", "CLEAR") check("and the auras too", DB.char.choice.aura, nil)
for _, text in ipairs({ "", "SELF", "ASSIGN", "ASSIGN x", "ASSIGN Me Myself 99 1", "PASSIGN x", "NASSIGN x y", "MASSIGN", "AASSIGN", "HELLO", "SELF @", "ASELF x@y", "\1\2" }) do T.Hear("Anna Ljung", text) end
check("nonsense does nothing", P.IsSet("Me Myself"), false)
lead.party1 = nil said()
-- The big button gives what is agreed.
auras = { [465] = true, [19740] = true } T.Hear("Bo Ek", "REQ") lead.party2 = true
local function gives(who) for _, m in ipairs(group) do m.far = m ~= who end refresh() return armed() end
T.Hear("Bo Ek", "PASSIGN Me Myself@1nnn2nnnn") check("agreed: Wisdom for warriors", gives(gorm), 19742)
gorm.mine[name(19740)] = true check("my other one is replaced", gives(gorm), 19742) gorm.mine = { [name(19742)] = true } check("done", gives(gorm), nil)
check("nothing for mages", gives(mia), nil) T.Hear("Bo Ek", "NASSIGN Me_Myself 7 Mia_Ros 3") check("but for Mia", gives(mia), 20217)
T.Hear("Bo Ek", "ASSIGN Me Myself 5 1") refresh() check("for me too: what paladins get", armed(), 19742) check("on me", unit(), "player") auras[19740] = nil auras[19742] = true
-- A whole class at once.
gorm.mine = {} local more = { add("Ulf A", "WARRIOR"), add("Siv B", "WARRIOR") } for _, m in ipairs(group) do m.far = m.class ~= "WARRIOR" end
refresh() check("three warriors, no symbols: one by one", armed(), 19742) known[25894], bags[21177] = true, 9 refresh()
check("with symbols: all at once", armed(), 25894) check("on one of them", unit(), "party3") check("says so", N.Read(ns.Class.needs)[2].progress, LOCALIZED_CLASS_NAMES_MALE.WARRIOR .. "  ·  3 left")
ns.GroupBuffs.Cast(25894) refresh() check("just given: those it missed get it one by one", armed(), 19742) ns.GroupBuffs.Forget() refresh() check("again later", armed(), 25894)
gorm.mine[name(25894)] = true refresh() check("only two left: one by one", armed(), 19742) check("the one for all counts", unit(), "party5")
known[25894], bags[21177] = nil, nil lead.party2 = nil table.remove(group) table.remove(group) for _, m in ipairs(group) do m.far = nil end
-- Share out.
P.Forget() said() auras = {} for _, one in ipairs({ "Anna Ljung", "Bo Ek" }) do T.Hear(one, "SELF 101010nnnnnn@nnnnnnnnn") T.Hear(one, "ASELF 10101010101010@0") end
T.Hear("Anna Ljung", "PASSIGN Anna Ljung@222222222") P.Share() local mine = P.Row("Me Myself").classes
check("I only share out my own, not what Anna has", mine.WARRIOR .. mine.PRIEST, "kingswisdom") check("Anna keeps hers", P.Row("Anna Ljung").classes.WARRIOR, "might") check("Bo has nothing", P.IsSet("Bo Ek"), false)
lead.player = true T.Hear("Bo Ek", "SELF 10nnnnnnnnnn@nnnnnnnnn") P.Share() local list = P.Paladins() check("as the leader: all three", #list == 3 and P.IsSet("Anna Ljung") and P.IsSet("Bo Ek"), true)
for _, class in ipairs(P.CLASSES) do local seen = {} for _, who in ipairs(list) do local key = P.Row(who).classes[class] if key then check(class .. ": nobody the same", seen[key], nil) seen[key] = true end end end
check("who only knows Wisdom gives that", P.Row("Bo Ek").classes.MAGE, "wisdom") check("and nothing to warriors", P.Row("Bo Ek").classes.WARRIOR, nil)
local auraSeen = {} for _, who in ipairs(list) do auraSeen[P.Aura(who) or "x"] = true end check("three auras", auraSeen.x == nil and auraSeen.devotion, true)
-- The leader decides also for one who has neither addon, and says it in the chat.
local chat = {} api.TellGroup = function(text) chat[#chat + 1] = text end
for _, who in ipairs(list) do P.Clear(who) P.SetAura(who, nil) end P.Row("Bo Ek").told = nil P.Row("Bo Ek").knows = nil check("without addon: the leader may", P.MayChange("Bo Ek"), true)
P.Step("Bo Ek", "WARRIOR") P.Step("Bo Ek", "WARRIOR") P.Step("Bo Ek", "PRIEST") P.Step("Bo Ek") P.StepPerson("Bo Ek", "MAGE", "Mia Ros") P.Say()
check("one line, without classes that are not there", table.concat(chat, "|"), "Bo Ek - Wisdom: Mia Ros; Might: " .. LOCALIZED_CLASS_NAMES_MALE.WARRIOR .. "; Aura: Devotion")
for _, class in ipairs(P.CLASSES) do P.Row("Bo Ek").classes[class] = "might" end for i = 1, 30 do add("Long Longername" .. i, "MAGE") P.Row("Bo Ek").people["Long Longername" .. i] = "kings" end
wipe(chat) P.Say() check("never longer than the game sends", #chat[1], 255)
for i = 1, 30 do P.Row("Bo Ek").people["Long Longername" .. i] = nil group[#group - i + 1].full = ("\195\165"):rep(20) .. i P.Row("Bo Ek").people[group[#group - i + 1].full] = "kings" end
for cut = 0, 1 do wipe(chat) group[#group].full = ("x"):rep(cut) .. group[#group].full P.Row("Bo Ek").people[group[#group].full] = "kings" P.Say() check("no half letter at the end", chat[1]:find("[\195]$"), nil) end for _ = 1, 30 do table.remove(group) end P.Clear("Bo Ek") P.SetAura("Bo Ek", nil) P.Row("Bo Ek").told = true T.Hear("Bo Ek", "SELF 10nnnnnnnnnn@nnnnnnnnn")
lead.player = nil P.Step("Bo Ek", "WARRIOR") P.StepPerson("Bo Ek", "MAGE", "Mia Ros") check("not the leader: nothing happens", P.IsSet("Bo Ek"), false) lead.player = true
-- The window.
P.Clear("Me Myself") P.Clear("Anna Ljung") P.Clear("Bo Ek") said() W.Toggle() local f = W.frame
check("it opens", f:IsVisible(), true) check("a row for each paladin", f.Rows[3]:IsShown() and not f.Rows[4], true) check("you first", f.Rows[1].Name:GetText(), "You") check("who hears it", f.Rows[2].Note:GetText(), "Connected")
local cell = f.Rows[1].Cells[1] check("nothing agreed: pale", cell.Icon:IsShown() and cell.Icon:GetAlpha() < 0.5, true)
cell:Click() check("a click: another one", P.Row("Me Myself").classes.WARRIOR, "kings") check("the rest stays as it was given", P.Row("Me Myself").classes.PRIEST, "wisdom") check("bright now", cell.Icon:GetAlpha(), 1)
check("the others are told", said(), "PASSIGN Me Myself@221322113; ASSIGN Me Myself 1 3")
cell:Click() check("after the last: nothing", P.Row("Me Myself").classes.WARRIOR, nil) cell:Click() cell:Click() check("many clicks, one message", said(), "ASSIGN Me Myself 1 2")
f.Rows[3].Cells[3]:Click() check("as the leader: Bo too", P.Row("Bo Ek").classes.PRIEST, "wisdom") check("Bo is told", said(), "ASSIGN Bo Ek 3 1")
f.Rows[3].Cells[3]:Click() check("only what Bo knows", P.Row("Bo Ek").classes.PRIEST, nil)
f.Rows[1].Cells[10]:Click() said()
cell:Click("RightButton") local people = PressPlayBlessingsPeople check("a right-click: the players", people:IsVisible() and people.Rows[1].Name:GetText(), "Gorm Sten")
said() people.Rows[1]:Click() check("Gorm gets another", P.Row("Me Myself").people["Gorm Sten"], "wisdom") check("told", said():find("NASSIGN Me_Myself 1 Gorm_Sten 1", 1, true) ~= nil, true) check("it is seen in the cell", cell.More:GetText(), "+1")
cell:Click("RightButton") check("again: closed", people:IsVisible(), false) f.Rows[1].Cells[2]:Click("RightButton") check("no rogue here: nothing opens", people:IsVisible(), false)
lead.player = nil local was = P.Row("Bo Ek").classes.MAGE f.Rows[3].Cells[7]:Click() check("not the leader: Bo decides", P.Row("Bo Ek").classes.MAGE, was)
T.Hear("Bo Ek", "FREEASSIGN YES | SYMCOUNT 0 | COOLDOWNS:n:n:n:n") check("Bo lets everybody", P.MayChange("Bo Ek"), true)
f.Clear:Click() check("clear: mine is gone", P.IsSet("Me Myself"), false) check("told", said(), "NASSIGN Me_Myself 1 Gorm_Sten 0; PASSIGN Me Myself@nnnnnnnnn") check("pale again", cell.Icon:GetAlpha() < 0.5, true)
wipe(chat) f.Share:Click() f.Say:Click() check("said by the button", #chat > 0, true) check("share: mine is set", P.IsSet("Me Myself"), true) said()
B.EnterCombat() ns.Classes.Tell("Hide") check("closed in combat", f:IsVisible(), false) W.Toggle() f:Hide() B.LeaveCombat() f:Hide()
-- The button, and the word.
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress() check(look .. ": the button is there", B.side:IsVisible(), true) end
SlashCmdList.PRESSPLAY("blessings") check("/pp blessings", f:IsVisible(), true) W.Toggle()
-- Saved, and gone with the group.
DB.char.blessings = { classes = { WARRIOR = "x", MAGE = "kings" }, people = 7 } check("odd saved data", tostring(P.Row("Me Myself").classes.WARRIOR) .. P.Row("Me Myself").classes.MAGE, "nilkings")
local all = group group = {} T.frame:GetScript("OnEvent")(T.frame, "GROUP_LEFT") check("the group is gone: so is the plan", P.IsSet("Me Myself"), false) group = all
-- A raid, for the time it takes, and the picture.
C_Timer.After = After group = {} local kinds = P.CLASSES for i = 1, 39 do add(("P%s Q"):format(string.char(64 + i % 26 + 1) .. i), kinds[i % 9 + 1]).unit = "raid" .. i end
-- As in a raid: at the highest rank, and most have what they are to have. Alone it picks, then it is agreed.
local function timed() local t = debugprofilestop() for _ = 1, 200 do refresh() end return (debugprofilestop() - t) / 200 end
for _, need in ipairs(ns.Class.needs) do for _, c in ipairs(need.choices or {}) do for _, id in ipairs(c.spells) do known[id] = true end end end
local free = timed() for _, class in ipairs(P.CLASSES) do P.Row("Me Myself").classes[class] = "might" end local set = timed()
for i, m in ipairs(group) do if i > 5 then m.mine[name(19740)] = true end end local most = timed()
note = (" | raid of 40: nothing agreed %.3f ms, agreed %.3f ms, most have it %.3f ms"):format(free, set, most) P.Clear("Me Myself")
-- The first two are the worst there is, and last one click each. This is what it is like from then on.
check("quick in a raid", most < 1, true)
group = {} add("Anna Ljung", "PALADIN") add("Bo Ek", "PALADIN") add("Gorm Sten", "WARRIOR") add("Mia Ros", "MAGE") add("Ida Berg", "PRIEST")
lead.player = true T.Hear("Anna Ljung", "SELF 101010nnnnnn@nnnnnnnnn") P.Row("Bo Ek").told = nil P.Clear("Bo Ek") P.Share() P.Row("Me Myself").people["Gorm Sten"] = "kings"
DB.ui.look = "circle" DB.ui.y = -230 B.Dress() W.Toggle()
check("the words fit in the window", f.Help:GetStringWidth() < f:GetWidth() - 32, true)
report()

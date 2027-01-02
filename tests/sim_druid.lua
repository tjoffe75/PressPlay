-- class: DRUID
-- Forms: the ring, what waits in a form, and which dots are there in which form and for a friend.
local G, DB, B, Q, D, S, F, class = ns.Game, ns.DB, ns.BigButton, ns.SmallButtons, ns.Dots, ns.DotSets, ns.Forms, ns.Class
local form, foe, friend = 0, false, false
G.InForm = function(id) if form then return id == form end end
G.IsFoe = function(u) return u == "target" and foe end G.IsFriend = function(u) return u == "target" and friend end
local function go(to) form = to local w = D.watch if w:IsEventRegistered("UPDATE_SHAPESHIFT_FORM") then w:GetScript("OnEvent")(w, "UPDATE_SHAPESHIFT_FORM") end refresh() end
known = { [1126] = true, [5232] = true, [467] = true, [5487] = true, [9634] = true, [768] = true, [783] = true }
-- The big button: Mark, then Thorns. In a form it does not ask.
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress() go(0)
  local f = B.look.frame local words = look == "bar" and f.Action.Over or f.Note
  auras = {} refresh() check(look .. ": Mark first", armed(), 5232) check(look .. ": it asks", words:GetText(), look == "bar" and "Next" or "Press to cast")
  for _, id in ipairs({ 768, 9634, 5487, 783 }) do go(id)
    check(look .. ": in a form it says so " .. id, words:GetText(), look == "bar" and "In a form" or "Not in this form")
    local states, following = ns.Needs.Read(class.needs) check(look .. ": and is calm", ns.Style.StateColor(states[1], following), "empty")
  end
  auras[5232] = true go(768) check(look .. ": Thorns waits too", ns.Needs.Read(class.needs)[2].calm, true) go(0) check(look .. ": out of it, Thorns", armed(), 467)
  auras[467] = true refresh() check(look .. ": all done", B.label, "Ready")
  -- It ends soon: that waits too.
  local Has = G.HasAura G.HasAura = function(id) return auras[id] == true, -1 end refresh() check(look .. ": ends soon: again", armed(), 5232)
  go(768) check(look .. ": ends soon in a form: quiet", armed(), nil) check(look .. ": and ready", B.label, "Ready") G.HasAura = Has go(0)
end
-- The group: one by one, or all at once, but not from a form.
local function add(name, c) local m = { unit = "party" .. #group + 1, name = name, class = c, level = 60, has = {} } group[#group + 1] = m return m end
add("Anna", "PRIEST") refresh() check("the next one", B.action:GetAttribute("unit1") or B.action:GetAttribute("unit"), "party1") check("gets Mark", armed(), 5232)
go(768) check("not from a form", armed(), nil) go(0) add("Bo", "MAGE") add("Gorm", "ROGUE") known[21849], bags[17021] = true, 4 refresh()
check("three without it: the one for all", armed(), 21849) bags[17021] = 0 refresh() check("no berries: one by one", armed(), 5232) group = {} refresh()
-- The small buttons.
local function small(key) for _, b in ipairs(Q.column) do if b.need.key == key then return b end end end
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress()
  go(9634) check(look .. ": in Dire Bear", small("bear").mark, "accent") check(look .. ": the best bear", small("bear"):GetAttribute("spell1"), 9634) check(look .. ": not in Cat", small("cat").mark, nil)
  go(5487) check(look .. ": the first bear counts", small("bear").mark, "accent") B.EnterCombat() go(768) check(look .. ": changed in a fight", small("cat").mark, "accent") check(look .. ": bear no more", small("bear").mark, nil)
  go(nil) check(look .. ": the game does not tell: as it was", small("cat").mark, "accent") check(look .. ": also the form", F.Now(), "cat") B.LeaveCombat() go(0) check(look .. ": none", F.Now(), "none")
  check(look .. ": Moonkin only when learned", small("moonkin"):IsVisible(), false)
end
-- The dots.
for _, dot in ipairs(class.dots) do known[dot.spells[1]] = true end
local asked, Add = {}, ns.AuraWatch.Add ns.AuraWatch.Add = function(c, key, filter, ...) asked[key] = filter Add(c, key, filter, ...) end
D.place, D.pages, D.containers, D.mine, D.looks, D.lacks, D.examples, D.spots = nil, {}, {}, {}, {}, {}, {}, {}
DB.ui.look = "circle" B.Dress() ns.AuraWatch.Add = Add
check("mine on a friend", asked.rejuvenation, "HELPFUL|PLAYER") check("anybody's Faerie Fire", asked.faerie, "HARMFUL") check("my Rake", asked.rake, "HARMFUL|PLAYER")
local function seen() local list = {} for key, page in pairs(D.pages) do if page:GetAlpha() > 0 then list[#list + 1] = key end end return table.concat(list, " ") end
local function inSet(key) local list = {} for _, set in ipairs(S.All()) do if set.key == key then for _, p in ipairs(set.places) do list[#list + 1] = p.dot.key end end end return table.concat(list, " ") end
check("outside the forms", inSet("none"), "moonfire swarm faerie") check("cat", inSet("cat"), "rake rip faerie") check("bear", inSet("bear"), "lacerate roar faerie") check("a friend", inSet("friend"), "rejuvenation regrowth")
for _, way in ipairs({ "icons", "bars" }) do DB.ui.dots = way B.Dress()
  foe, friend = false, false go(0) check(way .. ": no target", seen(), "") foe = true go(0) check(way .. ": an enemy", seen(), "none")
  B.EnterCombat() for id, key in pairs({ [768] = "cat", [5487] = "bear", [9634] = "bear", [24858] = "none", [783] = "none" }) do go(id) check(way .. ": form " .. id, seen(), key) end
  go(768) form = nil go(nil) check(way .. ": the game does not tell", seen(), "cat") B.LeaveCombat()
  foe, friend = false, true go(0) check(way .. ": a friend", seen(), "friend") go(768) check(way .. ": a friend, as a cat", seen(), "") go(0)
  check(way .. ": a place for each", D.lacks[way].rake:IsShown() and D.lacks[way].faerie_cat:IsShown() and D.lacks[way].regrowth:IsShown(), true) check(way .. ": the number", D.looks[way].lacerate.Count ~= nil, true)
end
DB.ui.dots = "icons" known[9492], known[1822] = true, nil B.Dress() local a, b = D.spots.rip:GetCenter(), D.spots.faerie_cat:GetCenter() local mid = D.place:GetCenter()
check("two in a set: around the middle", math.abs((a + b) / 2 - mid) < 0.1, true) known[1822] = true B.Dress()
-- The settings show the set of what is changed.
go(768) ns.Settings.Toggle() openPage("Controls") local function icon(key) for _, c in ipairs(settingsParts()) do if c.dot and c.dot.key == key then return c end end end
local function ex(id) local f = D.examples.icons[id] return f ~= nil and f:IsVisible() end
check("the form I am in", ex("rip") and not ex("moonfire"), true) icon("moonfire"):Click() check("another set, without it", ex("swarm") and not ex("moonfire") and not ex("rip"), true) icon("moonfire"):Click() check("and back", ex("moonfire"), true)
icon("faerie"):Click() check("gone in every form", ex("faerie") or ex("faerie_cat"), false) check("also while playing", D.lacks.icons.faerie_bear:IsShown(), false) icon("faerie"):Click()
icon("regrowth"):Click() check("for a friend", ex("rejuvenation") and not ex("regrowth"), true) icon("regrowth"):Click() ns.Settings.Toggle() check("closed: gone", ex("rejuvenation"), false)
go(0)
-- What is in the lists is in the game.
for _, list in ipairs({ class.holds, class.dots, class.extras }) do for _, x in ipairs(list) do for _, id in ipairs(x.spells) do check(x.key .. " " .. id, nameOf(id), x.name:gsub("^Bear", id == 9634 and "Dire Bear" or "Bear") .. "") end end end
local NAMED = { [408248] = true } for _, proc in ipairs(class.procs) do if not NAMED[proc.talent[1]] then check("proc " .. proc.key, C_Spell.GetSpellName(proc.auras[1]), proc.name) end end
local listed = {} for i = 1, GetNumBindings() do listed[GetBinding(i) or 0] = true end
for _, k in ipairs(ns.Keys.list) do check(k:GetName() .. " is in the menu", listed["CLICK " .. k:GetName() .. ":LeftButton"], true) end
for _, list in ipairs({ class.holds, class.dots, class.extras }) do for _, x in ipairs(list) do known[x.spells[1]] = true end end for _, x in ipairs(class.procs) do known[x.talent[1]] = true end
auras = {} DB.ui.look = "circle" B.Dress() go(0) ns.Settings.Toggle() openPage("Controls") report()

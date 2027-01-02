-- class: HUNTER
-- What only a hunter has: the aspects, a pet that can die, and arrows.
local DB, B, Q, class = ns.DB, ns.BigButton, ns.SmallButtons, ns.Class
local by = {} for _, n in ipairs(class.needs) do by[n.key] = n end
local dead = false ns.Game.PetDead = function() return pet and dead end
known = { [13163] = true } refresh() check("level 4: Monkey", armed(), 13163)
known[13165], known[14318] = true, true refresh() check("then the Hawk, in its highest rank", armed(), 14318)
auras[5118] = true refresh() check("running: nobody nags", armed(), nil) auras[5118] = nil auras[14318] = true
known[19506] = true refresh() check("Trueshot Aura", armed(), 19506) auras[19506] = true
-- The pet.
known[883], known[982] = true, true refresh() check("no pet: call it", armed(), 883)
local function small(key) for _, b in ipairs(Q.column) do if b.need.key == key then return b end end end
local b = small("pet") check("small: call, or revive", b:GetAttribute("macrotext1"), "/cast [@pet,dead] Revive Pet; Call Pet") check("small: always revive", b:GetAttribute("spell2"), 982)
pet = true refresh() check("there: nothing more", armed(), nil) check("small: lit", b.there, true)
dead = true refresh() check("dead: revive it", armed(), 982) check("it says so", B.label, "Revive Pet") check("small: grey", b.there, false)
pet = false refresh() check("gone, and still dead", armed(), 982) check("small: the same", b:GetAttribute("spell1"), 982)
pet, dead = true, false refresh() check("alive again", armed(), nil) pet = false refresh() check("away: call it", armed(), 883)
known[415370] = true refresh() check("Lone Wolf: no pet wanted", armed(), nil) known[415370] = nil
pet = true
-- The aspects, one for each click.
local a = small("aspects") known[5118] = true refresh()
check("left: the Hawk", a:GetAttribute("spell1"), 14318) check("right: the Cheetah", a:GetAttribute("spell2"), 5118)
-- Arrows: what is on.
local ammo = 2512 local worn = ns.Game.Worn ns.Game.Worn = function() return ammo end known[75] = true bags[2512], bags[3030] = 1200, 150
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress() local c = B.looks[look].frame.Counter
  check(look .. ": how many", c.Text:GetText(), "1200") local red = select(2, c.Text:GetTextColor())
  if look ~= "bar" then check(look .. ": room for four digits", c.Text:GetRight() <= c:GetRight() and c:GetRight() < B.action:GetLeft() + 6, true) end
  ammo = 3030 refresh() check(look .. ": others on", c.Text:GetText(), "150") check(look .. ": few left is red", select(2, c.Text:GetTextColor()) < 0.4, true)
  ammo = nil refresh() check(look .. ": nothing on", c.Text:GetText(), "0") ammo = 2512 refresh() check(look .. ": as before", select(2, c.Text:GetTextColor()), red)
end
for _, hold in ipairs(class.holds) do for _, id in ipairs(hold.spells) do check("hold " .. id, C_Spell.GetSpellName(id), hold.name) end end
for _, proc in ipairs(class.procs) do for _, id in ipairs(proc.auras) do check("proc " .. id .. " is in the game", C_Spell.GetSpellName(id) ~= nil, true) end end
local listed = {} for i = 1, GetNumBindings() do listed[GetBinding(i) or 0] = true end
for _, k in ipairs(ns.Keys.list) do check(k:GetName() .. " is in the menu", listed["CLICK " .. k:GetName() .. ":LeftButton"], true) end
check("number of keys", #ns.Keys.list, 4)
for _, id in ipairs({ 1499, 1513, 24335, 1130, 1978, 6991, 19552, 415405, 1495, 19306 }) do known[id] = true end
DB.ui.look = "circle" B.Dress() ns.Settings.Toggle() openPage("Alerts")
report()

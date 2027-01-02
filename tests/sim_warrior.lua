-- class: WARRIOR
-- Battle Shout, which only rage pays for and which is cast in a fight too, and the stances.
local G, DB, B, Q, class, F = ns.Game, ns.DB, ns.BigButton, ns.SmallButtons, ns.Class, ns.FightBuff
local poor, hides, ends, now = false, false, nil, 1000 local Time = GetTime GetTime = function() return now end
G.TooPoor = function() return poor end G.AurasHidden = function() return hides end G.AuraEnds = function() return ends end
known = { [6673] = true, [5242] = true } refresh()
check("rage: shout, in the highest rank", armed(), 5242) check("it says so", B.label, "Battle Shout")
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look poor = true B.Dress()
  local f = B.look.frame local words = look == "bar" and f.Action.Over or f.Note
  check(look .. ": no rage, and it says so", words:GetText(), look == "bar" and "No rage" or "Needs rage")
  -- In a fight the button stays.
  poor, ends = false, nil B.EnterCombat() check(look .. ": it can be seen in a fight", B.holder:GetAlpha(), 1) check(look .. ": and casts", armed(), 5242)
  check(look .. ": missing", words:GetText(), look == "bar" and "Next" or "Press to cast") check(look .. ": its icon", (f.Action or f).Icon:IsShown(), true)
  hides = true F.Cast(5242) check(look .. ": on after a cast", words:GetText(), "Is on") now = now + 165 refresh() check(look .. ": still on", words:GetText(), "Is on")
  now = now + 6 refresh() check(look .. ": soon over, cast again", words:GetText() ~= "Is on", true) hides = false B.LeaveCombat()
  auras[5242], ends = true, now + 100 refresh() check(look .. ": on, all done", armed(), nil) B.EnterCombat() hides = true check(look .. ": on when the fight began", words:GetText(), "Is on")
  check(look .. ": still armed", armed(), 5242) now = now + 95 refresh() check(look .. ": over", words:GetText() ~= "Is on", true) hides = false B.LeaveCombat() auras[5242] = nil
end
refresh() check("its name after all this", B.label, "Battle Shout")
-- It ends soon, and there is no rage: it waits.
local Has = G.HasAura G.HasAura = function(id) return id == 5242, -1 end poor = false refresh() check("ends soon: again", armed(), 5242)
poor = true refresh() check("ends soon and no rage: quiet", armed(), nil) G.HasAura = Has poor = false
-- Turned off: then the button waits as for everybody else.
DB.class.off.shout = true B.Dress() B.EnterCombat() check("turned off: dim in a fight", B.holder:GetAlpha() < 0.5, true) check("and does nothing", armed(), nil) B.LeaveCombat() DB.class.off.shout = nil
-- The stances.
local form = 2457 G.InForm = function(id) if form then return id == form end end
known[2457], known[71] = true, true
local function small(key) for _, b in ipairs(Q.column) do if b.need.key == key then return b end end end
for _, look in ipairs(DB.LOOKS) do DB.ui.look = look B.Dress() form = 2457 refresh()
  check(look .. ": in Battle", small("battle").mark, "accent") check(look .. ": not in Defensive", small("defensive").mark, nil) check(look .. ": both in color", small("battle").there and small("defensive").there, true)
  check(look .. ": the click", small("defensive"):GetAttribute("spell1"), 71) check(look .. ": not learned yet", small("berserker"):IsVisible(), false)
  B.EnterCombat() form = 71 refresh() check(look .. ": changed in a fight", small("defensive").mark, "accent") check(look .. ": and the other", small("battle").mark, nil)
  form = nil refresh() check(look .. ": the game does not tell: as it was", small("defensive").mark, "accent") B.LeaveCombat() form = 2457
end
-- What is in the lists is in the game.
for _, hold in ipairs(class.holds) do for _, id in ipairs(hold.spells) do check("hold " .. id, C_Spell.GetSpellName(id), hold.name) end end
for _, dot in ipairs(class.dots) do for _, id in ipairs(dot.spells) do check("dot " .. id, C_Spell.GetSpellName(id), dot.name) end end
for _, item in ipairs(class.openings) do for _, id in ipairs(item.press) do check("opening " .. id, C_Spell.GetSpellName(id), item.name) end end
-- Reckless Swings came to the game after the data of the simulator: Wowhead has it.
for _, proc in ipairs(class.procs) do if proc.key ~= "swings" then check("power " .. proc.key, C_Spell.GetSpellName(proc.auras[1]), proc.name) end end
local listed = {} for i = 1, GetNumBindings() do listed[GetBinding(i) or 0] = true end
for _, k in ipairs(ns.Keys.list) do check(k:GetName() .. " is in the menu", listed["CLICK " .. k:GetName() .. ":LeftButton"], true) end
check("number of keys", #ns.Keys.list, 3)
GetTime = Time
for _, list in ipairs({ class.holds, class.dots, class.extras }) do for _, x in ipairs(list) do known[x.spells[1]] = true end end
for _, x in ipairs(class.openings) do known[x.press[1]] = true end for _, x in ipairs(class.procs) do known[x.talent[1]] = true end
DB.ui.look = "circle" B.Dress() ns.Settings.Toggle() openPage("Alerts") report()

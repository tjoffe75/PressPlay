-- class: PRIEST
-- Spells with a small button of their own, such as Fear Ward: in every look, grey until they are ready, also in a fight.
local B, Q, DB, api = ns.Button, ns.SmallButtons, ns.DB, ns.Needs.api
known = { [6346] = true } local wait = {}
api.Cooling = function(id) return wait[id] end
local later = {} C_Timer.NewTimer = function(s, fn) local t = { s = s, fn = fn } function t:Cancel() self.off = true end later[#later + 1] = t return t end
local by = {} for _, b in ipairs(Q.extras) do by[b.need.key] = b end
local ward, prayer = by.ward, by.prayer
local function grey(b) for _, l in pairs(B.looks) do local c = l.frame if c and c:IsShown() then for _, q in ipairs(c.Buttons or c.Extras) do if q.button == b then return q.Icon:IsDesaturated() end end end end end
for _, look in ipairs(DB.LOOKS) do
  DB.ui.look = look B.Dress()
  check(look .. ": learned, so it is there", ward:IsVisible(), true) check(look .. ": not learned, so not", prayer:IsVisible(), false)
  known[13908], known[19236] = true, true refresh() check(look .. ": learned now", prayer:IsVisible(), true)
  check(look .. ": ready", grey(ward), false) wait[6346] = 170 refresh() check(look .. ": it waits: grey", grey(ward), true) check(look .. ": the other does not", grey(prayer), false)
  wait[6346] = nil refresh() DB.class.hidden.ward = true B.Dress() check(look .. ": hidden by the player", ward:IsVisible(), false) DB.class.hidden.ward = nil
  known[13908], known[19236] = nil, nil refresh()
end
known[13908], known[19236] = true, true refresh()
check("left-click: on the target or on you", ward:GetAttribute("macrotext1"), "/cast [@target,help,nodead][@player] Fear Ward")
check("right-click: on you", ward:GetAttribute("spell2") .. ward:GetAttribute("unit2"), "6346player")
check("a heal for the player only, in the best rank", prayer:GetAttribute("spell1") .. prayer:GetAttribute("unit1"), "19236player") check("no right-click for it", prayer:GetAttribute("type2"), nil)
check("keys", PressPlayKey_ward:GetAttribute("macrotext1") ~= nil and PressPlayKey_prayer:GetAttribute("spell1"), 19236)
local n = #later wait[19236] = 600 refresh() refresh() check("one timer", #later, n + 1) check("for when it is ready", later[#later].s, 600.1)
B.EnterCombat() check("it still works in a fight", prayer:GetAttribute("spell1"), 19236) wait[19236] = nil later[#later].fn() check("ready in the fight: bright", grey(prayer), false) B.LeaveCombat()
local after = C_Timer.After local asked C_Timer.After = function(s, fn) asked = fn end wait[6346] = 180 Q.Cast(6346) C_Timer.After = after
check("looked at after the cast", asked ~= nil, true) asked() check("and grey", grey(ward), true)
check("two may not have one key", pcall(ns.Classes.Register, { token = "X", color = {}, needs = {}, extras = { ward.need, ward.need } }), false)
ns.Settings.Toggle() openPage("Controls") DB.ui.look = "circle" B.Dress()
report()

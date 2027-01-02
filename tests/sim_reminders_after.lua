-- class: PRIEST
-- A shield that leaves something behind, so that it cannot be had again for a while, such as Weakened Soul.
local B, R, DB, api = ns.Button, ns.Reminders, ns.DB, ns.Needs.api
local shield, now, hidden, left = 0, 1000, false, nil
local clock = GetTime GetTime = function() return now end
api.Shield = function() return shield end api.Cooling = function() return nil end
api.AurasHidden = function() return hidden end api.AuraEnds = function() return left end
local later = {} C_Timer.NewTimer = function(s, fn) local t = { s = s, fn = fn } function t:Cancel() self.off = true end later[#later + 1] = t return t end
local item = ns.Class.reminders[1]
known[17] = true DB.Proc(item.key).gauge = "off" B.Dress()
local ear = R.watch
check("the game is asked to tell who a cast is for", (ear:IsEventRegistered("UNIT_SPELLCAST_SENT")), true)
local gate = R.Look(item, 2)
local function open() return gate:IsVisible() and gate.Gauge:GetValue() == 0 end
local me = UnitName("player")
local function cast(target, spell) ear:GetScript("OnEvent")(ear, "UNIT_SPELLCAST_SENT", "player", target, "cast", spell or 17) R.Cast(spell or 17) end
B.EnterCombat() hidden = true R.Update() check("no shield in a fight: there", open(), true)
-- In the fight the game hides what is on the player, so our own cast is counted from.
cast("Anna") check("the shield went to somebody else: still there", open(), true)
cast(me, 589) check("another spell on the player: still there", open(), true)
cast(me) shield = 300 R.Update() check("with the shield: shut", open(), false)
now = 1005 shield = 0 R.Update() check("broken after five seconds: it cannot be cast, so not there", open(), false)
check("one timer, from the cast and fifteen seconds on", #later .. " " .. math.floor(later[#later].s + 0.5), "1 15")
now = 1015.2 later[#later].fn() check("after fifteen seconds: there", open(), true)
cast(me .. " Smith") now = 1017 R.Update() check("the name with a surname is the player too", open(), false) now = 1040 later[#later].fn() check("and there again", open(), true)
-- Outside the fight the game tells, also when another player gave the shield, and when it is taken away early.
hidden, left = false, 1050 R.Update() check("somebody else gave it: not there", open(), false)
hidden, left = true, nil R.Update() check("what was known before the fight still counts", open(), false)
hidden = false R.Update() check("taken away early: there", open(), true)
cast(me) check("the game is a little late to tell of it: not there", open(), false)
GetTime = clock report()

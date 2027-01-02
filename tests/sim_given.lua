-- class: WARLOCK
-- Who has the Soulstone, and for how long.
local G, B, Q, DB, api = ns.Given, ns.BigButton, ns.SmallButtons, ns.DB, ns.Game
local now, hidden, gave, sees = GetTime(), false, {}, true GetTime = function() return now end
local later = {} C_Timer.NewTimer = function(s, fn) local t = { s = s, fn = fn } function t:Cancel() self.off = true end later[#later + 1] = t return t end
api.AurasHidden = function() return hidden end api.Gave = function(unit) return gave[unit] end api.Sees = function() return sees end
local who = api.Who api.Who = function(unit) if unit == "player" then return UnitName("player") end return who(unit) end
local need for _, n in ipairs(ns.Class.needs) do if n.key == "soul" then need = n end end
known = { [693] = true } bags[5232] = 1 DB.Turn(need) B.Dress()
local function says() local a, b, c = G.Now(need) return a and a .. " " .. b .. (c and " soon" or "") end
check("nobody has it", says(), nil)
ns.CastTarget.Sent("Anna") G.Cast(686) check("another spell", says(), nil) G.Cast(20707) check("Anna has it", says(), "Anna 30")
local function part() for _, q in ipairs(B.look.frame and B.look.frame.Buttons or {}) do if q.button.need == need then return q end end end
B.look = B.looks.circle check("beside the button", part().Who:GetText() .. " " .. part().Left:GetText(), "Anna 30 min") check("to the right of it", part().Who:GetLeft() > part():GetRight(), true)
DB.ui.swap = true B.Dress() check("swapped: to the left", part().Who:GetRight() < part():GetLeft(), true) DB.ui.swap = false B.Dress()
now = now + 60 later[#later].fn() check("a minute later", part().Left:GetText(), "29 min")
hidden = true now = now + 1450 B.EnterCombat() G.Look() check("in a fight it is counted", says(), "Anna 5 soon") B.LeaveCombat() hidden = false
-- The group is looked at outside combat.
group = { { unit = "party1", name = "Anna", class = "PRIEST", level = 20, has = {} } }
sees = false G.Look() check("too far away to be seen: still hers", says(), "Anna 5 soon") sees = true G.Look() check("used: forgotten", says(), nil) check("nothing beside the button", part().Who:IsShown(), false)
gave.party1 = now + 1000 G.Look() check("found again after a reload", says(), "Anna 17") gave = {} G.Look()
ns.CastTarget.Sent("") G.Cast(20765) check("on the player", says(), "You 30") local t, b = {}, Q.list[#Q.list] GameTooltip.AddLine = function(_, l) t[#t + 1] = l end b:GetScript("OnEnter")(b) GameTooltip.AddLine = nil check("the tip", t[3], "You: 30 min left")
now = now + 1801 later[#later].fn() check("over", says(), nil) check("and no timer", later[#later].off or says() == nil, true)
ns.CastTarget.Sent("Anna Smith") G.Cast(20707) G.Look() check("a surname is the same player", says(), nil)
ns.CastTarget.Sent("Anna") G.Cast(20707) DB.ui.look = "bar" B.Dress()
local cell for _, c in ipairs(B.looks.bar.frame.Cells) do if c.button and c.button.need == need then cell = c end end check("in the bar", cell.Text:GetText(), "30 min")
DB.ui.look = "free" B.Dress() check("in Free", part().Who:IsVisible(), true) DB.ui.look = "circle" B.Dress()
report()

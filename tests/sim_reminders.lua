-- The reminder of a shield. What is let through by the gauge cannot be read, so look at the picture too.
local B, L, R, DB, api = ns.Button, ns.Alerts, ns.Reminders, ns.DB, ns.Needs.api
local shield, wait = 0, nil
api.Shield = function() return shield end api.Cooling = function() return wait end
local later = {} local real = C_Timer.NewTimer
C_Timer.NewTimer = function(s, fn) local t = { s = s, fn = fn } function t:Cancel() self.off = true end later[#later + 1] = t return t end
auras[1459] = true B.Dress() DB.Proc("barrier").gauge = "off" -- it has a test of its own
local item = ns.Class.reminders[1]
check("not learned: nothing is made", R.Look(item, 2), nil)
known[11426], known[400647] = true, true B.Dress()
local gate = R.Look(item, 2)
local function open() return gate:IsVisible() and gate.Gauge:GetValue() == 0 end
check("learned: it is made", gate ~= nil, true) check("not before the fight", gate:IsShown(), false)
B.EnterCombat() check("a fight without a shield: there", open(), true) check("it says what", gate.Look.Name:GetText() .. " " .. gate.Look.Time:GetText(), "Ice Barrier Missing")
shield = 400 R.Update() check("with a shield: shut", open(), false)
shield = 0 R.Update() check("broken: there again", open(), true)
-- Not while it cannot be cast.
wait = 30 R.Update() check("it waits: gone", open(), false) check("a timer looks when it is ready", later[#later].s, 30.1)
local n = #later R.Update() check("only one timer", #later, n)
wait = nil later[#later].fn() check("ready: there", open(), true)
wait = 30 R.Update() wait = nil R.Update() check("ready sooner: there, and no timer left", open() and later[#later].off, true)
B.LeaveCombat() check("after the fight: gone", open(), false)
-- The choices.
ns.Settings.Toggle() openPage("Alerts")
local icons = setmetatable({}, { __index = function(_, key) for _, c in ipairs(settingsParts()) do if c.item and c.group == 0 and c.item.key == key then return c end end end })
local function control(text) for _, c in ipairs(settingsParts()) do if c.text == text and c:IsVisible() then return c end end end
icons.barrier:Click() check("its own choices", control("Show it") ~= nil and control("Sound") == nil, true) check("an example", L.Spot(item, 2).Example:IsVisible(), true)
check("in the second group from the start", L.In(item, 2), true)
control("Show it").Buttons[2]:Click() check("the example alone is there", gate:IsShown(), false) ns.Settings.Toggle() check("always: also outside a fight", open(), true)
DB.Proc("barrier").off = true B.Dress() check("turned off", open(), false) B.EnterCombat() check("also in a fight", open(), false) B.LeaveCombat() DB.Proc("barrier").off = nil B.Dress()
known[11426] = nil B.Dress() check("another spec: gone", open(), false) known[11426] = true B.Dress() check("and back", open(), true)
DB.ui.hide.procs = true B.Dress() check("all off", open(), false) DB.ui.hide.procs = nil B.Dress()
-- The game's own answers, with what it hides in combat.
C_Timer.NewTimer = real
ns.Settings.Toggle() openPage("Alerts") icons.barrier:Click() report()

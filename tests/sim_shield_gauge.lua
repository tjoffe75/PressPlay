-- How much is left of a shield, as a ring or as arcs.
local B, L, R, G, DB, api = ns.Button, ns.Alerts, ns.Reminders, ns.ShieldGauge, ns.DB, ns.Needs.api
local shield = 0
api.Shield = function() return shield end
auras[1459] = true B.Dress() local item = ns.Class.reminders[1]
check("not learned: nothing is made", G.View(item, "ring", 2), nil)
known[11426], known[400647] = true, true B.Dress()
local ring = G.View(item, "ring", 2) check("a ring from the start", ring ~= nil, true) check("the arcs are not made", G.View(item, "arcs"), nil)
local function change(n) shield = n G.Changed() R.Update() end
local function left(view) local b = view.Look.Bar local _, top = b:GetMinMaxValues() return b:GetValue() .. "/" .. top .. " " .. tostring(view.Look.Amount:GetText()) end
-- Cast before the fight: how strong it was is remembered.
change(0) R.Cast(11426) change(800) check("not before the fight", ring:IsShown(), false)
B.EnterCombat() check("in the fight: full", left(ring), "800/800 800") check("it is let through", ring:IsVisible() and ring.Gauge:GetValue() > 0, true)
check("and Missing is not", R.Look(item, 2).Gauge:GetValue() > 0, true)
change(300) check("it has taken damage", left(ring), "300/800 300")
change(0) check("gone: shut", ring.Gauge:GetValue(), 0)
-- The game may tell of the shield before or after the cast.
R.Cast(11426) change(900) check("told after the cast", left(ring), "900/900 900")
change(200) shield = 700 G.Changed() R.Cast(11426) check("a new one while the old is up, told before the cast", left(ring), "700/700 700")
R.Cast(133) change(500) check("another spell changes nothing", left(ring), "500/700 500")
-- In a fight the numbers are hidden: they are kept and handed on, and never compared.
local real = ns.Needs.IsSecret local hidden = true ns.Needs.IsSecret = function(v) return hidden and type(v) == "number" and v < 10000 and v ~= 11426 or real(v) end
change(0) R.Cast(11426) change(600) check("hidden: the new one is full", left(ring), "600/600 600") change(100) check("hidden: and then less", left(ring), "100/600 100") hidden = false ns.Needs.IsSecret = real
B.LeaveCombat() check("after the fight: gone", ring:IsShown(), false)
-- The choices.
ns.Settings.Toggle() openPage("Alerts")
local icons = setmetatable({}, { __index = function(_, key) for _, c in ipairs(settingsParts()) do if c.item and c.group == 0 and c.item.key == key then return c end end end })
local function control(text) for _, c in ipairs(settingsParts()) do if c.text == text and c:IsVisible() then return c end end end
icons.fingers:Click() check("a proc has no such choice", control("Shield left"), nil) icons.barrier:Click()
local spot = L.Spot(item, 2) check("an example of the ring", G.Example(item, "ring", 2):IsVisible(), true) check("in the place of the other", spot.Example ~= nil and spot.Example:IsVisible(), false)
control("Shield left").Buttons[3]:Click() check("off: no ring", G.Example(item, "ring", 2):IsVisible(), false) check("but the reminder", spot.Example:IsVisible(), true) check("saved", DB.Proc("barrier").gauge, "off")
control("Shield left").Buttons[2]:Click() check("arcs", G.Example(item, "arcs"):IsVisible(), true) check("and the reminder", spot.Example:IsVisible(), true)
local function place() return G.View(item, "arcs"):GetParent() end
local cover for _, c in ipairs({ place():GetChildren() }) do if c:GetScript("OnDragStart") then cover = c end end
check("the largest arcs are not cut off", G.View(item, "arcs"):GetWidth() >= G.View(item, "arcs").Look.Bar:GetWidth() * DB.SCALES[#DB.SCALES], true)
local group for _, c in ipairs({ L.Place(2):GetChildren() }) do if c:GetScript("OnDragStart") then group = c end end
check("a group inside them can be dragged", group:GetFrameLevel() > cover:GetFrameLevel(), true)
check("the arcs can be dragged", cover:IsVisible(), true) cover:GetScript("OnDragStart")(cover) place():ClearAllPoints() place():SetPoint("CENTER", UIParent, "CENTER", 30, 40) cover:GetScript("OnDragStop")(cover)
check("their place is saved", math.floor(DB.ui.arcsX + 0.5) .. " " .. math.floor(DB.ui.arcsY + 0.5), "30 40")
ns.Settings.Toggle() check("closed: no example", G.Example(item, "arcs"):IsVisible(), false) check("and lets clicks through", cover:IsVisible(), false)
shield = 0 R.Cast(11426) change(800) B.EnterCombat() change(400)
local arcs = G.View(item, "arcs") check("arcs in the fight", left(arcs), "400/800 400") check("and no ring", ring:IsShown(), false) B.LeaveCombat()
-- Turned off and on again: what has happened meanwhile counts.
change(800) DB.Proc("barrier").off = true B.Dress() shield = 0 B.Dress() shield = 300 DB.Proc("barrier").off = nil B.Dress() B.EnterCombat()
check("turned on again: a smaller one is full", left(arcs), "300/300 300") B.LeaveCombat()
known[11426] = nil B.Dress() B.EnterCombat() check("another spec: gone", arcs:IsVisible(), false) B.LeaveCombat() known[11426] = true B.Dress()
check("odd data is mended", tostring(DB.Clean({ classes = { MAGE = { procs = { barrier = { gauge = "cube" } } } } }).classes.MAGE.procs.barrier.gauge), "nil")
DB.ui.theme = "light" check("a new theme", pcall(B.Dress), true) DB.ui.theme = "midnight"
DB.Reset() B.Dress() check("reset: a ring again", G.Choice(item), "ring") check("and the arcs are gone", place():IsShown(), false)
DB.Proc("barrier").gauge = "arcs" DB.ui.y = -250 B.Dress() ns.Settings.Toggle() openPage("Alerts") icons.barrier:Click() report()

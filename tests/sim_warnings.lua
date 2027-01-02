-- class: WARLOCK
-- A warning when the pet draws enemies to it in a group. And a shield that is only shown while it is there.
local W, L, B, DB, api = ns.Warnings, ns.Alerts, ns.Button, ns.DB, ns.Needs.api
local casts, grouped = true, true IsInGroup = function() return grouped end local real = api.PetCasts
check("a pet without the spell", real({ 3716 }), false)
local slots = {} GetPetActionInfo = function(i) return unpack(slots[i] or {}, 1, 7) end
slots[4] = { C_Spell.GetSpellName(3716), 1, false, false, true, true, 7809 } check("by itself, in any rank", real({ 3716 }), true) slots[4][6] = false check("not by itself", real({ 3716 }), false)
api.PetCasts = function() return casts end
local torment, shield = ns.Class.warnings[1], ns.Class.reminders[1]
known = {} B.Dress() check("no such pet: not there", W.Look(torment, 2) ~= nil and W.Look(torment, 2):IsVisible(), false)
known[697] = true B.Dress() local f = W.Look(torment, 2)
check("in a group: there", f:IsVisible(), true) check("it says what", f.Name:GetText() .. " " .. f.Time:GetText(), "Torment Is on")
local function event(name) W.watch:GetScript("OnEvent")(W.watch, name) end
casts = false event("PET_BAR_UPDATE") check("turned off: gone", f:IsVisible(), false) casts = true event("PET_BAR_UPDATE") check("on again", f:IsVisible(), true)
grouped = false event("GROUP_ROSTER_UPDATE") check("alone: gone", f:IsVisible(), false) grouped = true W.Update()
B.EnterCombat() check("also in a fight", f:IsVisible(), true) casts = nil W.Update() check("the game hides it: as it was", f:IsVisible(), true) B.LeaveCombat() casts = true
DB.Proc("torment").off = true B.Dress() check("turned off by the player", f:IsVisible(), false) check("then nothing is listened to", W.watch:IsEventRegistered("PET_BAR_UPDATE"), false) DB.Proc("torment").off = nil B.Dress()
-- The shield.
local strong = 0 api.Shield = function() return strong end B.EnterCombat()
check("no shield: nothing says so", ns.Reminders.Look(shield, 2), nil)
local ear = ns.Reminders.watch check("the pet is listened to", ear:IsEventRegistered("UNIT_SPELLCAST_SUCCEEDED"), true)
strong = 319 ear:GetScript("OnEvent")(ear, "UNIT_SPELLCAST_SUCCEEDED", "pet", "cast", 7812) local v = ns.ShieldGauge.View(shield, "ring", 2)
check("the pet gave one: how much", v.Look.Amount:GetText(), "319") strong = 100 ns.Reminders.Update() check("less now", v.Look.Bar:GetValue(), 100) check("of what it was", select(2, v.Look.Bar:GetMinMaxValues()), 319) B.LeaveCombat()
-- The settings.
ns.Settings.Toggle() openPage("Alerts")
local function icon(key) for _, c in ipairs(settingsParts()) do if c.item and c.group == 0 and c.item.key == key then return c end end end
local function control(text) for _, c in ipairs(settingsParts()) do if c.text == text and c:IsVisible() then return c end end end
local function words(text) for _, c in ipairs(settingsParts()) do for _, t in ipairs({ c:GetRegions() }) do if t.GetText and t:GetText() == text and t:IsVisible() then return true end end end return false end
icon("torment"):Click() check("no choices for a shield", control("Shield left") or control("Show it"), nil) check("its help", words(ns.Copy.warnHelp), true)
check("an example in the settings", L.Spot(torment, 2).Example:IsVisible(), true) check("and only that", f:IsVisible(), false)
icon("shield"):Click() check("the shield has", control("Shield left") ~= nil, true) check("its own help", words(ns.Copy.gaugeHelp), true) check("no Missing in the settings", L.Spot(shield, 2).Example, nil)
report()

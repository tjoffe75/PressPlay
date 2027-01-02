-- class: HUNTER
-- What lights up while a spell can be cast for a moment, and what should not be on in a fight.
local W, L, B, DB, G = ns.Signals, ns.Alerts, ns.BigButton, ns.DB, ns.Game
local bite, cheetah = ns.Class.openings[1], ns.Class.warnings[2] local cooling = false G.Cooling = function() return cooling and 3 or nil end
local function event(name) W.watch:GetScript("OnEvent")(W.watch, name) end
B.Dress() check("not learned: dark", W.Look(bite, 1) ~= nil and W.Look(bite, 1):IsVisible(), false)
known[1495], known[14269] = true, true B.Dress() local f = W.Look(bite, 1) check("learned: dark", f:IsVisible(), false)
local played = 0 PlaySoundFile = function() played = played + 1 end DB.Proc("mongoose").sound = "soft"
usable[14269] = true event("SPELL_UPDATE_USABLE") check("can be used: lit", f:IsVisible(), true) check("heard once", played, 1)
event("SPELL_UPDATE_USABLE") check("not once more", played, 1)
B.EnterCombat() check("also in a fight", f:IsVisible(), true) cooling = true event("SPELL_UPDATE_COOLDOWN") check("waits: dark", f:IsVisible(), false) cooling = false
usable[14269] = false event("SPELL_UPDATE_USABLE") check("over: dark", f:IsVisible(), false)
local real = G.Usable G.Usable = function() return nil end event("SPELL_UPDATE_USABLE") check("the game hides it: dark", f:IsVisible(), false) G.Usable = real B.LeaveCombat()
check("nobody listens to the pet bar for this", W.watch:IsEventRegistered("PET_BAR_UPDATE"), false)
-- The Cheetah.
known[5118], known[13165] = true, true B.Dress() local c = W.Look(cheetah, 2) check("not on", c:IsVisible(), false)
auras[5118] = true event("UNIT_AURA") check("on, and no fight", c:IsVisible(), false)
B.EnterCombat() check("on in a fight", c:IsVisible(), true) check("it says so", c.Name:GetText() .. " " .. c.Time:GetText(), "Cheetah Is on")
G.AurasHidden = function() return true end auras[5118] = nil W.Update() check("the game hides it: as it was", c:IsVisible(), true)
W.Cast(13165) check("another aspect: gone", c:IsVisible(), false) W.Cast(5118) check("and back", c:IsVisible(), true) B.LeaveCombat() G.AurasHidden = function() return false end
check("after the fight: gone", c:IsVisible(), false)
-- The settings.
ns.Settings.Toggle() openPage("Alerts") check("an example", L.Spot(bite, 1).Example:IsVisible(), true) check("without a time", L.Spot(bite, 1).Example.Time:GetText() or "", "")
local function press(key) for _, p in ipairs(settingsParts()) do if p.item and p.group == 0 and p.item.key == key then p:Click() end end end
local function words(text) for _, p in ipairs(settingsParts()) do for _, t in ipairs({ p:GetRegions() }) do if t.GetText and t:GetText() == text and t:IsVisible() then return true end end end return false end
press("mongoose") check("its help", words(ns.Copy.openHelp), true) check("a sound for it", words("Sound"), true) press("cheetah") check("help for the other", words(ns.Copy.wornHelp), true) check("no sound", words("Sound"), false)
press("mongoose") report()

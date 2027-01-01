-- The procs: the game shows them, and our part is the data, the row and the settings.
local P, DB = ns.Procs, ns.DB
known = { [1459] = true, [5504] = true } auras[1459] = true ns.Button.Dress()
check("one spot for each", #P.spots, #ns.Class.procs) check("the game has our picture for each", #P.looks, #ns.Class.procs)
local at = {} for i, proc in ipairs(ns.Class.procs) do at[proc.key] = P.spots[i] end
local function x(key) local cx = at[key]:GetCenter() return math.floor(cx - P.place:GetCenter() + 0.5) end
check("no talent is known: nothing is left out", x("clearcasting") < x("barrage") and x("heating") < x("fingers"), true)
check("and in the middle", x("clearcasting"), -x("fingers"))
known[400624] = true ns.Button.Dress() check("a fire mage: Heating Up in the middle", x("heating"), 0)
local seen = {} for _, s in ipairs(P.spots) do seen[math.floor(s:GetCenter() + 0.5)] = true end
local n = 0 for _ in pairs(seen) do n = n + 1 end check("no two in the same place", n, #P.spots)
known[11213] = true ns.Button.Dress() check("with Clearcasting too: side by side", x("clearcasting"), -x("heating"))
-- The settings show the player's own, and only those.
check("nothing before the settings are open", at.heating.Example, nil)
ns.Settings.Toggle()
check("an example", at.heating.Example:IsVisible(), true) check("with the name of the proc", at.heating.Example.Name:GetText(), "Heating Up")
check("not of another spec", at.fingers.Example, nil)
check("it can be dragged", P.place:IsMouseEnabled(), true)
openPage("Controls")
local toggle for _, c in ipairs(settingsParts()) do if c.text == "Procs" and c:IsVisible() then toggle = c end end
toggle:Click() check("off: no example", at.heating.Example:IsVisible(), false) check("off: the game shows none", P.container:IsEnabled(), false)
check("off: no mouse", P.place:IsMouseEnabled(), false)
toggle:Click() check("on again", at.heating.Example:IsVisible() and P.container:IsEnabled(), true)
-- Moving it.
P.place:ClearAllPoints() P.place:SetPoint("CENTER", UIParent, "CENTER", 120, -40)
P.place:GetScript("OnDragStop")(P.place) check("the new place is saved", math.floor(DB.ui.procX + 0.5) .. " " .. math.floor(DB.ui.procY + 0.5), "120 -40")
DB.ui.scale = 1.25 ns.Button.Dress()
local cx, px = P.place:GetCenter(), UIParent:GetCenter() check("it stays there in another size", math.floor(cx * 1.25 - px + 0.5), 120)
DB.ui.scale = 1 DB.Reset() check("back to the first place", DB.ui.procX .. " " .. DB.ui.procY, "0 190") ns.Button.Dress()
ns.Settings.Toggle() check("closed: gone", at.heating.Example:IsVisible(), false) check("and lets clicks through", P.place:IsMouseEnabled(), false)
-- Each proc has what the game needs: buffs to look for, or how long a harmful one lasts.
for _, proc in ipairs(ns.Class.procs) do check(proc.key .. ": can be found", (proc.auras ~= nil) ~= (proc.longest ~= nil), true) end
DB.ui.theme = "light" check("a new theme works with the game's frames", pcall(ns.Button.Dress), true) DB.ui.theme = "midnight" ns.Button.Dress()
report()

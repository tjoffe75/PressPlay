-- The procs: the game shows them, and our part is the data, the groups and the settings.
local P, L, DB = ns.Procs, ns.Alerts, ns.DB
known = { [1459] = true, [5504] = true } auras[1459] = true ns.BigButton.Dress()
check("no talent: nothing is made", L.root == nil and P.containers[1] == nil, true)
known[11213] = true ns.BigButton.Dress() known[11213] = nil
local made = 0 for i in pairs(P.looks[1]) do made = made + 1 end check("the game has our picture only of what the player has", made, 1)
local at, slots = {}, {} for _, item in ipairs(L.All()) do at[item.key] = L.Spot(item, 1) end
local set = P.containers[1].SetAuraGroupEnabled P.containers[1].SetAuraGroupEnabled = function(c, key, on) slots[key] = on return set(c, key, on) end
local function x(key, group) local cx = at[key]:GetCenter() return math.floor(cx - L.Place(group or 1):GetCenter() + 0.5) end
local function on() local t = {} for key, v in pairs(slots) do if v then t[#t + 1] = key end end table.sort(t) return table.concat(t, " ") end
ns.BigButton.Dress() check("no talent: the game shows none", on(), "")
-- It follows the talents.
known[400624] = true ns.BigButton.Dress() check("a fire mage: only Heating Up", on(), "heating") check("in the middle", x("heating"), 0)
known[11213] = true ns.BigButton.Dress() check("with Clearcasting too", on(), "clearcasting heating") check("side by side", x("clearcasting"), -x("heating"))
known[400624], known[11213], known[400647] = nil, nil, true ns.BigButton.Dress() check("another spec: only its own", on(), "fingers") check("and it stands in the middle", x("fingers"), 0)
known[400624], known[11213], known[400647] = true, true, nil ns.BigButton.Dress()
-- The settings show the player's own, and only those.
check("nothing before the settings are open", at.heating.Example, nil)
ns.Settings.Toggle()
check("an example", at.heating.Example:IsVisible(), true) check("with the name of the proc", at.heating.Example.Name:GetText(), "Heating Up")
check("not of another spec", at.fingers.Example, nil)
local function cover(f) for _, c in ipairs({ f:GetChildren() }) do if c:GetScript("OnDragStart") then return c end end end
local one = L.Place(1) check("it can be dragged", cover(one):IsVisible(), true)
openPage("Controls")
local toggle for _, c in ipairs(settingsParts()) do if c.text == "Alerts" and c:IsVisible() then toggle = c end end
toggle:Click() check("off: no example", at.heating.Example:IsVisible(), false) check("off: the game shows none", P.containers[1]:IsEnabled(), false)
check("off: nothing in the way", cover(one):IsVisible(), false)
toggle:Click() check("on again", at.heating.Example:IsVisible() and P.containers[1]:IsEnabled(), true)
-- Moving it.
local function drag(f, dx, dy) local c, s = cover(f), DB.ui.scale c:GetScript("OnDragStart")(c) f:ClearAllPoints() f:SetPoint("CENTER", UIParent, "CENTER", dx / s, dy / s) c:GetScript("OnDragStop")(c) end
drag(one, 120, -40) check("the new place is saved", math.floor(DB.ui.procX + 0.5) .. " " .. math.floor(DB.ui.procY + 0.5), "120 -40")
DB.ui.scale = 1.25 ns.BigButton.Dress()
local cx, px = one:GetCenter(), UIParent:GetCenter() check("it stays there in another size", math.floor(cx * 1.25 - px + 0.5), 120) DB.ui.scale = 1 ns.BigButton.Dress()
-- Groups: one that is put in another group leaves its row, and is moved with the other.
openPage("Alerts")
local icons = setmetatable({}, { __index = function(_, key) for _, c in ipairs(settingsParts()) do if c.item and c.group == 0 and c.item.key == key then return c end end end })
local function control(text) for _, c in ipairs(settingsParts()) do if c.text == text and c:IsVisible() then return c end end end
local function row(group) for _, c in ipairs(settingsParts()) do if c.Edge and c.group == group then return c end end end
local ticks = {} local newTicker = C_Timer.NewTicker C_Timer.NewTicker = function(_, fn) local t = { fn = fn } function t:Cancel() self.off = true end ticks[#ticks + 1] = t return t end
local function put(b, group, close)
  for i = 0, 3 do row(i).IsMouseOver = function() return i == group end end ns.Settings.frame.IsMouseOver = function() return group ~= "out" end
  b:GetScript("OnDragStart")(b) ticks[#ticks].fn()
  if b.group == 0 and (group == "out" or group == 0) then check("nothing would happen: no light", row(0).Edge:IsShown(), false)
  elseif group == "out" then check("outside: the top row lights up", row(0).Edge:IsShown(), true)
  elseif group then check("the row under the mouse lights up", row(group).Edge:IsShown(), true) check("and no other", row(group % 3 + 1).Edge:IsShown(), false) end
  if close then ns.Settings.Toggle() else b:GetScript("OnDragStop")(b) end
  check("let go: nothing runs, no light", ticks[#ticks].off and not row(tonumber(group) or 0).Edge:IsShown(), true)
end
-- The icon in a group, if it is there, and the groups it is in.
local function chip(key, group) local found for _, c in ipairs(settingsParts()) do if c.item and c.group == group and c.item.key == key and c:IsVisible() then found = c end end return found end
local function groups(key) local t = "" for g = 1, 3 do if chip(key, g) then t = t .. g end end return t end
local heating = icons.heating.item
local function spot(group) return math.floor(L.Spot(heating, group):GetCenter() - L.Place(group):GetCenter() + 0.5) end
check("from the start in the first group", groups("heating"), "1") check("in its row", select(2, chip("heating", 1):GetPoint()), row(1))
put(chip("heating", 1), nil) check("let go beside: it stays", groups("heating"), "1") check("and is back in its row", select(2, chip("heating", 1):GetPoint()), row(1))
put(chip("heating", 1), 2, true) ns.Settings.Toggle() openPage("Alerts") check("the window closed meanwhile: it stays", groups("heating"), "1")
put(chip("heating", 1), 3) check("its choices are shown", control("Sound") ~= nil, true) check("it is moved", groups("heating"), "3")
check("alone in its group", spot(3), 0) check("the one left is in the middle", x("clearcasting"), 0) check("no longer shown in the first", P.containers[3] ~= nil and not at.heating.Example:IsVisible() and L.Spot(heating, 3).Example:IsVisible(), true)
check("the new group can be dragged at once", cover(L.Place(3)):IsVisible(), true) drag(L.Place(3), -200, 20) local hx = L.Spot(heating, 3):GetCenter() check("moved by itself", math.floor(hx - px + 0.5), -200) check("the first group stays", math.floor(DB.ui.procX + 0.5), 120)
put(chip("heating", 3), 1) check("back in the row", x("clearcasting"), -x("heating")) check("an empty group is gone", L.Place(3):IsShown(), false)
-- The top row has all of them, and they stay there. From there it is added, so that it can be in more than one group.
check("the top row: those the player has", icons.heating:IsVisible() and icons.clearcasting:IsVisible() and not icons.fingers, true)
put(icons.heating, "out") put(icons.heating, 0) check("out from the top row: nothing", groups("heating"), "1")
put(icons.heating, 2) check("from the top row: in both", groups("heating"), "12") check("and back in the top row", select(2, icons.heating:GetPoint()), row(0))
check("both are on the screen", at.heating.Example:IsVisible() and L.Spot(heating, 2).Example:IsVisible(), true)
local shows = {} for g = 1, 2 do local c = P.containers[g] local real = c.SetAuraGroupEnabled c.SetAuraGroupEnabled = function(s, key, yes) shows[g .. key] = yes return real(s, key, yes) end end
ns.BigButton.Dress() check("the game shows both", shows["1heating"] and shows["2heating"], true) check("and the other only once", shows["1clearcasting"] and not shows["2clearcasting"], true)
put(icons.heating, 2) check("once more: not doubled", groups("heating"), "12")
put(chip("heating", 1), 2) check("moved to where it is: only there", groups("heating"), "2") put(icons.heating, 1)
-- A group can be turned off, and keeps what is in it.
control("Group 2"):Click() check("off: not on the screen", L.Spot(heating, 2).Example:IsVisible(), false) check("the game does not show it", shows["2heating"], false) check("the other group is", at.heating.Example:IsVisible() and shows["1heating"], true)
check("it keeps what is in it", groups("heating"), "12") check("but dim", chip("heating", 2):GetAlpha() < 0.5 and chip("heating", 1):GetAlpha() == 1, true) check("nothing to drag", L.Place(2):IsShown(), false)
control("Group 1"):Click() check("all of its groups off: it is off", L.IsOn(heating), false) control("Group 1"):Click() control("Group 2"):Click() check("on again", L.Spot(heating, 2).Example:IsVisible() and at.heating.Example:IsVisible(), true)
-- Out of the window takes it out of that group only.
put(chip("heating", 2), "out") check("out of one: still in the other", groups("heating") .. tostring(L.IsOn(heating)), "1true")
put(chip("heating", 1), 0) check("out of the last: off", groups("heating") .. tostring(L.IsOn(heating)), "false") check("still in the top row", icons.heating:IsVisible(), true)
put(icons.heating, 3) check("and in again", groups("heating") .. tostring(L.IsOn(heating)), "3true") put(chip("heating", 3), 1)
local function mended(saved) local g = DB.Clean({ classes = { MAGE = { procs = { heating = saved } } } }).classes.MAGE.procs.heating.groups local t = "" for i = 1, 9 do t = t .. (g and g[i] and i or "") end return t end
check("odd data is mended", mended({ groups = { true, "x", 3, [7] = true } }) .. " " .. mended({ group = 7 }) .. mended({ groups = 4 }), "1 ") check("one group, as it was saved before", mended({ group = 3 }), "3")
-- The page follows the talents too.
check("only the player's own", icons.clearcasting:IsVisible() and not icons.fingers and not icons.barrier, true)
known[400624], known[400647] = nil, true ns.BigButton.Dress() ns.Settings.Refresh() check("another spec, other icons", icons.fingers:IsVisible() and not icons.heating:IsVisible(), true)
known[400624], known[400647] = true, nil
DB.Reset() check("back to the first place", DB.ui.procX .. " " .. DB.ui.procY, "0 190") ns.BigButton.Dress()
ns.Settings.Toggle() check("closed: gone", at.heating.Example:IsVisible(), false) check("and lets clicks through", cover(one):IsVisible(), false)
-- Each proc has what the game needs: buffs to look for, or how long a harmful one lasts.
for _, proc in ipairs(ns.Class.procs) do check(proc.key .. ": can be found", (proc.auras ~= nil) ~= (proc.longest ~= nil), true) end
DB.ui.theme = "arcane" check("a new theme works with the game's frames", pcall(ns.BigButton.Dress), true) DB.ui.theme = "midnight" ns.BigButton.Dress()
report()

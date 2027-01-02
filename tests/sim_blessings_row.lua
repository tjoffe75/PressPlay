-- class: PALADIN
-- Every blessing as a button of its own, in the look "free".
local B, DB, W, M, api = ns.BigButton, ns.DB, ns.BlessingsWindow, ns.Move, ns.Game
for _, id in ipairs({ 465, 19740, 19742, 25782 }) do known[id] = true end auras[465], auras[19740] = true, true bags[21177] = 12
DB.ui.look, DB.ui.x, DB.ui.y = "free", 0, 40 B.Dress() refresh()
local f = B.looks.free.frame
local function switch(name, which) for _, c in ipairs(settingsParts()) do if c.text == name and c.Buttons and c:IsVisible() then c.Buttons[which]:Click() return true end end return false end
local function tip(b) b:GetScript("OnEnter")(b) local list = {} for i = 1, GameTooltip:NumLines() do list[i] = _G["GameTooltipTextLeft" .. i]:GetText() end b:GetScript("OnLeave")(b) return table.concat(list, " | ") end
check("first it is the button", B.side:IsVisible() and not f.Row, true)
ns.Settings.Toggle() openPage("Look") check("the choice is there", switch("Blessings", 2), true) ns.Settings.Hide()
local row = f.Row
check("the row is there, and not the button", row:IsVisible() and not B.side:IsVisible(), true)
local might, wisdom, kings = row.Tiles[1], row.Tiles[2], row.Tiles[3]
check("only what is learned", might:IsVisible() and wisdom:IsVisible() and not kings:IsVisible(), true)
check("beside the big button", row:GetRight() < B.action:GetLeft(), true)
check("side by side", might:GetRight() < wisdom:GetLeft() and wisdom:GetRight() < row.Open:GetLeft(), true)
local function macro(b, n) return b:GetAttribute("type" .. n) == "macro" and b:GetAttribute("macrotext" .. n) or nil end
local to = "/cast [@target,help,nodead][@player] "
check("left-click: one player", macro(might, 1), to .. C_Spell.GetSpellName(19740))
check("right-click: the whole class", macro(might, 2), to .. C_Spell.GetSpellName(25782))
check("not learned: a right-click does nothing", wisdom:GetAttribute("type2"), nil)
check("says so", tip(wisdom):find("not learned yet", 1, true) ~= nil, true) check("how many symbols", tip(might):find("12", 1, true) ~= nil, true)
check("the ring: on you", might.Ring:IsShown() and not wisdom.Ring:IsShown(), true)
auras[19740], auras[19742] = nil, true refresh() check("it follows", wisdom.Ring:IsShown() and not might.Ring:IsShown(), true)
auras[19742], auras[25782] = nil, true refresh() check("the greater one counts too", might.Ring:IsShown(), true)
check("the symbols are counted", row.Costs[2]:IsVisible() and row.Costs[2].Text:GetText(), "12")
bags[21177] = 0 refresh() check("none left", row.Costs[2].Text:GetText(), "0")
known[25782] = nil refresh() check("no greater blessing: no symbols", row.Costs[2]:IsShown(), false) check("nothing on a right-click", might:GetAttribute("type2"), nil) known[25782] = true bags[21177] = 12
local wide = row:GetWidth() known[20217] = true refresh() check("a new one is added", kings:IsVisible() and row:GetWidth() > wide, true)
row.Open:Click() check("the last one opens the window", W.frame:IsVisible(), true) row.Open:Click() check("and closes it", W.frame:IsVisible(), false)
-- In combat they can be pressed, so they are not dimmed. What is on you is hidden then, so no ring.
ns.Classes.Tell("Hide") B.EnterCombat()
check("in combat: bright", might:GetEffectiveAlpha() > 0.9 and row:IsVisible(), true) check("the window waits: dim", row.Open:GetEffectiveAlpha() < 0.5, true) bags[21177] = 11 refresh() check("the number follows", row.Costs[2].Text:GetText(), "11")
check("no ring when it is not known", might.Ring:IsShown(), false) refresh() check("not by a change in the bags either", might.Ring:IsShown(), false)
B.LeaveCombat() refresh() check("back after it", might.Ring:IsShown(), true)
-- Other looks, turned off, nothing learned.
for _, look in ipairs({ "circle", "bar" }) do DB.ui.look = look B.Dress() refresh() check(look .. ": the button", B.side:IsVisible() and not row:IsVisible(), true) end
DB.ui.look = "free" DB.ui.hide.blessings = true B.Dress() refresh() check("turned off", row:IsVisible() or B.side:IsVisible(), false) DB.ui.hide.blessings = nil B.Dress()
local all = known known = {} refresh() check("nothing learned: nothing there", row:IsVisible(), false) known = all refresh() check("and back", row:IsVisible(), true)
local t = debugprofilestop() for _ = 1, 200 do refresh() end t = (debugprofilestop() - t) / 200 note = (" | the row: %.3f ms"):format(t) check("quick", t < 0.3, true)
report()

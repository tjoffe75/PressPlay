-- class: HUNTER
-- Feeding the pet from what is in the bags now.
local P, G, B, DB, Q = ns.PetFood, ns.Game, ns.BigButton, ns.DB, ns.SmallButtons
known[6991] = true pet = true
-- The bags: { item, count, level, text, quest, no }. The texts are those of the game.
local PLAIN, BUFF = "Restores %d health over 18 sec.  Must remain seated while eating.", "Restores 295 health over 21 sec. If you spend at least 10 sec eating, you will become well fed and gain 3 Agility for 15 min. Additionally, experience gained from kills is increased by 5%%."
local slots, petLevel, happy, loaded = {}, 20, 2, true
local function at(item) for _, s in pairs(slots) do if s[1] == item then return s end end end
G.EachSlot = function(see) for i = 1, 16 do if slots[i] then see(slots[i][1], 0, i) end end end
C_Container.GetContainerItemInfo = function(_, i) return slots[i] and { stackCount = slots[i][2], isLocked = false } end
local realText = G.FoodText
G.Eats = function(item) return pet and at(item).no ~= true end G.ItemLevel = function(item) return at(item)[3] end
G.FoodText = function(item) if loaded then return at(item)[4] end end G.ForQuest = function(_, i) return slots[i].quest == true end
G.Happiness = function() return pet and happy or nil end UnitLevel = function(unit) return unit == "pet" and petLevel or 20 end
local function look() P.Changed() refresh() ns.Classes.Tell("Refresh") end
B.Dress() local b for _, e in ipairs(Q.extras) do if e.need.key == "food" then b = e end end
local function gives() return b:GetAttribute("type1") and b:GetAttribute("target-bag") .. " " .. b:GetAttribute("target-slot") end
check("nothing to give", gives(), nil) check("the button is there, and grey", b:IsVisible() and B.look.frame.Buttons ~= nil and b.item, nil)
slots = { { 117, 7, 5, PLAIN:format(73) }, { 2287, 20, 15, PLAIN:format(295) }, { 2684, 9, 15, BUFF }, { 2287, 4, 15, PLAIN:format(295) }, { 769, 3, 12, "" }, { 8952, 5, 55, PLAIN:format(2585) }, { 5467, 2, 15, "", quest = true }, { 159, 5, 5, PLAIN:format(1), no = true } } look()
check("the simplest that fills well", b.item, 769) check("the spell", b:GetAttribute("spell1"), 6991) check("from its place", gives(), "0 5")
check("how many it may have", b.count, 7 + 24 + 3 + 5)
slots[5] = nil look() check("the next: from the smallest stack", gives(), "0 4") slots[2], slots[4] = nil, nil look()
check("better food before too little", b.item, 8952) slots[6] = nil look() check("then what fills less", b.item, 117)
petLevel = 36 look() check("too far below: not taken", b.item, nil) check("and not counted", b.count, 0) petLevel = 20 look()
local function of(item) for _, f in ipairs(P.List()) do if f.item == item then return f end end end
check("buff food is saved", of(2684).saved, true) check("why", of(2684).why, "buff") check("a quest item too", of(5467).why, "quest") check("what it does not eat is not listed", of(159), nil)
P.Turn(of(2684)) look() check("allowed: taken first", b.item, 2684) P.Turn(of(2684)) P.Turn(of(117)) look() check("all saved: nothing", gives(), nil) check("saved for the character", DB.char.food[117], true) P.Turn(of(117)) look() check("allowed again", b.item, 117)
DB.char.food[117] = nil slots[1][4] = "Restores 5,302 health and 2,585 mana over 30 sec." look() check("health and mana is plain food", of(117).saved, false)
slots[1][4] = "|cff00ff00Restores|r 2326 health over 27 sec. Also increases your Strength by 10 for 10 min." look() check("a buff said in another way", of(117).saved, true) slots[1][4] = PLAIN:format(73)
loaded = false look() check("not known yet: saved", of(117).saved, true) loaded = true look() check("known: taken", b.item, 117)
DB.char.food = "x" look() check("a broken file is mended", b.item, 117)
-- How it feels: a ring, in each look.
local function tips() local t = {} GameTooltip.SetText = function(_, x) t[#t + 1] = x end GameTooltip.AddLine = function(_, x) t[#t + 1] = x end b:GetScript("OnEnter")(b) return table.concat(t, "|") end
for state, name in ipairs({ "bad", "next", "accent" }) do happy = state look() check("the color for " .. state, b.mark, name) end
happy = 1 look() check("the tip", tips():match("unhappy") ~= nil and tips():match("Right%-click: choose what it may eat") ~= nil, true)
for _, look_ in ipairs(DB.LOOKS) do DB.ui.look = look_ B.Dress() check(look_ .. ": it is there", b:IsVisible(), true)
  for _, q in ipairs(B.look.frame.Buttons or {}) do if q.button == b then check(look_ .. ": its ring", q.Mark:IsVisible(), true) end end end
pet = false look() check("no pet: no ring", b.mark, nil) check("and nothing to do", gives(), nil) pet = true look()
-- The list.
local function click(up) b:GetScript("PostClick")(b, "RightButton", not up) end click(false) check("down is not a click", ns.FoodList.frame, nil) click(true)
local f = ns.FoodList.frame check("right-click opens it", f:IsVisible(), true) local function row(item) for _, r in ipairs(f.Rows) do if r:IsShown() and r.food.item == item then return r end end end
check("a line for each", row(117) ~= nil and row(2684) ~= nil and row(5467) ~= nil and row(159) == nil, true)
row(117):Click() check("a click saves it", b.item, nil) check("and is seen", row(117).food.saved, true) row(117):Click() check("and back", b.item, 117)
slots = { slots[1] } look() check("used up: the line goes", row(2684), nil) pet = false look() check("no pet: says so", f.Help:GetText():match("Call your pet") ~= nil, true) pet = true look()
ns.Classes.Tell("Hide") check("gone before a fight", f:IsVisible(), false) check("the key does the same", (function() for _, k in ipairs(ns.Keys.list) do if k:GetName() == "PressPlayKey_food" then return k:GetAttribute("target-slot") end end end)(), 1)
-- The cost, with a hundred full places.
local few = slots slots = {} for i = 1, 100 do slots[i] = { i % 2 == 0 and 2684 or 117, 20, 15, BUFF } end G.EachSlot = function(see) for i = 1, 100 do if slots[i] then see(slots[i][1], 0, i) end end end
local start = debugprofilestop() for _ = 1, 50 do P.Changed() P.List() end local ms = (debugprofilestop() - start) / 50 check("a look in full bags takes under 1 ms: " .. ms, ms < 1, true) note = (" | %.3f ms"):format(ms) slots = few P.Changed()
-- Without our answers the real ones must not break.
check("the real question for a thing nobody knows", pcall(realText, 117), true)
slots = {} for i, s in ipairs({ { 117, 7, 5 }, { 2287, 20, 15 }, { 2684, 9, 15, BUFF }, { 3726, 6, 15, BUFF }, { 8952, 5, 55 }, { 4592, 3, 15, BUFF } }) do slots[i] = s s[4] = s[4] or PLAIN:format(73) end
happy = 2 known[883], known[982], known[13165], known[5118], known[75] = true, true, true, true, true bags[2512] = 1400 G.Worn = function() return 2512 end DB.ui.look = "circle" B.Dress() look() click(true)
check("not over the arrows", f:GetRight() < B.look.frame.Counter:GetLeft(), true) check("the words fit", f.Help:GetStringWidth() < f:GetWidth() - 32, true) report()

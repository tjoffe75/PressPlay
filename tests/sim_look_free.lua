-- The look "free": three parts, each moved by itself.
known[3552] = true auras[1459] = true bags[2288], bags[1113], bags[5514] = 20, 14, 1
local B, Q, M, DB, T = ns.Button, ns.SmallButtons, ns.Move, ns.DB, ns.Travel
DB.ui.look, DB.ui.x, DB.ui.y = "free", 0, 40 B.Dress() refresh()
local f = B.looks.free.frame
local function at(frame) local x, y = frame:GetCenter() local px, py = UIParent:GetCenter() local s = frame:GetEffectiveScale() / UIParent:GetEffectiveScale() return math.floor(x * s - px + 0.5), math.floor(y * s - py + 0.5) end
local function where(frame) local x, y = at(frame) return x .. " " .. y end
local function order(list) local names = {} for i, b in ipairs(list) do names[i] = b.need.key end return table.concat(names, " ") end
local function shown(up)
  local list = {} for _, b in ipairs(Q.column) do if b:IsVisible() then list[#list + 1] = b end end
  table.sort(list, function(a, b) local ax, ay = a:GetCenter() local bx, by = b:GetCenter() if up then return ay > by end return ax < bx end)
  return order(list)
end
local function cover(frame) for _, c in ipairs({ frame:GetChildren() }) do if c:GetScript("OnDragStart") then return c end end end
local function drag(frame, x, y)
  local c, s = cover(frame), DB.ui.scale
  c:GetScript("OnDragStart")(c)
  frame:ClearAllPoints() frame:SetPoint("CENTER", UIParent, "CENTER", x / s, y / s)
  c:GetScript("OnDragStop")(c)
end

-- From the start: beside each other, nothing over anything else.
check("the button is in the middle", where(B.action), "0 40")
check("Travel to the left", B.side:IsVisible() and B.side:GetRight() < B.action:GetLeft(), true)
check("the small ones to the right", Q.list[1]:GetLeft() > B.action:GetRight(), true)
check("in a row", shown(), "meal water food gem")
for _, q in ipairs(f.Buttons) do check("the picture is there: " .. q.button.need.key, q:IsVisible(), true) end
check("the other looks are gone", B.looks.circle.frame ~= nil and B.looks.circle.frame:IsVisible(), false)

-- Each is moved by itself, and stays when the others are moved.
ns.Settings.Toggle()
for name, part in pairs({ button = B.holder, travel = f.Own, small = f.Small }) do check("can be dragged: " .. name, cover(part):IsVisible(), true) end
local travel, small = where(f.Own), where(f.Small)
drag(B.holder, 100, 120) check("the button is moved", where(B.action), "100 120")
check("Travel stays", where(f.Own), travel) check("the small ones stay", where(f.Small), small)
drag(f.Own, -300, 90) check("Travel is moved", where(B.side), "-300 90")
drag(f.Small, 210, -60) check("the small ones are moved", where(f.Small), "210 -60")
check("the button stays", where(B.action), "100 120")
DB.ui.scale = 1.25 B.Dress() check("the same places in another size", where(B.side) .. " " .. where(f.Small), "-300 90 210 -60") DB.ui.scale = 1 B.Dress()
M.SetLocked(true) check("the lock stops all", cover(f.Own):IsShown() or cover(f.Small):IsShown(), false)
drag(f.Own, 0, 0) check("locked: nothing is moved", DB.ui.sideX, -300) M.SetLocked(false) B.Dress()

-- The choices are on the page with the looks, and only there with this look.
openPage("Look")
local function switch(name, which) for _, c in ipairs(settingsParts()) do if c.text == name and c.Buttons and c:IsVisible() then c.Buttons[which]:Click() return true end end return false end
check("a column", switch("Food and gems", 2), true) check("top to bottom", shown(true), "meal water food gem")
check("its box is as high as they are", f.Small:GetHeight() > 3 * f.Small:GetWidth(), true)
check("gem first", switch("First", 2), true) check("the gem is at the top", shown(true), "gem meal water food")
switch("Food and gems", 1) check("gem first in a row", shown(), "gem meal water food")
DB.class.hidden.gem = true B.Dress() check("a hidden one leaves no hole", shown(), "meal water food") DB.class.hidden.gem = nil B.Dress()
check("still in the middle of its place", where(f.Small), "210 -60")

-- Only what goes with the look, and no hole where the rest would be.
local function line(text) for _, c in ipairs(settingsParts()) do if c.text == text then return c:IsVisible() end end end
check("no other side in Free: it is moved by hand", line("Travel on the right"), false)
DB.ui.look = "circle" B.Dress() ns.Settings.Refresh() check("but in the ring", line("Travel on the right"), true) check("and not the choices for Free", line("First"), false)
DB.ui.look = "free" B.Dress() ns.Settings.Refresh()
do
  local tops = {} for _, name in ipairs({ "Lock position", "Travel", "Food and gems", "First" }) do for _, c in ipairs(settingsParts()) do if c.text == name and c:IsVisible() and (c.Buttons or name == "Lock position") then tops[#tops + 1] = select(2, c:GetCenter()) end end end
  check("four lines", #tops, 4) for i = 2, #tops do check("under each other, evenly", math.floor(tops[i - 1] - tops[i] + 0.5), 36) end
end
-- Travel as a row: every city at once.
check("Travel as a row", switch("Travel", 2), true)
check("the button is gone", B.side:IsVisible() or f.Side:IsVisible(), false)
check("the row stands where the button was", where(f.Row), "-300 90")
local function cities() local n = 0 for _, b in ipairs(f.Row.Tiles) do if b:IsVisible() then n = n + 1 end end return n end
local function learned() local n = 0 for _, c in ipairs(ns.Class.travel.cities) do if known[c.me] or known[c.group] then n = n + 1 end end return n end
check("all that are learned", cities(), learned())
check("a click teleports", f.Row.Tiles[1]:GetAttribute("spell1"), 3561) check("a right-click opens a portal", f.Row.Tiles[1]:GetAttribute("spell2"), 10059)
local wide, before = f.Row:GetWidth(), cities() known[3561], known[10059] = nil, nil T.Refresh()
check("one less, and no hole", cities() == before - 1 and f.Row:GetWidth() < wide, true) known[3561], known[10059] = true, true T.Refresh()
check("back when it is learned", cities(), before)
T.CastStart(3561) check("it stays after a cast", f.Row:IsVisible(), true)
ns.Settings.Hide() B.EnterCombat() ns.Classes.Tell("Hide") check("and in combat", f.Row:IsVisible(), true) check("dimmed there", f.Row:GetEffectiveAlpha() < 0.5, true) B.LeaveCombat()
local all = known known = {} T.Refresh() check("none learned: nothing there", f.Row:IsVisible(), false) known = all T.Refresh() check("and back", f.Row:IsVisible(), true)
DB.ui.hide.travel = true B.Dress() check("Travel turned off", f.Row:IsVisible() or B.side:IsVisible(), false) T.Refresh() check("it stays off", f.Row:IsVisible(), false)
DB.ui.hide.travel = nil B.Dress()
DB.ui.look = "bar" B.Dress() check("the bar has its button, not the row", B.side:IsVisible() and not f.Row:IsVisible(), true) T.Refresh() check("and not the row", f.Row:IsVisible(), false)
ns.Settings.Toggle() check("no choices for it with the bar", switch("First", 1), false)
DB.ui.look = "free" DB.ui.sideRow = false B.Dress()
T.Toggle() check("the window opens beside Travel", select(2, T.frame:GetPoint(1)), f.Own) T.Toggle()

-- Saved, and mended when it is odd.
local s = DB.Clean({ look = "free", sideX = "x", smallX = 12, column = 1, restFirst = true })
check("saved data", tostring(s.look) .. tostring(s.sideX) .. tostring(s.smallX) .. tostring(s.column) .. tostring(s.restFirst), "freenil12falsetrue")
DB.Reset() DB.ui.look = "free" B.Dress() check("Reset all: together again", B.side:GetRight() < B.action:GetLeft() and B.action:GetLeft() - B.side:GetRight() < 20, true)
-- A picture of it.
DB.ui.sideRow, DB.ui.x, DB.ui.y, DB.ui.sideX, DB.ui.sideY, DB.ui.smallX, DB.ui.smallY = true, 200, 80, 200, -60, 200, -130 B.Dress() ns.Settings.Refresh()
report()

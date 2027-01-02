-- class: WARLOCK
-- The number of Soul Shards, in every look.
local B, C, DB, M = ns.BigButton, ns.Counter, ns.DB, ns.Move
known = { [687] = true, [6201] = true } bags[6265] = 7
local function shown() local f = B.looks[DB.ui.look].frame.Counter return f:IsVisible() and tonumber(f.Text:GetText()) end
for _, look in ipairs(DB.LOOKS) do
  known[1120] = nil DB.ui.look = look B.Dress() check(look .. ": not before Drain Soul", shown(), false)
  known[1120] = true refresh() check(look .. ": then it is there", shown(), 7) local f = B.looks[look].frame.Counter
  bags[6265] = 0 refresh() check(look .. ": none left", shown(), 0) check(look .. ": grey", f.Icon:IsDesaturated(), true)
  B.EnterCombat() bags[6265] = 3 refresh() check(look .. ": also in a fight", shown(), 3) B.LeaveCombat() bags[6265] = 7 refresh()
  DB.ui.hide.counter = true B.Dress() check(look .. ": turned off", shown(), false) DB.ui.hide.counter = nil B.Dress()
  if look ~= "bar" then check(look .. ": beside the ring", f:GetRight() < B.action:GetLeft(), true) end
end
M.Refresh() local part = B.looks.free.frame.Count DB.ui.look = "free" B.Dress() ns.Settings.Toggle()
local cover for _, c in ipairs({ part:GetChildren() }) do if c:GetScript("OnDragStart") then cover = c end end
cover:GetScript("OnDragStart")(cover) part:ClearAllPoints() part:SetPoint("CENTER", UIParent, "CENTER", 90, 80) cover:GetScript("OnDragStop")(cover)
check("moved by itself", math.floor(DB.ui.countX + 0.5) .. " " .. math.floor(DB.ui.countY + 0.5), "90 80") check("mended", DB.Clean({ countX = "x" }).countX, nil)
openPage("Controls") local function has(text) for _, c in ipairs(settingsParts()) do if c.text == text and c:IsVisible() then return true end end end check("a switch for it", has("Soul Shards"), true)
ns.Settings.Toggle() DB.ui.look = "circle" DB.ui.swap = true B.Dress() check("swapped: on the other side", B.looks.circle.frame.Counter:GetLeft() > B.action:GetRight(), true)
DB.ui.swap = false B.Dress() for _, id in ipairs({ 688, 697, 2362, 693 }) do known[id] = true end bags[5512], bags[5232] = 1, 1 ns.CastTarget.Sent("Anna") ns.Given.Cast(20707) refresh()
report()

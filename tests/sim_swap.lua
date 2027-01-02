-- Travel on the other side: it changes places with the small buttons, and in the bar it moves to the other end.
auras[1459], auras[168] = true, true bags[2288], bags[1113], bags[5514] = 8, 4, 1 refresh()
local B, Q = ns.BigButton, ns.SmallButtons
local function order()
  local list = {}
  for name, f in pairs({ travel = B.side, big = B.action, water = Q.list[1] }) do list[#list + 1] = { name, (f:GetCenter()) } end
  table.sort(list, function(a, b) return a[2] < b[2] end)
  return list[1][1] .. " " .. list[2][1] .. " " .. list[3][1]
end
local function inside(what)
  local h = B.holder
  for _, f in ipairs({ B.side, B.action, Q.list[1], Q.list[3] }) do
    check(what .. ": inside", f:GetLeft() >= h:GetLeft() - 0.1 and f:GetRight() <= h:GetRight() + 0.1, true)
  end
end
ns.Settings.Toggle() openPage("Look")
local row
for _, c in ipairs(settingsParts()) do if c.text == "Travel button" then row = c end end
local function press(word) for _, b in ipairs(row.Buttons) do if b.Label:GetText() == word then b:Click() end end end
local function chosen() for _, b in ipairs(row.Buttons) do if b.Fill:IsShown() then return b.Label:GetText() end end end
check("ring, from the start", order(), "travel big water") check("it says where it is", chosen(), "Left")
local wide = B.holder:GetWidth()
press("Right") check("and where it went", chosen(), "Right") press("Right") check("the same again: nothing happens", order(), "water big travel")
check("ring, swapped", order(), "water big travel") inside("circle") check("as wide as before", B.holder:GetWidth(), wide)
ns.DB.ui.look = "bar" B.Dress()
check("bar, swapped", order(), "travel big water") inside("bar")
ns.Settings.Refresh() check("the bar: it says where it is there too", chosen(), "Left")
press("Right") check("the bar: to the right", chosen(), "Right")
check("bar, as from the start", order(), "big water travel") inside("bar back")
ns.DB.ui.look = "circle" B.Dress()
check("ring, back", order(), "travel big water")
press("Right") ns.DB.ui.hide.travel = true B.Dress()
check("swapped without travel", Q.list[1]:GetCenter() < B.action:GetCenter(), true)
check("no empty room", math.abs(B.action:GetRight() - B.holder:GetRight()) < 0.1, true)
ns.DB.ui.hide.travel = nil ns.DB.ui.look = "bar" ns.DB.ui.hide.travel = true B.Dress()
check("bar without travel: no empty room", math.abs(B.action:GetLeft() - B.holder:GetLeft() - 7) < 0.1, true)
ns.DB.ui.hide.travel = nil
check("odd saved data is mended", ns.DB.Clean({ swap = "x" }).swap, false)
local locked = ns.Combat.Locked
ns.Combat.Locked = function() return true end press("Right") press("Left") check("not in combat", ns.DB.ui.swap, true) ns.Combat.Locked = locked
ns.DB.ui.look = "circle" B.Dress()
report()

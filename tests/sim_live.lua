-- Every icon shows that it is a button: light under the mouse, and it gives way when it is pressed.
auras[1459], auras[168] = true, true bags[2288], bags[1113], bags[5514] = 8, 4, 1 refresh()
local B, Q = ns.Button, ns.Quick
local function try(what, b, icon)
  local live, size = b.Live, icon:GetWidth()
  check(what .. ": dark from the start", live:IsShown(), false)
  live:Over(true) check(what .. ": light", live:IsVisible(), true)
  check(what .. ": above what is drawn", live:GetFrameLevel() > icon:GetParent():GetFrameLevel(), true)
  live:Press(true) check(what .. ": gives way", icon:GetWidth() < size, true)
  live:Press(false) check(what .. ": and back", math.abs(icon:GetWidth() - size) < 0.01, true)
  live:Press(true) live:Over(false)
  check(what .. ": left while pressed", math.abs(icon:GetWidth() - size) < 0.01 and not live:IsShown(), true)
  for _, script in ipairs({ "OnEnter", "OnLeave", "OnMouseDown", "OnMouseUp" }) do check(what .. " " .. script, b:GetScript(script) ~= nil, true) end
end
for _, name in ipairs({ "ring", "bar", "ring", "bar" }) do -- twice: the light moves with the look
  ns.DB.ui.look = name B.Dress()
  local f = B.looks[name].frame
  try(name .. " big", B.action, name == "ring" and f.Icon or f.Action.Icon)
  try(name .. " travel", B.side, f.Side.Icon)
  for i, b in ipairs(Q.list) do try(name .. " " .. b.need.key, b, name == "ring" and f.Quick[i].Icon or b.cell.Icon) end
  if name == "bar" then for _, b in ipairs(Q.casts) do try("bar " .. b.need.key, b, b.cell.Icon) end end
end
-- The bar is drawn again all the time, such as when a buff comes. That must not put out the light or lose a press.
for _, b in ipairs({ Q.casts[1], Q.list[1] }) do
  b.Live:Over(true) b.Live:Press(true) bags[2288] = bags[2288] + 1 refresh()
  check("drawn again: still light", b.Live:IsShown(), true) check("drawn again: still pressed", b.Live.down, true)
  b.Live:Over(false)
end
-- It follows when a cell moves.
ns.DB.class.off.armor = true refresh() try("moved water", Q.list[1], B.looks.bar.frame.Cells[2].Icon) ns.DB.class.off.armor = nil refresh()
-- In combat only what can be used then.
Q.list[1].Live:Over(true) B.EnterCombat()
Q.list[1].Live:Over(true) check("combat: water has no light", Q.list[1].Live:IsShown(), false)
B.action.Live:Over(true) check("combat: the big button neither", B.action.Live:IsShown(), false)
Q.list[3].Live:Over(true) check("combat: a gem has", Q.list[3].Live:IsShown(), true) check("and it is not dimmed", Q.list[3].Live:IsIgnoringParentAlpha(), true)
Q.list[3].Live:Over(false) B.LeaveCombat()
ns.Travel.Toggle() try("city", ns.Travel.frame.Tiles[1], ns.Travel.frame.Tiles[1].Live.icon)
-- For the picture.
Q.casts[1].Live:Over(true) ns.Travel.frame.Tiles[2].Live:Over(true)
report()

-- Every icon shows that it is a button: light under the mouse, and it gives way when it is pressed.
auras[1459], auras[168] = true, true bags[2288], bags[1113], bags[5514] = 8, 4, 1 refresh()
local B, Q = ns.BigButton, ns.SmallButtons
local function try(what, b, icon)
  local live, size = b.Light, icon:GetWidth()
  check(what .. ": dark from the start", live:IsShown(), false)
  live:Over(true) check(what .. ": light", live:IsVisible(), true)
  check(what .. ": above what is drawn", live:GetFrameLevel() > icon:GetParent():GetFrameLevel(), true)
  live:Press(true) check(what .. ": gives way", icon:GetWidth() < size, true)
  live:Press(false) check(what .. ": and back", math.abs(icon:GetWidth() - size) < 0.01, true)
  live:Press(true) live:Over(false)
  check(what .. ": left while pressed", math.abs(icon:GetWidth() - size) < 0.01 and not live:IsShown(), true)
  for _, script in ipairs({ "OnEnter", "OnLeave", "OnMouseDown", "OnMouseUp" }) do check(what .. " " .. script, b:GetScript(script) ~= nil, true) end
end
for _, name in ipairs({ "circle", "bar", "circle", "bar" }) do -- twice: the light moves with the look
  ns.DB.ui.look = name B.Dress()
  local f = B.looks[name].frame
  try(name .. " big", B.action, name == "circle" and f.Icon or f.Action.Icon)
  try(name .. " travel", B.side, f.Side.Icon)
  for i, b in ipairs(Q.list) do try(name .. " " .. b.need.key, b, name == "circle" and f.Buttons[i].Icon or b.cell.Icon) end
  if name == "bar" then for _, b in ipairs(Q.casts) do try("bar " .. b.need.key, b, b.cell.Icon) end end
end
-- The bar is drawn again all the time, such as when a buff comes. That must not put out the light or lose a press.
for _, b in ipairs({ Q.casts[1], Q.list[1] }) do
  b.Light:Over(true) b.Light:Press(true) bags[2288] = bags[2288] + 1 refresh()
  check("drawn again: still light", b.Light:IsShown(), true) check("drawn again: still pressed", b.Light.down, true)
  b.Light:Over(false)
end
-- It follows when a cell moves.
ns.DB.class.off.armor = true refresh() try("moved water", Q.list[1], B.looks.bar.frame.Cells[2].Icon) ns.DB.class.off.armor = nil refresh()
-- In combat only what can be used then.
Q.list[1].Light:Over(true) B.EnterCombat()
Q.list[1].Light:Over(true) check("combat: water has no light", Q.list[1].Light:IsShown(), false)
B.action.Light:Over(true) check("combat: the big button neither", B.action.Light:IsShown(), false)
Q.list[3].Light:Over(true) check("combat: a gem has", Q.list[3].Light:IsShown(), true) check("and it is not dimmed", Q.list[3].Light:IsIgnoringParentAlpha(), true)
Q.list[3].Light:Over(false) B.LeaveCombat()
ns.Travel.Toggle() try("city", ns.Travel.frame.Tiles[1], ns.Travel.frame.Tiles[1].Light.icon)
-- For the picture.
Q.casts[1].Light:Over(true) ns.Travel.frame.Tiles[2].Light:Over(true)
report()

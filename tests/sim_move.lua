local cover, holder, e = ns.Move.cover, ns.BigButton.holder, EditModeManagerFrame
auras[1459], bags[2288] = true, 8 ns.DB.ui.look, ns.DB.ui.x, ns.DB.ui.y = "bar", 0, -200 ns.BigButton.Dress()
check("closed: nothing lies over the button", cover:IsShown(), false)
ShowUIPanel(e)
check("edit mode: it can be dragged", cover:IsVisible(), true)
check("edit mode: the blue box", ns.Move.box:IsVisible(), true)
check("the box has its pictures", ns.Move.box.Center ~= nil and ns.Move.box.Center:GetAtlas() ~= nil, true)
check("it lies over the casting button", cover:GetFrameLevel() > ns.BigButton.action:GetFrameLevel(), true)
cover:Click("LeftButton") check("a click opens our settings", ns.Settings.IsOpen(), true)
cover:Click("LeftButton") check("closed again: still edit mode", cover:IsVisible(), true)
-- A drag, by hand: the frame is put somewhere else between start and stop.
local snap = true
e.IsSnapEnabled = function() return snap end
local function drop(x, y)
  cover:GetScript("OnDragStart")(cover)
  holder:ClearAllPoints() holder:SetPoint("CENTER", UIParent, "CENTER", x / holder:GetScale(), y / holder:GetScale())
  cover:GetScript("OnDragStop")(cover)
  return math.floor(ns.DB.ui.x + 0.5) .. " " .. math.floor(ns.DB.ui.y + 0.5)
end
check("dropped in the open: stays there", drop(133, -251), "133 -251")
check("near the middle: jumps to it", drop(5, -251), "0 -251")
snap = false check("snap off: stays", drop(5, -251), "5 -251") snap = true
ns.DB.ui.scale = 1.25 ns.BigButton.Place() check("the same in another size", drop(133, -251), "133 -251")
ns.DB.ui.scale = 1 ns.BigButton.Place()
e.Grid:Show()
if e.Grid:IsVisible() then
  local k = e.Grid.gridSpacing * e.Grid:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local line = math.floor(k + 0.5)
  check("grid: jumps to a line", drop(k + 4, -2 * k - 4), line .. " " .. math.floor(-2 * k + 0.5))
  check("grid: between the lines it stays", drop(k + 30, -251), math.floor(k + 30.5) .. " -251")
  e.Grid:Hide()
else check("grid can be shown", false, true) end
-- Something new is learned in the middle of a drag: it is not taken out of the hand.
cover:GetScript("OnDragStart")(cover) holder:ClearAllPoints() holder:SetPoint("CENTER", UIParent, "CENTER", 77, -251) ns.Move.Place()
check("it stays in the hand", math.floor(holder:GetCenter() - UIParent:GetCenter() + 0.5), 77) cover:GetScript("OnDragStop")(cover)
-- Combat begins in the middle of a drag.
cover:GetScript("OnDragStart")(cover) ns.BigButton.EnterCombat()
check("combat ends the drag", ns.Move.dragging, false) ns.BigButton.LeaveCombat()
HideUIPanel(e)
check("edit mode closed: the button casts again", cover:IsShown(), false)
ns.Settings.Toggle() check("settings open: can be dragged", cover:IsShown(), true)
check("without the blue box", ns.Move.box:IsShown(), false) ns.Settings.Toggle()
-- Shift and drag, at any time outside combat.
local held, real = false, IsShiftKeyDown
IsShiftKeyDown = function() return held end
local function press(down) held = down cover:GetScript("OnEvent")(cover, "MODIFIER_STATE_CHANGED", "LSHIFT", down and 1 or 0) end
check("no shift: not in the way", cover:IsShown(), false)
press(true) check("shift: can be dragged", cover:IsShown(), true)
check("shift: dropped where it was let go", drop(133, -251), "133 -251")
cover:GetScript("OnDragStart")(cover) press(false)
check("shift let go in a drag: goes on", cover:IsShown() and ns.Move.dragging, true)
cover:GetScript("OnDragStop")(cover) check("and ends at the drop", cover:IsShown(), false)
press(true) ns.BigButton.EnterCombat() check("combat: not in the way", cover:IsShown(), false)
press(true) check("combat: shift does nothing", cover:IsShown(), false) ns.BigButton.LeaveCombat()
-- The lock.
press(true) cover:Click("RightButton") check("shift and right-click: locked", ns.DB.ui.locked, true)
check("locked: shift does nothing", cover:IsShown(), false) press(false)
ns.Settings.Toggle() check("locked: not with the settings either", cover:IsShown(), false) ns.Settings.Toggle()
ShowUIPanel(e) check("locked: the box is there in edit mode", cover:IsVisible(), true)
local before = ns.DB.ui.x cover:GetScript("OnDragStart")(cover)
check("locked: no drag in edit mode", ns.Move.dragging, false)
cover:Click("RightButton") check("right-click there: unlocked", ns.DB.ui.locked, false) HideUIPanel(e)
SlashCmdList.PRESSPLAY("lock") check("/pp lock", ns.DB.ui.locked, true)
SlashCmdList.PRESSPLAY("lock") check("/pp lock again", ns.DB.ui.locked, false)
check("the lock is saved", ns.DB.Clean({ locked = true }).locked, true)
check("the place did not change", ns.DB.ui.x, before)
IsShiftKeyDown = real
ns.DB.ui.x, ns.DB.ui.y = 0, -200 ns.BigButton.Place() ShowUIPanel(e) report()

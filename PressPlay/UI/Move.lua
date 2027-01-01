local _, ns = ...

-- Moving the button or bar: with Shift held down, while our settings are open, or in the game's Edit
-- Mode. The lock stops all three. A cover lies over everything meanwhile, so that dragging never casts.
-- Only the game's own window is listened to; nothing of ours is put into Edit Mode itself, because that
-- could break it for the game.
local Move = {}
ns.Move = Move
local Combat, Copy = ns.Combat, ns.Copy

local NEAR = 8 -- how close to a line it jumps to it

-- The blue box the game draws around its own parts, made of the same pictures.
local KIT = "editmode-actionbar-highlight"
local BOX = {
  TopLeftCorner = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = -8, y = 8 },
  TopRightCorner = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = 8, y = 8 },
  BottomLeftCorner = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = -8, y = -8 },
  BottomRightCorner = { atlas = "%s-NineSlice-Corner", mirrorLayout = true, x = 8, y = -8 },
  TopEdge = { atlas = "_%s-NineSlice-EdgeTop" },
  BottomEdge = { atlas = "_%s-NineSlice-EdgeBottom" },
  LeftEdge = { atlas = "!%s-NineSlice-EdgeLeft" },
  RightEdge = { atlas = "!%s-NineSlice-EdgeRight" },
  Center = { atlas = "%s-NineSlice-Center", x = -8, y = 8, x1 = 8, y1 = -8 },
}

local function editing() return EditModeManagerFrame ~= nil and EditModeManagerFrame:IsShown() end

-- The distance between the lines of the game's grid, or nil when it is not shown.
local function gridSpace()
  local grid = EditModeManagerFrame.Grid
  local space = grid and grid:IsVisible() and grid.gridSpacing
  if type(space) ~= "number" or space <= 0 then return end
  return space * grid:GetEffectiveScale() / UIParent:GetEffectiveScale()
end

-- v is counted from the middle of the screen, where the grid has a line too.
local function toLine(v, space)
  local line = space and math.floor(v / space + 0.5) * space or 0
  return math.abs(v - line) <= NEAR and line or v
end

-- Where it ends up when it is dropped. In Edit Mode the game's Snap choice counts.
function Move.Snap(x, y)
  local manager = EditModeManagerFrame
  if not editing() or not (manager.IsSnapEnabled and manager:IsSnapEnabled()) then return x, y end
  local space = gridSpace()
  return toLine(x, space), toLine(y, space)
end

local function save(holder)
  local x, y = holder:GetCenter()
  local px, py = UIParent:GetCenter()
  if not x or not px then return end
  local ui, s = ns.DB.ui, holder:GetScale()
  ui.x, ui.y = Move.Snap(x * s - px, y * s - py)
  ns.Button.Place()
end

-- Also called just before combat locks the button, in the middle of a drag.
function Move.Stop()
  if not Move.dragging then return end
  Move.dragging = false
  ns.Button.holder:StopMovingOrSizing()
  save(ns.Button.holder)
  Move.Refresh()
end

local function shift() return IsShiftKeyDown() and not ns.Button.fighting and not Combat.Locked() end

-- In Edit Mode the box is there also when it is locked, so that it can be unlocked.
function Move.Refresh()
  local cover = Move.cover
  if not cover then return end
  local edit, locked = editing(), ns.DB.ui.locked
  cover:SetShown(edit or not locked and (Move.dragging or shift() or ns.Settings.IsOpen()))
  Move.box:SetShown(edit or Move.dragging or cover:IsMouseOver())
  Move.box:SetAlpha(locked and 0.5 or 1)
  Move.box.Name:SetText(locked and Copy.titleLocked or Copy.title)
end

function Move.SetLocked(locked)
  ns.DB.ui.locked = locked
  Move.Refresh()
  ns.Settings.Refresh()
end

function Move.ToggleLock()
  Move.SetLocked(not ns.DB.ui.locked)
  ns.Print(ns.DB.ui.locked and Copy.nowLocked or Copy.nowUnlocked)
end

function Move.Build(holder)
  local cover = CreateFrame("Button", nil, holder)
  cover:SetAllPoints()
  cover:SetFrameLevel(holder:GetFrameLevel() + 50)
  cover:RegisterForDrag("LeftButton")
  cover:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  cover:SetScript("OnDragStart", Combat.Guard(function()
    if ns.DB.ui.locked then return end
    Move.dragging = true
    holder:StartMoving()
    Move.Refresh()
  end))
  cover:SetScript("OnDragStop", Move.Stop)
  cover:SetScript("OnClick", function(_, mouse)
    if mouse == "RightButton" then Move.ToggleLock() elseif editing() then ns.Settings.Toggle() end
  end)
  ns.Widgets.Tooltip(cover, function()
    local locked = ns.DB.ui.locked
    return Copy.title, not locked and Copy.moveHelp or nil, Copy.rightClick:format(locked and Copy.unlock or Copy.lock)
  end)
  cover:HookScript("OnEnter", Move.Refresh)
  cover:HookScript("OnLeave", Move.Refresh)
  cover:RegisterEvent("MODIFIER_STATE_CHANGED")
  cover:SetScript("OnEvent", Move.Refresh)
  cover:Hide()
  Move.cover = cover

  local box = CreateFrame("Frame", nil, cover)
  box:SetAllPoints()
  NineSliceUtil.ApplyLayout(box, BOX, KIT)
  local name = ns.Style.Text(box, 12, "white", true)
  name:SetPoint("BOTTOM", box, "TOP", 0, 6)
  box.Name = name
  Move.box = box

  EventUtil.ContinueOnAddOnLoaded("Blizzard_EditMode", function()
    EditModeManagerFrame:HookScript("OnShow", Move.Refresh)
    EditModeManagerFrame:HookScript("OnHide", function()
      if not Combat.Locked() then Move.Stop() end
      Move.Refresh()
    end)
    Move.Refresh()
  end)
end

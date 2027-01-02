local _, ns = ...

-- Moving the button or bar, or each part of the look "free": with Shift held down, while our settings are open, or
-- in the game's Edit Mode. The lock stops all three. A cover lies over each meanwhile, so that dragging never casts.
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

-- What can be moved: { frame, name, x, y, home, alone, cover, box }. x and y are where DB.ui has its place. Without a
-- place there, home(frame) puts it where it belongs. alone(), optional: says whether it is a part of its own now.
local parts, moving = {}, nil

local function isAlone(part) return not part.alone or part.alone() end

local function setPlace(part, snap)
  local x, y = part.frame:GetCenter()
  local px, py = UIParent:GetCenter()
  if not x or not px then return end
  local ui = ns.DB.ui
  x, y = x * ui.scale - px, y * ui.scale - py
  if snap then x, y = Move.Snap(x, y) end
  ui[part.x], ui[part.y] = x, y
end

function Move.Place()
  if Move.dragging then return end -- it is placed when it is let go
  local ui = ns.DB.ui
  for _, part in ipairs(parts) do
    local x, y = ui[part.x], ui[part.y]
    part.frame:ClearAllPoints()
    if x and y and isAlone(part) then
      part.frame:SetPoint("CENTER", UIParent, "CENTER", x / ui.scale, y / ui.scale)
    else
      part.home(part.frame)
    end
  end
end

-- Also called just before combat locks the button, in the middle of a drag.
function Move.Stop()
  if not Move.dragging then return end
  Move.dragging = false
  moving.frame:StopMovingOrSizing()
  setPlace(moving, true)
  ns.BigButton.Place()
  Move.Refresh()
end

-- From now on each part has a place of its own, so that the others do not follow the one that is moved.
local function start(part)
  if ns.DB.ui.locked then return end
  for _, other in ipairs(parts) do
    if not ns.DB.ui[other.x] and isAlone(other) and other.frame:IsVisible() then setPlace(other) end
  end
  ns.BigButton.Place()
  Move.dragging, moving = true, part
  part.frame:StartMoving()
  Move.Refresh()
end

local function shift() return IsShiftKeyDown() and not ns.BigButton.fighting and not Combat.Locked() end

local function held(part) return Move.dragging and moving == part or part.cover:IsMouseOver() end

-- In Edit Mode the box is there also when it is locked, so that it can be unlocked.
function Move.Refresh()
  local edit, locked = editing(), ns.DB.ui.locked
  local ready = edit or not locked and (Move.dragging or shift() or ns.Settings.IsOpen())
  for _, part in ipairs(parts) do
    part.cover:SetShown(ready and isAlone(part))
    part.box:SetShown(edit or held(part))
    part.box:SetAlpha(locked and 0.5 or 1)
    part.box.Name:SetText(locked and Copy.titleLocked:format(part.name) or part.name)
  end
end

function Move.SetLocked(locked)
  ns.DB.ui.locked = locked
  Move.Refresh()
  ns.Settings.Refresh()
end

function Move.ToggleLock()
  Move.SetLocked(not ns.DB.ui.locked)
  ns.Print(ns.DB.ui.locked and Copy.nowLocked:format(ns.Command.short) or Copy.nowUnlocked)
end

local function newCover(part)
  local cover = CreateFrame("Button", nil, part.frame)
  cover:SetAllPoints()
  cover:SetFrameLevel(ns.BigButton.holder:GetFrameLevel() + 50)
  cover:RegisterForDrag("LeftButton")
  cover:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  cover:SetScript("OnDragStart", Combat.Guard(function() start(part) end))
  cover:SetScript("OnDragStop", Move.Stop)
  cover:SetScript("OnClick", function(_, mouse)
    if mouse == "RightButton" then Move.ToggleLock() elseif editing() then ns.Settings.Toggle() end
  end)
  ns.Widgets.Tooltip(cover, function()
    local locked = ns.DB.ui.locked
    return part.name, not locked and Copy.moveHelp or nil, Copy.rightClick:format(locked and Copy.unlock or Copy.lock)
  end)
  cover:HookScript("OnEnter", Move.Refresh)
  cover:HookScript("OnLeave", Move.Refresh)
  cover:Hide()
  return cover
end

local function newBox(cover)
  local box = CreateFrame("Frame", nil, cover)
  box:SetAllPoints()
  NineSliceUtil.ApplyLayout(box, BOX, KIT)
  box.Name = ns.Style.Text(box, 12, "white", true)
  box.Name:SetPoint("BOTTOM", box, "TOP", 0, 6)
  return box
end

-- key: "side" is saved as sideX and sideY. frame has the scale of the big button.
function Move.Add(frame, name, key, home, alone)
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)
  local part = { frame = frame, name = name, x = key .. "X", y = key .. "Y", home = home, alone = alone }
  if key == "" then part.x, part.y = "x", "y" end
  part.cover = newCover(part)
  part.box = newBox(part.cover)
  parts[#parts + 1] = part
  return part
end

function Move.Build(holder)
  local part = Move.Add(holder, Copy.title, "")
  Move.cover, Move.box = part.cover, part.box
  part.cover:RegisterEvent("MODIFIER_STATE_CHANGED")
  part.cover:SetScript("OnEvent", Move.Refresh)

  EventUtil.ContinueOnAddOnLoaded("Blizzard_EditMode", function()
    EditModeManagerFrame:HookScript("OnShow", Move.Refresh)
    EditModeManagerFrame:HookScript("OnHide", function()
      if not Combat.Locked() then Move.Stop() end
      Move.Refresh()
    end)
    Move.Refresh()
  end)
end

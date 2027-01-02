local _, ns = ...

-- Look "free": the round button, the class's own button, the small buttons and the counter, each moved by itself. The class's own
-- can be a row with everything in its window, and the small ones a row or a column.
local Round, DB, Move = ns.Round, ns.DB, ns.Move
local SIZE, SMALL, SPACE, STEP = Round.SIZE, Round.SMALL, Round.SPACE, 46

-- Until the player has moved it, a part stands beside the big button: on this side, or the other when they are swapped.
local function beside(left)
  return function(part)
    if left ~= DB.ui.swap then
      part:SetPoint("RIGHT", ns.Button.holder, "LEFT", -SPACE, 0)
    else
      part:SetPoint("LEFT", ns.Button.holder, "RIGHT", SPACE, 0)
    end
  end
end

local function newPart(f, name, x, left)
  local part = CreateFrame("Frame", nil, f)
  part:SetSize(SMALL, SMALL)
  Move.Add(part, name, x, beside(left))
  return part
end

-- The class's own: its button, or the row it makes itself. Both have the same place.
local function arrangeSide(f, side)
  local own = ns.Classes.side
  if not own then return end
  local shown = ns.Button.SideShown()
  local inRow = shown and DB.ui.sideRow and own.Row ~= nil
  f.Own = f.Own or newPart(f, own.button.label, "side", true)
  f.Own:SetShown(shown and not inRow)
  Round.Put(side, SMALL, f.Own, 0, 0)
  side:SetShown(f.Own:IsShown())
  if inRow and not f.Row then
    f.Row = own.Row.Build(f)
    Move.Add(f.Row, own.button.label, "side", beside(true))
  end
  if f.Row then own.Row.Show(inRow) end
end

local function arrange(f, holder, action, side)
  holder:SetSize(SIZE, SIZE)
  Round.Put(action, SIZE, holder, 0, 0)
  arrangeSide(f, side)
  if f.Counter and not f.Count then
    f.Count = newPart(f, ns.Counter.Title(), "count", true)
    f.Count:SetSize(f.Counter:GetSize())
    f.Counter:SetPoint("CENTER", f.Count)
  end
  if f.Count then f.Count:SetShown(ns.Counter.Shown()) end
  f.Small = f.Small or newPart(f, ns.SmallButtons.Title(), "small", false)
  local small = Round.Wanted(ns.SmallButtons.InOrder(DB.ui.restFirst))
  local long = math.max(0, #small - 1) * STEP
  f.Small:SetShown(#small > 0)
  f.Small:SetSize(SMALL + (DB.ui.column and 0 or long), SMALL + (DB.ui.column and long or 0))
  for i, b in ipairs(small) do
    local along = (i - 1) * STEP - long / 2
    if DB.ui.column then Round.Put(b, SMALL, f.Small, 0, -along) else Round.Put(b, SMALL, f.Small, along, 0) end
  end
end

local Look = Round.Look("free", "Free", arrange)

-- Where the window of the class opens.
function Look.Beside() return ns.Button.SideShown() and Look.frame.Own or nil end

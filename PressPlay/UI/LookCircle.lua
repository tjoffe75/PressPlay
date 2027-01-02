local _, ns = ...

-- Look "circle": a round button. The ring has one part for each thing to keep ready, and the small buttons stand around it.
local RoundLooks = ns.RoundLooks
local SIZE, SMALL, SPACE, STEP = RoundLooks.SIZE, RoundLooks.SMALL, RoundLooks.SPACE, 43

-- The small buttons stand in an arc around the ring. AWAY is from the middle of the ring to the middle of each. The
-- arc has its middle straight out from the ring, but never goes lower than LOW: the words are under the ring.
local AWAY = SIZE / 2 + SPACE + SMALL / 2
local TURN = 2 * math.asin(STEP / 2 / AWAY) -- from one to the next
local LOW = -math.asin((SIZE / 2 - SMALL / 2 + 5) / AWAY)

-- Where number i of n stands, from the middle of the ring.
local function spot(i, n)
  local angle = math.max(LOW, -(n - 1) / 2 * TURN) + (n - i) * TURN
  return AWAY * math.cos(angle), AWAY * math.sin(angle)
end

-- The class's own button to the left, the ring in the middle and the small buttons to the right. Or swapped.
local function arrange(f, holder, action, side)
  local edge, x = "LEFT", 1
  if ns.DB.ui.swap then edge, x = "RIGHT", -1 end
  local room = side:IsShown() and SMALL + SPACE or 0
  local small = RoundLooks.Wanted(ns.SmallButtons.column)
  local n = #small
  holder:SetSize(room + SIZE + (n > 0 and SPACE + SMALL or 0), math.max(SIZE, n > 0 and 2 * select(2, spot(1, n)) + SMALL or 0))
  action:ClearAllPoints()
  action:SetPoint(edge, x * room, 0)
  action:SetSize(SIZE, SIZE)
  side:ClearAllPoints()
  side:SetPoint(edge)
  side:SetSize(SMALL, SMALL)
  if f.Counter then -- outside the rest, on the side of the class's own button
    f.Counter:ClearAllPoints()
    f.Counter:SetPoint(x > 0 and "RIGHT" or "LEFT", holder, edge, -4 * x, 0)
  end
  for i, b in ipairs(small) do
    local across, up = spot(i, n)
    RoundLooks.Put(b, SMALL, action, x * across, up)
  end
end

RoundLooks.Look("circle", "Circle", arrange)

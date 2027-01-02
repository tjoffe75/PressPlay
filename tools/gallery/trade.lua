-- The small buttons, drawn large: for the player, and in a trade with somebody of a lower level.
-- Rank 7 of food is in the game files, but cannot be had yet, so the food stops at rank 6.
for _, id in ipairs({ 5506, 6127, 10138, 10139, 10140, 990, 6129, 10144, 10145 }) do known[id] = true end
auras[1460], auras[6117] = true, true
bags[8079], bags[8076], bags[3772], bags[1487] = 20, 20, 40, 40
world("mage_left")
caption("Drink, eat, conjure", "And when you open a trade, the same buttons serve the other player.")
local function card(x, width, edge, title, color, rows)
  local f = CreateFrame("Frame", nil, stage)
  f:SetSize(width / 2, 290)
  Style.Box(f, "round10", "panel"):SetAlpha(0.88)
  if edge then Style.Box(f, "edge10", "next", "ARTWORK") end
  place(f, x, -45, 2)
  f:SetFrameStrata("LOW") -- below the buttons
  text(38, x, 190, title, color)
  for i, q in ipairs(ns.BigButton.look.frame.Buttons) do
    if i < 3 then q:SetSize(38, 38) place(q, x + (i - 1.5) * 200, 85, 3.6) else q:Hide() end
  end
  for i, row in ipairs(rows) do
    local y = -50 - (i - 1) * 110
    text(32, x, y, row[1]) text(27, x, y - 43, row[2], SOFT)
  end
  text(26, x, -285, rows.last, color)
end
look("circle")
card(50, 460, false, "For you", BLUE, { { "Left-click", "Drink or eat" }, { "Right-click", "Conjure more" }, last = "Always your best" })
another()
trading, partner = true, 25
look("circle")
card(600, 560, true, "In a trade with a level 25", GOLD, { { "Left-click", "Puts a stack in the trade" }, { "Right-click", "Conjures more for them" },
  last = "Always the best for their level" })

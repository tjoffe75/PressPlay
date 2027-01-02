-- class: WARLOCK
-- The button for the Healthstone, drawn large: for the player, and in a trade with somebody of a lower level.
for _, id in ipairs({ 706, 688, 6201, 6202, 5699, 11729, 11730 }) do known[id] = true end
auras[706], pet, bags[9421], bags[6265] = true, true, 1, 7
world("warlock", 0.22)
caption("A Healthstone for everyone", "Open a trade, and the same button serves the other player.")
local function card(x, edge, title, color, rows)
  local f = CreateFrame("Frame", nil, stage)
  f:SetSize(280, 290)
  Style.Box(f, "round10", "panel"):SetAlpha(0.88)
  if edge then Style.Box(f, "edge10", "next", "ARTWORK") end
  place(f, x, -45, 2)
  f:SetFrameStrata("LOW") -- below the button
  text(36, x, 190, title, color)
  for _, q in ipairs(ns.Button.look.frame.Buttons) do
    if q.button.need.key == "health" then q:SetSize(38, 38) place(q, x, 85, 3.6) else q:Hide() end
  end
  for i, row in ipairs(rows) do
    local y = -50 - (i - 1) * 110
    text(32, x, y, row[1]) text(27, x, y - 43, row[2], SOFT)
  end
  text(26, x, -285, rows.last, color)
end
look("circle")
card(-620, false, "For you", BLUE, { { "Left-click", "Use it" }, { "Right-click", "Make a new one" }, last = "Always your best" })
another()
bags[9421], bags[5509] = 0, 1
trading, partner = true, 25
look("circle")
card(-20, true, "In a trade with a level 25", GOLD, { { "Left-click", "Puts it in the trade" }, { "Right-click", "Makes one for them" },
  last = "Always the best for their level" })

-- Only the small buttons, drawn large.
auras[1460], auras[6117] = true, true bags[2288], bags[1113], bags[5513], bags[5514] = 20, 12, 1, 1 known[3552] = true
ns.DB.char.picks.gem = { [759] = true, [3552] = true }
look("ring")
caption("Drink, eat, conjure", "Water, food and mana gems, with how many you have left.")
for i, q in ipairs(ns.Button.look.frame.Quick) do
  local x = (i - 2) * 400
  q:SetSize(38, 38)
  place(q, x, 90, 6)
  text(36, x, -80, q.button.need.name)
end
for i, column in ipairs({ { "", "For you", "Trading water or food" }, { "Left-click", "Use it", "Hand over a stack they can use" },
  { "Right-click", "Conjure more", "Conjure for their level" } }) do
  local y = -185 - (i - 1) * 75
  text(32, -560, y, column[1], nil, "LEFT")
  text(i == 1 and 32 or 27, -250, y, column[2], i > 1 and SOFT or BLUE, "LEFT")
  text(i == 1 and 32 or 27, 130, y, column[3], i > 1 and SOFT or GOLD, "LEFT")
end

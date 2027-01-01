known[3552] = true look("ring") ns.Settings.Toggle()
world("4_yours")
caption("Make it yours", "Press what you want. Everything changes at once.")
place(PressPlaySettings, -560, -60, 1.5)
for i, row in ipairs({ { "Two looks, four themes", "A round button or a bar, in three sizes" },
  { "You decide how much", "20, 40, 60 or your own number, for a whole raid" }, { "Put it anywhere", "Hold Shift and drag, then lock it in place" },
  { "Keys for everything", "Also for each teleport and portal" } }) do
  local y = 190 - (i - 1) * 155
  text(38, -190, y, row[1], nil, "LEFT") text(25, -190, y - 46, row[2], SOFT, "LEFT")
end

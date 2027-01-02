known[3552] = true look("circle") ns.Settings.Toggle()
world("mage_right")
caption("Make it yours", "Press what you want. Everything changes at once.")
place(PressPlaySettings, -560, -110, 1.22)
for i, row in ipairs({ { "Only what you want", "Turn off what you do not need" },
  { "You decide how much", "And when PressPlay tells you to make more" }, { "Put it anywhere", "Hold Shift and drag, then lock it in place" },
  { "Keys for everything", "Also for each teleport and portal" } }) do
  local y = 190 - (i - 1) * 155
  text(38, -190, y, row[1], nil, "LEFT") text(25, -190, y - 46, row[2], SOFT, "LEFT")
end

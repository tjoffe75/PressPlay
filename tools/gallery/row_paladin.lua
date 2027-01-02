-- class: PALADIN
-- Every blessing as a button of its own, as in the look "free".
for _, id in ipairs({ 465, 19740, 19742, 20217, 25782, 25894, 25898 }) do known[id] = true end
auras[465], auras[19740] = true, true
bags[21177] = 12
ns.DB.ui.sideRow = true look("free") refresh()
world("paladin", 0.3)
caption("Every blessing, one click away", "Each one you have learned is a button of its own, also in a fight.")
local row = ns.BigButton.looks.free.frame.Row
place(row, -380, 120, 3.6)
for i, name in ipairs({ "Might", "Wisdom", "Kings" }) do
  local x = row.Tiles[i]:GetCenter() * 3.6 - 960
  text(26, x, 256, name)
end
text(36, -600, -130, "Left-click", BLUE) text(26, -600, -182, "For your target, or for you", SOFT)
text(36, -160, -130, "Right-click", BLUE) text(26, -160, -182, "For the whole class", SOFT)
text(26, -380, -290, "The ring shows which one you have now.", SOFT)
text(26, -380, -332, "The number is your Symbols of Kings.", SOFT)

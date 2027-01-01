-- Both looks side by side, in the same moment: they do the same thing.
auras[1460], auras[6117] = true, true bags[2288] = 8
look("ring")
local ring = ns.Button.holder
another()
look("bar")
world("1_ready")
caption("Always prepared", "See what is missing, and press for the next thing.")
place(ring, -560, 60, 2.2)
place(ns.Button.holder, 440, 130, 1.8)
text(36, -560, 245, "Button") text(36, 440, 245, "Bar")
text(28, 0, -310, "Two looks, the same help. Choose the one you like.", SOFT)
for i, row in ipairs({ { BLUE, "Done" }, { GOLD, "Next" }, { GREY, "Still to do" } }) do
  local x = -330 + (i - 1) * 260
  local dot = Style.Picture(stage, 26, "disc", nil, "ARTWORK")
  dot:SetPoint("CENTER", stage, "CENTER", x, -390) dot:SetVertexColor(unpack(row[1]))
  text(30, x + 30, -390, row[2], nil, "LEFT")
end

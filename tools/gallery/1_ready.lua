-- Both looks side by side, in the same moment: they do the same thing.
auras[1460], auras[6117] = true, true bags[2288] = 8
look("ring")
local ring = ns.Button.holder
-- The addon only has one look at a time, so the bar gets a button of its own here.
ns.Button.looks.ring.frame, ns.Button.holder, ns.Quick.list, ns.Quick.casts = nil, nil, {}, {}
look("bar")
caption("Always prepared", "See what is missing, and press for the next thing.")
place(ring, -560, 20, 2.7)
place(ns.Button.holder, 330, 20, 2)
text(26, -235, 20, "or", SOFT)
text(36, -560, 250, "Button") text(36, 330, 250, "Bar")
text(26, 0, -250, "Two looks, the same help. Choose the one you like.", SOFT)
for i, row in ipairs({ { BLUE, "Done" }, { GOLD, "Next" }, { GREY, "Still to do" } }) do
  local x = -330 + (i - 1) * 260
  local dot = Style.Picture(stage, 26, "disc", nil, "ARTWORK")
  dot:SetPoint("CENTER", stage, "CENTER", x, -390) dot:SetVertexColor(unpack(row[1]))
  text(30, x + 30, -390, row[2], nil, "LEFT")
end

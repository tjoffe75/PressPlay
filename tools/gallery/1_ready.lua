-- The circle and the bar side by side, in the same moment, with a word at every button: each of them can be pressed.
auras[1460], auras[6117] = true, true bags[2288] = 8 bags[5514] = 1
look("ring")
local ring, big, small, side, both = ns.Button.holder, ns.Button.action, ns.Quick.list, ns.Button.side, ns.Quick.combos
another()
look("bar")
world("1_ready")
caption("Every icon is a button", "The big one does the next thing. The others are there whenever you want them.")
place(ring, -520, 20, 2.2)
place(ns.Button.holder, 440, 50, 1.9)
text(36, -520, 275, "Circle", BLUE) text(36, 440, 275, "Bar", BLUE)
-- A word and a thin line to the button it is about.
local function mark(button, str, to)
  local line = words:CreateTexture(nil, "ARTWORK")
  line:SetColorTexture(0.78, 0.83, 0.88, 0.8)
  local fs = text(27, 0, 0, str)
  fs:ClearAllPoints()
  if to == "right" then
    line:SetSize(34, 2) line:SetPoint("LEFT", button, "RIGHT", 7, 0) fs:SetPoint("LEFT", line, "RIGHT", 12, 0)
  elseif to == "left" then
    line:SetSize(34, 2) line:SetPoint("RIGHT", button, "LEFT", -7, 0) fs:SetPoint("RIGHT", line, "LEFT", -12, 0)
  elseif to == "up" then
    line:SetSize(2, 26) line:SetPoint("BOTTOM", button, "TOP", 0, 7) fs:SetPoint("BOTTOM", line, "TOP", 0, 9)
  end
end
local DO = { "Drink", "Eat", "Use gem" }
for i, b in ipairs(small) do mark(b, DO[i], "right") end
for _, b in ipairs(both) do mark(b, "Both", "left") end
mark(side, "Teleport", "up")
mark(ns.Button.action, "Next thing", "up") mark(ns.Button.side, "Teleport", "up")
for _, b in ipairs(ns.Quick.casts) do mark(b, "Cast", "up") end
for i, b in ipairs(ns.Quick.list) do mark(b, ({ "Drink", "Eat", "Gem" })[i], "up") end
for _, b in ipairs(ns.Quick.combos) do mark(b, "Both", "up") end
small[1].Live:Over(true) ns.Quick.list[1].Live:Over(true) -- as with the mouse over it
-- The simulator mixes light more strongly than the game does.
for _, b in ipairs({ small[1], ns.Quick.list[1] }) do b.Live.sheet.Fill:SetAlpha(0.03) end
text(28, 0, -310, "The same buttons in every look. Choose the one you like.", SOFT)
for i, row in ipairs({ { BLUE, "Done" }, { GOLD, "Next" }, { GREY, "Still to do" } }) do
  local x = -330 + (i - 1) * 260
  local dot = Style.Picture(stage, 26, "disc", nil, "ARTWORK")
  dot:SetPoint("CENTER", stage, "CENTER", x, -390) dot:SetVertexColor(unpack(row[1]))
  text(30, x + 30, -390, row[2], nil, "LEFT")
end

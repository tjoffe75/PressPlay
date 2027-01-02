-- The circle, large, with a word at every button: each of them can be pressed.
auras[1460], auras[6117] = true, true bags[2288] = 8 bags[5514] = 1
look("circle")
world("mage_right")
caption("One button for the next thing", "It sees what is missing. Press until everything is lit.")
local X, Y = -260, -40
place(ns.Button.holder, X, Y, 3.3)
-- A word and a thin line to the button it is about.
local function mark(button, str, more, left)
  local line = words:CreateTexture(nil, "ARTWORK")
  line:SetColorTexture(0.78, 0.83, 0.88, 0.8) line:SetSize(40, 2)
  local a, b, way = left and "RIGHT" or "LEFT", left and "LEFT" or "RIGHT", left and -1 or 1
  line:SetPoint(a, button, b, 26 * way, 0)
  local one, two = text(32, 0, 0, str, nil, a), text(24, 0, 0, more, SOFT, a)
  one:ClearAllPoints() one:SetPoint(a, line, b, 16 * way, 16)
  two:ClearAllPoints() two:SetPoint(a, line, b, 16 * way, -20)
end
for i, b in ipairs(ns.SmallButtons.list) do
  mark(b, ({ "Drink", "Eat", "Mana gem" })[i], ({ "Right-click conjures more", "Right-click conjures more", "Right-click makes a new one" })[i])
end
for _, b in ipairs(ns.SmallButtons.combos) do mark(b, "Eat and drink", "Both with one click", true) end
mark(ns.Button.side, "Teleport", "Or open a portal", true)
for i, row in ipairs({ { BLUE, "Done" }, { GOLD, "Next" }, { GREY, "Still to do" } }) do
  local x = X - 230 + (i - 1) * 190
  local dot = Style.Picture(stage, 26, "disc", nil, "ARTWORK")
  dot:SetPoint("CENTER", stage, "CENTER", x, -440) dot:SetVertexColor(unpack(row[1]))
  text(30, x + 28, -440, row[2], nil, "LEFT")
end

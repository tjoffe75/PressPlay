-- The three looks with the same content, each in a box of its own together with its words.
auras[1460] = true bags[2288], bags[2136], bags[5514] = 20, 20, 1
ns.DB.ui.y = 0
look("circle") local circle = ns.BigButton.holder another()
look("bar") local bar = ns.BigButton.holder another()
look("free") local free = ns.BigButton.looks.free.frame
world("mage", 0.3, 0.44)
caption("Three looks, the same help", "Choose the one you like. Every one has four themes, in the size you want.")
-- x and y are its middle. The name stands at the top, and the line at the bottom.
local function box(x, y, width, height, name, line)
  local f = CreateFrame("Frame", nil, stage)
  f:SetFrameStrata("LOW")
  f:SetPoint("CENTER", stage, "CENTER", x, y)
  f:SetSize(width, height)
  Style.Box(f, "round10", "panel"):SetAlpha(0.88)
  Style.Box(f, "edge10", "muted", "BORDER"):SetAlpha(0.7)
  text(38, x, y + height / 2 - 50, name, BLUE) text(27, x, y - height / 2 + 42, line)
end
box(-600, -80, 560, 800, "Circle", "All around one button")
box(300, 145, 1160, 350, "Bar", "All in one row")
box(300, -275, 1160, 410, "Free", "Each part where you want it")
place(circle, -600, -70, 2.1) place(bar, 300, 140, 1.7)
place(ns.BigButton.holder, 300, -245, 1.6)
free.Own:ClearAllPoints() free.Own:SetPoint("CENTER", ns.BigButton.holder, "CENTER", -210, 20) -- as if the player had moved them
free.Small:ClearAllPoints() free.Small:SetPoint("CENTER", ns.BigButton.holder, "CENTER", 215, 0)

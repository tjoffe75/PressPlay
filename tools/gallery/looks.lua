-- The three looks with the same content.
auras[1460] = true bags[2288], bags[2136], bags[5514] = 20, 20, 1
ns.DB.ui.y = 0
look("circle") local circle = ns.Button.holder another()
look("bar") local bar = ns.Button.holder another()
look("free") local free = ns.Button.looks.free.frame
world("far")
caption("Three looks, the same help", "Choose the one you like. Every one has four themes, in the size you want.")
place(circle, -600, 10, 1.8) place(bar, 440, 130, 1.5)
place(ns.Button.holder, 0, -270, 1.7)
free.Own:ClearAllPoints() free.Own:SetPoint("CENTER", ns.Button.holder, "CENTER", -125, 45) -- as if the player had moved them
free.Small:ClearAllPoints() free.Small:SetPoint("CENTER", ns.Button.holder, "CENTER", 205, -35)
for _, t in ipairs({ { -600, 280, "Circle", "All around one button" }, { 440, 280, "Bar", "All in one row" },
  { -600, -290, "Free", "Three parts, each where you want it" } }) do
  text(38, t[1], t[2], t[3], BLUE) text(27, t[1], t[2] - 48, t[4])
end

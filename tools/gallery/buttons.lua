-- The circle, large, with a word at every button: each of them can be pressed.
auras[1460], auras[6117] = true, true bags[2288] = 8 bags[5514] = 1
look("circle")
world("mage_right")
caption("One button for the next thing", "It sees what is missing. Press until everything is lit.")
local X, Y = -260, -40
place(ns.BigButton.holder, X, Y, 3.3)
for i, b in ipairs(ns.SmallButtons.list) do
  mark(b, ({ "Drink", "Eat", "Mana gem" })[i], ({ "Right-click conjures more", "Right-click conjures more", "Right-click makes a new one" })[i])
end
for _, b in ipairs(ns.SmallButtons.combos) do mark(b, "Eat and drink", "Both with one click", true) end
mark(ns.BigButton.side, "Teleport", "Or open a portal", true)
colors(X)

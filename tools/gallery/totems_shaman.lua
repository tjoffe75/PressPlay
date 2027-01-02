-- class: SHAMAN
-- The row of totems, with one of its lists open.
for _, e in ipairs(ns.Class.totems) do for _, c in ipairs(e.choices) do known[c.spells[1]] = true end end known[66842] = true
standing = { [1] = { C_Spell.GetSpellTexture(3599), 42 }, [2] = { C_Spell.GetSpellTexture(8075), 255 } }
look("circle")
world("shaman", 0.1, 0.44)
caption("Your totems, one click away", "You see which ones stand, and how long each has left.")
local row = ns.TotemRow.row
place(row, -330, 190, 2.8)
local list = row.Buttons[3].Menu
place(list, -330, -165, 2)
for i, line in ipairs({ { "Left-click", "Puts down the one you have chosen" }, { "Right-click", "Opens the list, in a fight too" },
  { "Call", "Call of the Elements, all at once" }, { "Your own key bindings", "One for each button" } }) do
  local y = 210 - (i - 1) * 150
  text(36, 250, y, line[1], BLUE, "LEFT") text(26, 250, y - 46, line[2], SOFT, "LEFT")
end

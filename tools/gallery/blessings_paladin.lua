-- class: PALADIN
-- The window for who gives what, with three paladins. One of them has neither PallyPower nor PressPlay.
for _, need in ipairs(ns.Class.needs) do
  for _, part in ipairs(need.choices or { need }) do known[part.spells[1]] = true end
end
IsInGroup = function() return true end
UnitIsGroupLeader = function(unit) return unit == "player" end
for i, m in ipairs({ { "Anna Ljung", "PALADIN" }, { "Bo Ek", "PALADIN" }, { "Gorm Sten", "WARRIOR" }, { "Mia Ros", "MAGE" }, { "Ida Berg", "PRIEST" } }) do
  group[i] = { unit = "party" .. i, name = m[1]:match("%a+"), full = m[1], class = m[2], level = 60, has = {}, mine = {} }
end
look("circle")
local B = ns.Blessings
ns.PallyPower.Hear("Anna Ljung", "SELF 101010nnnnnn@nnnnnnnnn")
B.Share() B.Row("Me Myself").people["Gorm Sten"] = "wisdom"
ns.BlessingsWindow.Toggle()
world("paladin", 0.3, 0.44)
caption("Blessings: who gives what", "One window for the whole group. It understands PallyPower.")
place(PressPlayBlessings, 0, -75, 2.1)
text(27, 0, -490, "Share it out with one click, or click a blessing to change it.", SOFT)

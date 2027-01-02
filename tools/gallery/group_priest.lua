-- class: PRIEST
-- The same picture as group.lua, for a priest.
for _, id in ipairs({ 1243, 588, 14752 }) do known[id] = true auras[id] = true end
local function party(...)
  for i, m in ipairs({ ... }) do group[i] = { unit = "party" .. i, name = m[1], class = m[2], level = 60, has = { [C_Spell.GetSpellName(14752)] = true } } end
end
party({ "Anna", "MAGE" }, { "Bo", "DRUID" })
look("circle")
local ring = ns.BigButton.holder
another()
party({ "Anna", "MAGE" }, { "Bo", "DRUID" }, { "Gorm", "WARRIOR" }, { "Skugga", "ROGUE" })
known[21562], bags[17028] = true, 12
look("bar")
world("priest")
caption("Look after your group", "See who misses Fortitude or Divine Spirit, and give it with one press.")
place(ring, -610, 60, 2.2)
place(ns.BigButton.holder, 570, 75, 1.7)
for x, rows in pairs({ [-610] = { "One at a time", "You see who is next,", "and how many are left." },
  [570] = { "Or all at once", "With three or more without it,", "you are offered the prayer." } }) do
  text(38, x, -210, rows[1], BLUE) text(27, x, -264, rows[2], SOFT) text(27, x, -304, rows[3], SOFT)
end

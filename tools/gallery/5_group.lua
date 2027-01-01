-- The buff for the others, one by one and all at once.
for _, need in ipairs(ns.Class.needs) do for i, item in ipairs(need.items or {}) do bags[item] = need.kind == "set" and (i == 1 and 1 or 0) or 20 end end
bags[22895] = nil -- rank 7 of the food, which cannot be had yet
auras[1459], auras[6117] = true, true
local function party(...)
  for i, m in ipairs({ ... }) do group[i] = { unit = "party" .. i, name = m[1], class = m[2], level = 60, has = {} } end
end
party({ "Anna", "PRIEST" }, { "Bo", "DRUID" })
look("ring")
local ring = ns.Button.holder
another()
party({ "Anna", "PRIEST" }, { "Bo", "DRUID" }, { "Gorm", "WARRIOR" }, { "Skugga", "ROGUE" })
known[23028], bags[17020] = true, 12
look("bar")
world("5_group")
caption("Look after your group", "See who misses Arcane Intellect, and give it with one press.")
place(ring, -610, 75, 2.2)
text(36, -610, 265, "Look 1: Button") text(36, 520, 265, "Look 2: Bar")
place(ns.Button.holder, 520, 155, 1.6)
text(36, -610, -250, "One at a time")
text(26, -610, -302, "The button shows who is next,", SOFT)
text(26, -610, -342, "and how many are left.", SOFT)
text(36, 520, -250, "Or all at once")
text(26, 520, -302, "With three or more without it,", SOFT)
text(26, 520, -342, "you are offered Arcane Brilliance.", SOFT)
text(28, 0, -450, "Two looks, the same help. Both do it one at a time or all at once.")

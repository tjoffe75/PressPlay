-- The buff for the others, one by one and all at once.
for _, need in ipairs(ns.Class.needs) do for i, item in ipairs(need.items or {}) do bags[item] = need.kind == "set" and (i == 1 and 1 or 0) or 20 end end
bags[22895] = nil -- rank 7 of the food, which cannot be had yet
auras[1459], auras[6117] = true, true
local function party(...)
  for i, m in ipairs({ ... }) do group[i] = { unit = "party" .. i, name = m[1], class = m[2], level = 60, has = {} } end
end
party({ "Anna", "PRIEST" }, { "Bo", "DRUID" })
look("circle")
local ring = ns.BigButton.holder
another()
party({ "Anna", "PRIEST" }, { "Bo", "DRUID" }, { "Gorm", "WARRIOR" }, { "Skugga", "ROGUE" })
known[23028], bags[17020] = true, 12
look("bar")
world("mage")
caption("Look after your group", "See who misses Arcane Intellect, and give it with one press.")
place(ring, -610, 60, 2.2)
place(ns.BigButton.holder, 530, 75, 1.55)
text(38, -610, -210, "One at a time", BLUE)
text(27, -610, -264, "You see who is next,", SOFT)
text(27, -610, -304, "and how many are left.", SOFT)
text(38, 530, -210, "Or all at once", BLUE)
text(27, 530, -264, "With three or more without it,", SOFT)
text(27, 530, -304, "you are offered Arcane Brilliance.", SOFT)

-- The buff for the others, and the bar for Polymorph.
for _, need in ipairs(ns.Class.needs) do for i, item in ipairs(need.items or {}) do bags[item] = need.kind == "set" and (i == 1 and 1 or 0) or 20 end end
auras[1459], auras[6117], known[118] = true, true, true
for i, m in ipairs({ { "Anna", "PRIEST" }, { "Bo", "DRUID" } }) do
  group[i] = { unit = "party" .. i, name = m[1], class = m[2], level = 60, has = {} }
end
look("ring")
local open = ns.Settings.IsOpen ns.Settings.IsOpen = function() return true end ns.Hold.Preview() ns.Settings.IsOpen = open
caption("Look after your group", "See who misses your buff, and how long your sheep will sleep.")
place(ns.Button.holder, -460, 90, 2.7)
place(ns.Hold.looks[1], 430, 90, 3.1)
text(36, -460, -210, "Arcane Intellect for everyone")
text(26, -460, -262, "One press for each player who misses it,", SOFT)
text(26, -460, -302, "or Arcane Brilliance for all at once.", SOFT)
text(36, 430, -210, "Polymorph timer")
text(26, 430, -262, "Shows how long it holds,", SOFT)
text(26, 430, -302, "and goes away when the enemy wakes up.", SOFT)

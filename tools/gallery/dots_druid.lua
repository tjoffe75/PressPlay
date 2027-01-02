-- class: DRUID
-- What is on the target, for each form.
for _, dot in ipairs(ns.Class.dots) do known[dot.spells[1]] = true end
look("circle") ns.Settings.Toggle() openPage("Controls")
local D, rows = ns.Dots, {
  { "No form, or Moonkin", "moonfire", "swarm", "faerie" }, { "Cat", "rake", "rip", "faerie_cat" },
  { "Bear", "lacerate", "roar", "faerie_bear" }, { "A friend as target", "rejuvenation", "regrowth" } }
-- The examples of a set are made when it is shown: show each of them once.
for _, row in ipairs(rows) do
  for _, dot in ipairs(ns.Class.dots) do if dot.key == row[2] then D.sample = ns.DotSets.With(dot) D.Preview() end end
end
PressPlaySettings:Hide()
world("druid", 0.1, 0.7)
caption("What belongs to your form", "How long each has left on your target. What is missing is dim.")
for i, row in ipairs(rows) do
  local y = 235 - (i - 1) * 175
  text(36, -470, y - 10, row[1], BLUE, "RIGHT")
  for n = 2, #row do place((row[n] == "faerie_cat" and D.lacks or D.examples).icons[row[n]], -360 + (n - 2) * 160, y, 1.9) end
end

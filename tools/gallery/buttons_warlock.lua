-- class: WARLOCK
-- The same picture as buttons.lua, for a warlock.
for _, id in ipairs({ 706, 688, 697, 6201, 2362, 6366, 693, 1120 }) do known[id] = true end
auras[706], pet, bags[5232], bags[6265] = true, true, 1, 7
ns.Choices.Cast(688)
look("circle")
ns.CastTarget.Sent("Anna") ns.Given.Cast(20707) refresh()
world("warlock", 0.22)
caption("One button for the next thing", "It sees what is missing. Press until everything is lit.")
place(ns.BigButton.holder, -390, -40, 3.3)
for i, row in ipairs({ { "Demon", "Right-click for the next one" }, { "Healthstone", "Right-click makes a new one" },
  { "Spellstone", "Right-click for Firestone" }, { "Soulstone", "Who has it, how long" } }) do
  mark(ns.SmallButtons.list[i], row[1], row[2], i == 1, i == 4 and 150 or nil)
end
text(28, -735, -108, "Soul Shards")
colors(-390)

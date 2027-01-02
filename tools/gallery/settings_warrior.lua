-- class: WARRIOR
for _, list in ipairs({ ns.Class.needs, ns.Class.extras, ns.Class.dots, ns.Class.holds }) do for _, x in ipairs(list) do known[x.spells[1]] = true end end
for _, x in ipairs(ns.Class.openings) do known[x.press[1]] = true end
ns.Game.InForm = function(id) return id == 2457 end
world("warrior", 0.1, 0.7)
settingsPage("Controls", "The settings for warriors. Everything changes at once.", {
  { "Only the stances you use", "Turn off the others" }, { "Choose what you see", "Click an icon to take it away" },
  { "A key for everything", "Each stance can have its own" } })

-- class: DRUID
for _, list in ipairs({ ns.Class.needs, ns.Class.extras, ns.Class.dots, ns.Class.holds }) do for _, x in ipairs(list) do known[x.spells[1]] = true end end
world("druid", 0.1, 0.7)
settingsPage("Controls", "The settings for druids. Everything changes at once.", {
  { "Only the forms you use", "Turn off the others" }, { "Choose what you see", "Click an icon to take it away" },
  { "A key for everything", "Each form can have its own" } })

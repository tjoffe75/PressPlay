-- class: PRIEST
for _, need in ipairs(ns.Class.needs) do known[need.spells[1]] = true end
world("priest", 0.2)
settingsPage("Ready", "The settings for priests. Everything changes at once.", {
  { "Only what you want", "Turn off what you do not need" }, { "For you and your group", "Fortitude and Divine Spirit" },
  { "Shadow Protection", "Turn it on when you need it" }, { "Touch of Weakness", "For the undead, if you want it" },
  { "Your own key bindings", "For Fear Ward and Desperate Prayer" } })

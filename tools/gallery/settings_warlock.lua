-- class: WARLOCK
for _, need in ipairs(ns.Class.needs) do
  for _, part in ipairs(need.choices or { need }) do known[part.spells[1]] = true end
end
world("warlock", 0.25)
settingsPage("Ready", "The settings for warlocks. Everything changes at once.", {
  { "Only what you want", "Turn off what you do not need" }, { "Choose your demon", "Or let PressPlay remember the last one" },
  { "Spellstone or Firestone", "PressPlay keeps it on your weapon" }, { "Soulstone", "Turn it on, and it is kept ready" },
  { "Your own key bindings", "For each demon and your stones" } })

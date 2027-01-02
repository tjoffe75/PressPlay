-- class: HUNTER
for _, list in ipairs({ ns.Class.needs, ns.Class.extras }) do for _, need in ipairs(list) do
  for _, part in ipairs(need.choices or { need }) do known[part.spells[1]] = true end
end end
world("hunter", 0.2, 0.66)
settingsPage("Ready", "The settings for hunters. Everything changes at once.", {
  { "Only what you want", "Turn off what you do not need" }, { "Choose your aspect", "The button keeps it up" },
  { "Two aspects", "One for each click" },
  { "Your own key bindings", "For your aspects, your pet and its food" } })

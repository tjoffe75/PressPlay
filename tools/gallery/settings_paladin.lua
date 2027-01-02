-- class: PALADIN
for _, need in ipairs(ns.Class.needs) do
  for _, part in ipairs(need.choices or { need }) do known[part.spells[1]] = true end
end
for _, seal in ipairs(ns.Class.extras[1].choices) do known[seal.spells[1]] = true end
world("paladin", 0.3)
settingsPage("Ready", "The settings for paladins. Everything changes at once.", {
  { "Only what you want", "Turn off what you do not need" }, { "Choose your aura", "Or let PressPlay take the first one missing" },
  { "Choose your blessing", "For you. Your group gets what suits it" }, { "Pick your two Seals", "One for each click" },
  { "Your own key bindings", "For your Seals, Divine Shield and Lay on Hands" } })

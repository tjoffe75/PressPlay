-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "ROGUE",
  color = { 1, 0.96, 0.41 },
  needs = {
    { key = "main", name = "Poison, main hand", short = "Main", icon = "Ability_Poisons", kind = "weapon", hand = 16,
      click = "apply", items = { 6947, 6949, 6950, 8926, 8927, 8928 } },
    { key = "offhand", name = "Poison, off hand", short = "Off", icon = "Ability_Poisons", kind = "weapon", hand = 17,
      click = "apply", items = { 6947, 6949, 6950, 8926, 8927, 8928 } },
  },
})

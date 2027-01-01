-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "HUNTER",
  color = { 0.67, 0.83, 0.45 },
  needs = {
    { key = "aspect", name = "Aspect", short = "Aspect", icon = "Spell_Nature_RavenForm", kind = "buff", choices = {
      { key = "hawk", name = "Hawk", spells = { 13165, 14318, 14319, 14320, 14321, 14322, 25296 } },
      { key = "monkey", name = "Monkey", spells = { 13163 } },
      { key = "cheetah", name = "Cheetah", spells = { 5118 } } } },
    { key = "trueshot", name = "Trueshot Aura", short = "Aura", icon = "Ability_TrueShot", kind = "buff",
      spells = { 19506, 20905, 20906 } },
    { key = "pet", name = "Pet", short = "Pet", icon = "Ability_Hunter_BeastCall", kind = "pet", spells = { 883 } },
  },
})

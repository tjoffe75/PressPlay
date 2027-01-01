-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "SHAMAN",
  color = { 0, 0.44, 0.87 },
  needs = {
    { key = "shield", name = "Lightning Shield", short = "Shield", icon = "Spell_Nature_LightningShield", kind = "buff",
      spells = { 324, 325, 905, 945, 8134, 10431, 10432 } },
    { key = "weapon", name = "Weapon", short = "Weapon", icon = "Spell_Nature_RockBiter", kind = "weapon", hand = 16, choices = {
      { key = "rock", name = "Rockbiter", spells = { 8017, 8018, 8019, 10399, 16314, 16315, 16316 } },
      { key = "flame", name = "Flametongue", spells = { 8024, 8027, 8030, 16339, 16341, 16342 } } } },
  },
})

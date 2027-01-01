-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "DRUID",
  color = { 1, 0.49, 0.04 },
  needs = {
    { key = "mark", name = "Mark of the Wild", short = "Mark", icon = "Spell_Nature_Regeneration", kind = "buff", onOthers = true,
      spells = { 1126, 5232, 6756, 5234, 8907, 9884, 9885 }, auras = { 21849, 21850 } },
    { key = "thorns", name = "Thorns", short = "Thorns", icon = "Spell_Nature_Thorns", kind = "buff", onOthers = true,
      spells = { 467, 782, 1075, 8914, 9756, 9910 } },
  },
})

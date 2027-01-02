local ns = PressPlay

-- Everything that is special for a druid.
local lasting = ns.Classes.Lasting

ns.Classes.Register({
  token = "DRUID",
  color = { 1, 0.49, 0.04 },
  needs = {
    { key = "mark", name = "Mark of the Wild", short = "Mark", icon = "Spell_Nature_Regeneration", kind = "buff",
      onOthers = true, noForm = true, taught = { 1, 10, 20, 30, 40, 50, 60 },
      spells = { 1126, 5232, 6756, 5234, 8907, 9884, 9885 }, auras = { 21849, 21850 },
      together = { spells = { 21849, 21850 }, items = { 17021, 17026 }, word = "herbs" } },
    { key = "thorns", name = "Thorns", short = "Thorns", icon = "Spell_Nature_Thorns", kind = "buff", noForm = true,
      spells = { 467, 782, 1075, 8914, 9756, 9910 } },
  },
  small = "Forms",
  extras = {
    { key = "bear", name = "Bear Form", short = "Bear", icon = "Ability_Racial_BearForm", inCombat = true, form = true,
      spells = { 5487, 9634 } },
    { key = "cat", name = "Cat Form", short = "Cat", icon = "Ability_Druid_CatForm", inCombat = true, form = true,
      spells = { 768 } },
    { key = "travel", name = "Travel Form", short = "Travel", icon = "Ability_Druid_TravelForm", inCombat = true,
      form = true, spells = { 783 } },
    { key = "aquatic", name = "Aquatic Form", short = "Aquatic", icon = "Ability_Druid_AquaticForm", inCombat = true,
      form = true, spells = { 1066 } },
    { key = "moonkin", name = "Moonkin Form", short = "Moon", icon = "Spell_Nature_ForceOfNature", inCombat = true,
      form = true, spells = { 24858 } },
  },
  procs = {
    { key = "clearcasting", name = "Clearcasting", icon = "Spell_Shadow_ManaBurn", auras = { 16870 }, talent = { 16864 } },
    { key = "eclipse", name = "Eclipse", icon = "Spell_Arcane_StarFire", auras = { 408255 }, stacks = true,
      press = { 2912, 8949, 8950, 8951, 9875, 9876, 25298 }, talent = { 408248 } },
    { key = "swiftness", name = "Nature's Swiftness", icon = "Spell_Nature_RavenForm", auras = { 17116 }, timeless = true,
      talent = { 17116 } },
    lasting("barkskin", "Barkskin", "Spell_Nature_StoneClawTotem", 22812),
    lasting("regeneration", "Frenzied Regeneration", "Ability_BullRush", 22842),
    lasting("fury", "Tiger's Fury", "Ability_Mount_JungleTiger", 5217),
    lasting("innervate", "Innervate", "Spell_Nature_Lightning", 29166),
  },
  holds = {
    -- The last six are those of Nature's Grasp.
    { key = "roots", name = "Entangling Roots", icon = "Spell_Nature_StrangleVines",
      spells = { 339, 1062, 5195, 5196, 9852, 9853, 19975, 19974, 19973, 19972, 19971, 19970 } },
    { key = "hibernate", name = "Hibernate", icon = "Spell_Nature_Sleep", spells = { 2637, 18657, 18658 } },
    { key = "bash", name = "Bash", icon = "Ability_Druid_Bash", spells = { 5211, 6798, 8983 } },
  },
  dots = {
    { key = "moonfire", name = "Moonfire", icon = "Spell_Nature_StarFall", form = "none",
      spells = { 8921, 8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835 } },
    { key = "swarm", name = "Insect Swarm", icon = "Spell_Nature_InsectSwarm", form = "none",
      spells = { 5570, 24974, 24975, 24976, 24977 } },
    { key = "rake", name = "Rake", icon = "Ability_Druid_Disembowel", form = "cat", spells = { 1822, 1823, 1824, 9904 } },
    { key = "rip", name = "Rip", icon = "Ability_GhoulFrenzy", form = "cat",
      spells = { 1079, 9492, 9493, 9752, 9894, 9896 } },
    { key = "lacerate", name = "Lacerate", icon = "Ability_Druid_Lacerate", form = "bear", stacks = true,
      spells = { 1328617, 1328616, 414644, 1235826, 1235827 } },
    -- An enemy has these two only once, whoever did it.
    { key = "roar", name = "Demoralizing Roar", icon = "Ability_Druid_DemoralizingRoar", form = "bear", anyones = true,
      spells = { 99, 1735, 9490, 9747, 9898 } },
    { key = "faerie", name = "Faerie Fire", icon = "Spell_Nature_FaerieFire", anyones = true,
      spells = { 770, 778, 9749, 9907 } },
    { key = "rejuvenation", name = "Rejuvenation", icon = "Spell_Nature_Rejuvenation", onFriend = true,
      spells = { 774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 } },
    { key = "regrowth", name = "Regrowth", icon = "Spell_Nature_ResistNature", onFriend = true,
      spells = { 8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858 } },
  },
})

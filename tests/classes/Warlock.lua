-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "WARLOCK",
  color = { 0.53, 0.53, 0.93 },
  procs = { -- The numbers are from the old game: check them first
    { key = "nightfall", name = "Nightfall", icon = "Spell_Shadow_ShadowBolt", press = { 686 }, auras = { 17941 }, talent = { 18094, 18095 } },
  },
  needs = {
    { key = "armor", name = "Armor", short = "Armor", icon = "Spell_Shadow_RagingScream", kind = "buff", choices = {
      { key = "demon", name = "Demon Armor", spells = { 706, 1086, 11733, 11734, 11735 } },
      { key = "skin", name = "Demon Skin", spells = { 687, 696 } } } },
    { key = "pet", name = "Demon", short = "Demon", icon = "Spell_Shadow_SummonImp", kind = "pet", choices = {
      { key = "imp", name = "Imp", spells = { 688 } }, { key = "void", name = "Voidwalker", spells = { 697 } },
      { key = "succubus", name = "Succubus", spells = { 712 } }, { key = "hunter", name = "Felhunter", spells = { 691 } } } },
    { key = "stone", name = "Healthstone", short = "Stone", icon = "INV_Stone_04", kind = "set", label = "Healthstones",
      use = "use", make = "create", inCombat = true, names = { "Minor", "Lesser", "Normal", "Greater", "Major" },
      spells = { 6201, 6202, 5699, 11729, 11730 }, items = { 5512, 5511, 5509, 5510, 9421 }, levels = { 1, 12, 24, 36, 48 } },
    { key = "breath", name = "Unending Breath", short = "Breath", icon = "Spell_Shadow_DemonBreath", kind = "buff", onOthers = true,
      spells = { 5697 } },
  },
})

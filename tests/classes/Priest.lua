-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "PRIEST",
  color = { 1, 1, 1 },
  reminders = {
    { key = "shield", name = "Power Word: Shield", icon = "Spell_Holy_PowerWordShield",
      spells = { 17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901 }, after = { aura = 6788, seconds = 15 } },
  },
  holds = {
    { key = "control", name = "Mind Control", icon = "Spell_Shadow_ShadowWordDominate", spells = { 605, 10911, 10912 } },
    { key = "shackle", name = "Shackle Undead", icon = "Spell_Nature_Slow", spells = { 9484, 9485, 10955 } },
  },
  needs = {
    { key = "fort", name = "Fortitude", short = "Fort", icon = "Spell_Holy_WordFortitude", kind = "buff", onOthers = true,
      spells = { 1243, 1244, 1245, 2791, 10937, 10938 }, auras = { 21562, 21564 },
      together = { spells = { 21562, 21564 }, items = { 17028, 17029 }, word = "candles" } },
    { key = "fire", name = "Inner Fire", short = "Fire", icon = "Spell_Holy_InnerFire", kind = "buff",
      spells = { 588, 7128, 602, 1006, 10951, 10952 } },
    { key = "spirit", name = "Spirit", short = "Spirit", icon = "Spell_Holy_DivineSpirit", kind = "buff", onOthers = true,
      spells = { 14752, 14818, 14819, 27841 }, auras = { 27681 } },
  },
})

-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "PALADIN",
  color = { 0.96, 0.55, 0.73 },
  needs = {
    { key = "blessing", name = "Blessing", short = "Blessing", icon = "Spell_Holy_FistOfJustice", kind = "buff", onOthers = true,
      choices = {
        { key = "might", name = "Might", spells = { 19740, 19834, 19835, 19836, 19837, 19838, 25291 } },
        { key = "wisdom", name = "Wisdom", spells = { 19742, 19850, 19852, 19853, 19854, 25290 } },
        { key = "kings", name = "Kings", spells = { 20217 } } } },
    { key = "aura", name = "Aura", short = "Aura", icon = "Spell_Holy_DevotionAura", kind = "buff", choices = {
      { key = "devotion", name = "Devotion", spells = { 465, 10290, 643, 10291, 1032, 10292, 10293 } },
      { key = "retribution", name = "Retribution", spells = { 7294, 10298, 10299, 10300, 10301 } } } },
    { key = "fury", name = "Righteous Fury", short = "Fury", icon = "Spell_Holy_SealOfFury", kind = "buff", spells = { 25780 } },
  },
})

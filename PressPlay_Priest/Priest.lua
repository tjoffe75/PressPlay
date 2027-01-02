local ns = PressPlay

-- Everything that is special for a priest.
ns.Classes.Register({
  token = "PRIEST",
  color = { 1, 1, 1 },
  needs = {
    { key = "fortitude", name = "Fortitude", short = "Fortitude", icon = "Spell_Holy_WordFortitude", kind = "buff",
      onOthers = true, taught = { 1, 12, 24, 36, 48, 60 },
      spells = { 1243, 1244, 1245, 2791, 10937, 10938 }, auras = { 21562, 21564 },
      together = { spells = { 21562, 21564 }, items = { 17028, 17029 }, word = "candles" } },
    { key = "fire", name = "Inner Fire", short = "Fire", icon = "Spell_Holy_InnerFire", kind = "buff",
      few = 5, -- of 20 hits
      spells = { 588, 7128, 602, 1006, 10951, 10952 } },
    { key = "spirit", name = "Divine Spirit", short = "Spirit", icon = "Spell_Holy_DivineSpirit", kind = "buff",
      onOthers = true, last = { WARRIOR = true, ROGUE = true }, taught = { 30, 40, 50, 60 },
      spells = { 14752, 14818, 14819, 27841 }, auras = { 27681 },
      together = { spells = { 27681 }, items = { 17029 }, word = "candles" } },
    { key = "form", name = "Shadowform", short = "Form", icon = "Spell_Shadow_Shadowform", kind = "buff",
      spells = { 15473 } },
    -- Only of use against some enemies.
    { key = "protection", name = "Shadow Protection", short = "Shadow", icon = "Spell_Shadow_AntiShadow", kind = "buff",
      offAtFirst = true, onOthers = true, taught = { 30, 42, 56 },
      spells = { 976, 10957, 10958 }, auras = { 27683 },
      together = { spells = { 27683 }, items = { 17029 }, word = "candles" } },
    -- Only the undead have it, and not all of them want it.
    { key = "touch", name = "Touch of Weakness", short = "Touch", icon = "Spell_Shadow_DeadofNight", kind = "buff",
      offAtFirst = true, spells = { 2652, 19261, 19262, 19264, 19265, 19266 } },
  },
  extras = {
    { key = "ward", name = "Fear Ward", short = "Ward", icon = "Spell_Holy_Excorcism", onOthers = true, inCombat = true,
      spells = { 6346 } },
    { key = "prayer", name = "Desperate Prayer", short = "Prayer", icon = "Spell_Holy_Restoration", inCombat = true,
      spells = { 13908, 19236, 19238, 19240, 19241, 19242, 19243 } },
  },
  holds = {
    { key = "shackle", name = "Shackle Undead", icon = "Spell_Nature_Slow", spells = { 9484, 9485, 10955 } },
    { key = "control", name = "Mind Control", icon = "Spell_Shadow_ShadowWordDominate", spells = { 605, 10911, 10912 } },
  },
  dots = {
    { key = "pain", name = "Shadow Word: Pain", icon = "Spell_Shadow_ShadowWordPain",
      spells = { 589, 594, 970, 992, 2767, 10892, 10893, 10894 } },
    { key = "plague", name = "Devouring Plague", icon = "Spell_Shadow_DevouringPlague",
      spells = { 2944, 19276, 19277, 19278, 19279, 19280 } },
  },
  reminders = {
    -- It leaves Weakened Soul.
    { key = "shield", name = "Power Word: Shield", icon = "Spell_Holy_PowerWordShield",
      spells = { 17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901 }, after = { aura = 6788, seconds = 15 } },
  },
  -- What lights up in a fight, for all three trees of talents.
  procs = {
    { key = "purpose", name = "Holy Purpose", icon = "Spell_Holy_HolyNova", press = { 15237 }, auras = { 1284536 },
      talent = { 14909 } },
    { key = "focus", name = "Inner Focus", icon = "Spell_Frost_WindWalkOn", auras = { 14751 }, timeless = true,
      talent = { 14751 } },
    { key = "infusion", name = "Power Infusion", icon = "Spell_Holy_PowerInfusion", auras = { 10060 }, talent = { 10060 } },
    { key = "tap", name = "Spirit Tap", icon = "Spell_Shadow_Requiem", auras = { 15271 }, talent = { 15270 } },
  },
})

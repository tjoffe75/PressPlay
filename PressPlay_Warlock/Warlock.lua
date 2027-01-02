local ns = PressPlay

-- Everything that is special for a warlock.
local SHARD = { item = 6265, name = "Soul Shard" }
local RANKS = { "Minor", "Lesser", "Normal", "Greater", "Major" }

ns.Classes.Register({
  token = "WARLOCK",
  color = { 0.53, 0.53, 0.93 },
  needs = {
    { key = "armor", name = "Demon Armor", short = "Armor", icon = "Spell_Shadow_RagingScream", kind = "buff", choices = {
      { key = "demon", name = "Demon Armor", spells = { 706, 1086, 11733, 11734, 11735 } },
      { key = "skin", name = "Demon Skin", spells = { 687, 696 } } } },
    -- A new demon would take away what Demonic Sacrifice gave, so that counts as one.
    { key = "pet", name = "Demon", short = "Demon", icon = "Spell_Shadow_SummonImp", kind = "pet",
      change = "call", inCombat = true, costs = SHARD, free = { [688] = true },
      auras = { 18789, 18790, 18791, 18792 }, choices = {
        { key = "imp", name = "Imp", spells = { 688 } },
        { key = "void", name = "Voidwalker", spells = { 697 } },
        { key = "succubus", name = "Succubus", spells = { 712 } },
        { key = "incubus", name = "Incubus", spells = { 713 } },
        { key = "hunter", name = "Felhunter", spells = { 691 } } } },
    { key = "link", name = "Soul Link", short = "Link", icon = "Spell_Shadow_GatherShadows", kind = "buff", withPet = true,
      spells = { 19028 }, auras = { 25228 } },
    { key = "health", name = "Healthstone", short = "Health", icon = "INV_Stone_04", kind = "set", label = "Healthstones",
      costs = SHARD, use = "use", make = "create", inCombat = true, names = RANKS, full = "%s Healthstone",
      spells = { 6201, 6202, 5699, 11729, 11730 }, items = { 5512, 5511, 5509, 5510, 9421 }, levels = { 1, 12, 24, 36, 48 },
      -- What the talent Improved Healthstone makes of them.
      same = { [5512] = { 19004, 19005 }, [5511] = { 19006, 19007 }, [5509] = { 19008, 19009 },
        [5510] = { 19010, 19011 }, [9421] = { 19012, 19013 } } },
    { key = "stone", name = "Weapon stone", short = "Weapon", icon = "INV_Misc_Gem_Sapphire_01", kind = "weapon", hand = 16,
      costs = SHARD, swap = "put on", choices = {
        { key = "spell", name = "Spellstone", spells = { 2362, 17727, 17728 }, items = { 5522, 13602, 13603 },
          applies = { 1237152, 1237156, 1237159 }, marks = { 8059, 8060, 8061 } },
        { key = "fire", name = "Firestone", spells = { 6366, 17951, 17952, 17953 }, items = { 1254, 13699, 13700, 13701 },
          applies = { 758, 17945, 17947, 17949 }, marks = { 1803, 1823, 1824, 1825 } } } },
    -- Most want it only in a group.
    { key = "soul", name = "Soulstone", short = "Soul", icon = "INV_Misc_Orb_04", kind = "set", label = "Soulstones",
      offAtFirst = true, costs = SHARD, use = "use", make = "create", onTarget = true,
      leaves = { auras = { 20707, 20762, 20763, 20764, 20765 }, seconds = 1800 }, inCombat = true, names = RANKS,
      full = "%s Soulstone",
      spells = { 693, 20752, 20755, 20756, 20757 }, items = { 5232, 16892, 16893, 16895, 16896 } },
    { key = "breath", name = "Unending Breath", short = "Breath", icon = "Spell_Shadow_DemonBreath", kind = "buff",
      offAtFirst = true, onOthers = true, spells = { 5697 } },
  },
  -- From the first Drain Soul.
  counter = { item = SHARD.item, name = "Soul Shards", icon = "INV_Misc_Gem_Amethyst_02", spells = { 1120 } },
  announce = { name = "Ritual of Summoning", spells = { 698 },
    text = "Summoning %s. Two more, please click the portal." },
  holds = {
    { key = "fear", name = "Fear", icon = "Spell_Shadow_Possession", spells = { 5782, 6213, 6215 } },
    { key = "banish", name = "Banish", icon = "Spell_Shadow_Cripple", spells = { 710, 18647 } },
  },
  dots = {
    { key = "immolate", name = "Immolate", icon = "Spell_Fire_Immolation",
      spells = { 348, 707, 1094, 2941, 11665, 11667, 11668, 25309 } },
    { key = "corruption", name = "Corruption", icon = "Spell_Shadow_AbominationExplosion",
      spells = { 172, 6222, 6223, 7648, 11671, 11672, 25311 } },
    { key = "siphon", name = "Siphon Life", icon = "Spell_Shadow_Requiem", spells = { 18265, 18879, 18880, 18881 } },
    -- An enemy can have one bane and one curse from each warlock: Agony, Doom or Havoc, and Weakness,
    -- Recklessness, Tongues, the Elements or Exhaustion.
    { key = "bane", name = "Bane", icon = "Spell_Shadow_CurseOfSargeras",
      spells = { 980, 1014, 6217, 11711, 11712, 11713, 603, 1225228 } },
    { key = "curse", name = "Curse", icon = "Spell_Shadow_CurseOfMannoroth",
      spells = { 702, 1108, 6205, 7646, 11707, 11708, 704, 7658, 7659, 11717, 1714, 11719,
        440892, 1311676, 1311677, 1311680, 18223 } },
  },
  reminders = {
    -- Sacrifice is a spell of the Voidwalker. Neither is wanted all the time.
    { key = "shield", name = "Sacrifice and Shadow Ward", icon = "Spell_Shadow_SacrificialShield", quiet = true,
      byPet = true, talent = { 697, 6229 },
      spells = { 7812, 19438, 19440, 19441, 19442, 19443, 6229, 11739, 11740, 28610 } },
  },
  warnings = {
    { key = "torment", name = "Torment", icon = "Spell_Shadow_GatherShadows", talent = { 697 },
      spells = { 3716, 7809, 7810, 7811, 11774, 11775 } },
  },
  procs = {
    { key = "nightfall", name = "Nightfall", icon = "Spell_Shadow_Twilight", auras = { 17941 }, talent = { 18094 },
      press = { 686, 695, 705, 1088, 1106, 7641, 11659, 11660, 11661, 25307 } },
    { key = "decimation", name = "Decimation", icon = "Spell_Fire_Fireball02", press = { 6353, 17924 }, auras = { 440873 },
      talent = { 440870 } },
    { key = "amplify", name = "Amplify Curse", icon = "Spell_Shadow_Contagion", auras = { 18288 }, talent = { 18288 } },
    { key = "domination", name = "Fel Domination", icon = "Spell_Nature_RemoveCurse", auras = { 18708 }, talent = { 18708 } },
  },
})

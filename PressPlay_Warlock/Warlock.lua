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
      costs = SHARD, use = "use", make = "create", inCombat = true, names = RANKS,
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
      offAtFirst = true, costs = SHARD, use = "use", make = "create", onTarget = true, inCombat = true, names = RANKS,
      spells = { 693, 20752, 20755, 20756, 20757 }, items = { 5232, 16892, 16893, 16895, 16896 } },
    { key = "breath", name = "Unending Breath", short = "Breath", icon = "Spell_Shadow_DemonBreath", kind = "buff",
      offAtFirst = true, onOthers = true, spells = { 5697 } },
  },
  holds = {
    { key = "fear", name = "Fear", icon = "Spell_Shadow_Possession", spells = { 5782, 6213, 6215 } },
    { key = "banish", name = "Banish", icon = "Spell_Shadow_Cripple", spells = { 710, 18647 } },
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

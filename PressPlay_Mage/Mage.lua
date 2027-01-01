local ns = PressPlay

-- Everything that is special for a mage.
ns.Classes.Register({
  token = "MAGE",
  color = { 0.247, 0.780, 0.922 },
  needs = {
    { key = "intellect", name = "Arcane Intellect", short = "Intellect", icon = "Spell_Holy_MagicalSentry", kind = "buff",
      -- More intellect also helps them to learn a weapon, so they get it too, but last.
      onOthers = true, last = { WARRIOR = true, ROGUE = true }, taught = { 1, 14, 28, 42, 56 },
      spells = { 1459, 1460, 1461, 10156, 10157 }, auras = { 23028 },
      together = { spells = { 23028 }, items = { 17020 }, word = "powder" } },
    -- Any armor counts. When it is missing, the first kind here that is learned is cast, or the one picked.
    { key = "armor", name = "Armor", short = "Armor", icon = "Spell_Frost_FrostArmor02", kind = "buff",
      choices = {
        { key = "mage", name = "Mage Armor", spells = { 6117, 22782, 22783 } },
        { key = "frost", name = "Frost Armor", spells = { 168, 7300, 7301 } },
        { key = "ice", name = "Ice Armor", spells = { 7302, 7320, 10219, 10220 } },
      } },
    { key = "water", name = "Water", short = "Water", icon = "INV_Drink_06", kind = "item", want = "amount",
      use = "drink", make = "conjure",
      spells = { 5504, 5505, 5506, 6127, 10138, 10139, 10140 },
      items = { 5350, 2288, 2136, 3772, 8077, 8078, 8079 }, levels = { 1, 5, 15, 25, 35, 45, 55 } },
    { key = "food", name = "Food", short = "Food", icon = "INV_Misc_Food_10", kind = "item", want = "amount",
      use = "eat", make = "conjure",
      spells = { 587, 597, 990, 6129, 10144, 10145, 28612 },
      items = { 5349, 1113, 1114, 1487, 8075, 8076, 22895 }, levels = { 1, 5, 15, 25, 35, 45, 55 } },
    { key = "gem", name = "Mana gem", short = "Gem", icon = "INV_Misc_Gem_Emerald_01",
      kind = "set", label = "Mana gems", use = "use", make = "conjure", inCombat = true,
      spells = { 759, 3552, 10053, 10054 }, items = { 5514, 5513, 8007, 8008 },
      names = { "Agate", "Jade", "Citrine", "Ruby" } },
  },
  -- The four ranks, and the turtle, the pig and the cow.
  holds = {
    { key = "polymorph", name = "Polymorph", icon = "Spell_Nature_Polymorph",
      spells = { 118, 12824, 12825, 12826, 28271, 28272, 28270 } },
  },
  travel = {
    runes = { me = 17031, group = 17032 },
    cities = {
      { name = "Stormwind", icon = "Spell_Arcane_TeleportStormWind", me = 3561, group = 10059 },
      { name = "Ironforge", icon = "Spell_Arcane_TeleportIronForge", me = 3562, group = 11416 },
      { name = "Darnassus", icon = "Spell_Arcane_TeleportDarnassus", me = 3565, group = 11419 },
      { name = "Orgrimmar", icon = "Spell_Arcane_TeleportOrgrimmar", me = 3567, group = 11417 },
      { name = "Undercity", icon = "Spell_Arcane_TeleportUnderCity", me = 3563, group = 11418 },
      { name = "Thunder Bluff", icon = "Spell_Arcane_TeleportThunderBluff", me = 3566, group = 11420 },
      { name = "Dalaran", icon = "Spell_Arcane_TeleportDalaran", me = 1297659 },
    },
  },
})

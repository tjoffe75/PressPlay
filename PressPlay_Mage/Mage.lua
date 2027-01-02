local ns = PressPlay

-- Everything that is special for a mage.
ns.Classes.Register({
  token = "MAGE",
  color = { 0.247, 0.780, 0.922 },
  small = "Food and gems",
  needs = {
    { key = "intellect", name = "Arcane Intellect", short = "Intellect", icon = "Spell_Holy_MagicalSentry", kind = "buff",
      -- More intellect also helps them to learn a weapon, so they get it too, but last.
      onOthers = true, last = { WARRIOR = true, ROGUE = true }, taught = { 1, 14, 28, 42, 56 },
      spells = { 1459, 1460, 1461, 10156, 10157 }, auras = { 23028 },
      together = { spells = { 23028 }, items = { 17020 }, word = "powder" } },
    -- The one picked, or else any of them. When it is missing, the first kind here that is learned is cast.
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
      names = { "Agate", "Jade", "Citrine", "Ruby" }, full = "Mana %s" },
  },
  combos = {
    { key = "meal", name = "Food and water", short = "Both", use = "eat and drink", make = "conjure what you have least of",
      of = { "water", "food" } },
  },
  -- The four ranks, and the turtle, the pig and the cow.
  holds = {
    { key = "polymorph", name = "Polymorph", icon = "Spell_Nature_Polymorph",
      spells = { 118, 12824, 12825, 12826, 28271, 28272, 28270 } },
  },
  reminders = {
    { key = "barrier", name = "Ice Barrier", icon = "Spell_Ice_Lament", spells = { 11426, 13031, 13032, 13033, 1213278 } },
  },
  -- What lights up in a fight, for all three trees of talents.
  procs = {
    { key = "clearcasting", name = "Clearcasting", icon = "Spell_Shadow_ManaBurn", auras = { 12536 },
      talent = { 11213, 12574, 12575, 12576, 12577 } },
    { key = "barrage", name = "Missile Barrage", icon = "Spell_Nature_StarFall", press = { 5143 },
      auras = { 400589, 1326083 }, talent = { 400588 } },
    { key = "blast", name = "Arcane Blast", icon = "Spell_Arcane_Blast", press = { 400574 }, longest = 20, stacks = true,
      talent = { 400574, 1239696, 1239697, 1239699, 1239700 },
      counts = { spells = { 400574, 1239696, 1239697, 1239699, 1239700 }, most = 4, within = 18 } },
    { key = "presence", name = "Presence of Mind", icon = "Spell_Nature_EnchantArmor", auras = { 12043 }, timeless = true,
      talent = { 12043 } },
    { key = "heating", name = "Heating Up", icon = "Spell_Fire_Fireball02", press = { 11366 }, auras = { 400625 }, stacks = true,
      talent = { 400624 }, counts = { most = 3, faster = 11366, beside = 133, part = 0.25 } },
    { key = "fingers", name = "Fingers of Frost", icon = "Spell_Frost_FrostBlast", press = { 400640 },
      auras = { 400670 }, stacks = true,
      talent = { 400647 } },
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

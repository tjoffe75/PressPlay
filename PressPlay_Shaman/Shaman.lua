local ns = PressPlay

-- Everything that is special for a shaman.
local lasting = ns.Classes.Lasting

ns.Classes.Register({
  token = "SHAMAN",
  color = { 0, 0.44, 0.87 },
  needs = {
    { key = "shield", name = "Shield", short = "Shield", icon = "Spell_Nature_LightningShield", kind = "buff",
      few = 1, -- of 3 charges
      choices = {
        { key = "lightning", name = "Lightning", spells = { 324, 325, 905, 945, 8134, 10431, 10432 } },
        { key = "water", name = "Water", spells = { 408510 } } } },
    -- The first one that is learned, until the player picks another.
    { key = "weapon", name = "Weapon", short = "Weapon", icon = "Spell_Nature_RockBiter", kind = "weapon", hand = 16,
      choices = {
        { key = "windfury", name = "Windfury", spells = { 8232, 8235, 10486, 16362 } },
        { key = "flame", name = "Flametongue", spells = { 8024, 8027, 8030, 16339, 16341, 16342 } },
        { key = "rock", name = "Rockbiter", spells = { 8017, 8018, 8019, 10399, 16314, 16315, 16316 } },
        { key = "frost", name = "Frostbrand", spells = { 8033, 8038, 10456, 16355, 16356 } } } },
  },
  totems = {
    { key = "earth", name = "Earth", slot = 2, choices = {
      { key = "strength", name = "Strength of Earth", spells = { 8075, 8160, 8161, 10442, 25361 } },
      { key = "stoneskin", name = "Stoneskin", spells = { 8071, 8154, 8155, 10406, 10407, 10408 } },
      { key = "tremor", name = "Tremor", spells = { 8143 } },
      { key = "earthbind", name = "Earthbind", spells = { 2484 } },
      { key = "stoneclaw", name = "Stoneclaw", spells = { 5730, 6390, 6391, 6392, 10427, 10428 } } } },
    { key = "fire", name = "Fire", slot = 1, choices = {
      { key = "searing", name = "Searing", spells = { 3599, 6363, 6364, 6365, 10437, 10438 } },
      { key = "magma", name = "Magma", spells = { 8190, 10585, 10586, 10587 } },
      { key = "flametongue", name = "Flametongue", spells = { 8227, 8249, 10526, 16387 } },
      { key = "frostresist", name = "Frost Resistance", spells = { 8181, 10478, 10479 } } } },
    { key = "water", name = "Water", slot = 3, choices = {
      { key = "manaspring", name = "Mana Spring", spells = { 5675, 10495, 10496, 10497 } },
      { key = "healing", name = "Healing Stream", spells = { 5394, 6375, 6377, 10462, 10463 } },
      { key = "manatide", name = "Mana Tide", spells = { 16190, 17354, 17359, 1325256 } },
      { key = "poison", name = "Poison Cleansing", spells = { 8166 } },
      { key = "disease", name = "Disease Cleansing", spells = { 8170 } },
      { key = "fireresist", name = "Fire Resistance", spells = { 8184, 10537, 10538 } } } },
    { key = "air", name = "Air", slot = 4, choices = {
      { key = "windfury", name = "Windfury", spells = { 8512, 10613, 10614 } },
      { key = "grace", name = "Grace of Air", spells = { 8835, 10627, 25359 } },
      { key = "grounding", name = "Grounding", spells = { 8177 } },
      { key = "natureresist", name = "Nature Resistance", spells = { 10595, 10600, 10601 } },
      { key = "windwall", name = "Windwall", spells = { 15107, 15111, 15112 } },
      { key = "sentry", name = "Sentry", spells = { 6495 } } } },
    call = { key = "call", name = "Call of the Elements", short = "Call", icon = "Spell_Shaman_DropAll_01",
      does = "put down the totems in the game's own totem bar", spells = { 66842 } },
  },
  procs = {
    { key = "maelstrom", name = "Maelstrom Weapon", icon = "Spell_Nature_Lightning", stacks = true,
      press = { 403, 529, 548, 915, 943, 6041, 10391, 10392, 15207, 15208 }, auras = { 408505 }, talent = { 408498 },
      counts = { most = 5, faster = 403, beside = 331, part = 0.2 } },
    { key = "clearcasting", name = "Clearcasting", icon = "Spell_Shadow_ManaBurn", auras = { 16246 }, talent = { 16164 } },
    { key = "swiftness", name = "Nature's Swiftness", icon = "Spell_Nature_RavenForm", auras = { 16188 }, timeless = true,
      talent = { 16188 } },
    lasting("mastery", "Lightning Mastery", "Spell_Nature_UnrelentingStorm", 16166),
    lasting("farseer", "Rage of the Farseer", "Spell_Nature_BloodLust", 425336),
  },
  dotsName = "Shield and target",
  dots = {
    { key = "shield", name = "Shield", icon = "Spell_Nature_LightningShield", onMe = true, stacks = true,
      spells = { 324, 325, 905, 945, 8134, 10431, 10432, 408510 } },
    { key = "flame", name = "Flame Shock", icon = "Spell_Fire_FlameShock",
      spells = { 8050, 8052, 8053, 10447, 10448, 29228 } },
    { key = "strike", name = "Stormstrike", icon = "Ability_Shaman_Stormstrike", spells = { 17364 } },
    { key = "riptide", name = "Riptide", icon = "Spell_Nature_Riptide", onFriend = true,
      spells = { 408521, 1239242, 1239243 } },
  },
})

local ns = PressPlay

-- Everything that is special for a hunter. What the pet eats is in Core/PetFood.lua.
local HAWK = { 13165, 14318, 14319, 14320, 14321, 14322, 25296 }
local MONKEY, BEAST, WILD = { 13163 }, { 13161, 1299445, 1299446, 1299447 }, { 20043, 20190 }
local CHEETAH, PACK = { 5118 }, { 13159 }
local LONE_WOLF = 415370 -- a talent: stronger without a pet

-- Only one aspect can be on at a time.
local ASPECTS = {}
for _, spells in ipairs({ HAWK, MONKEY, BEAST, WILD, CHEETAH, PACK }) do tAppendAll(ASPECTS, spells) end

ns.Classes.Register({
  token = "HUNTER",
  color = { 0.67, 0.83, 0.45 },
  needs = {
    -- Those for running count too: it is the player who knows when the run is over.
    { key = "aspect", name = "Aspect", short = "Aspect", icon = "Spell_Nature_RavenForm", kind = "buff",
      auras = { CHEETAH[1], PACK[1] }, choices = {
        { key = "hawk", name = "Hawk", spells = HAWK },
        { key = "monkey", name = "Monkey", spells = MONKEY },
        { key = "beast", name = "Beast", spells = BEAST },
        { key = "wild", name = "Wild", spells = WILD } } },
    { key = "trueshot", name = "Trueshot Aura", short = "Aura", icon = "Ability_TrueShot", kind = "buff",
      spells = { 1299346, 1299348, 19506, 20905, 20906 } },
    { key = "pet", name = "Pet", short = "Pet", icon = "Ability_Hunter_BeastCall", kind = "pet", inCombat = true,
      spells = { 883 }, revive = { 982 }, unless = { LONE_WOLF } },
  },
  small = "Pet and aspects",
  extras = {
    { key = "food", name = "Feed Pet", short = "Food", icon = "Ability_Hunter_BeastTraining", sort = "food",
      spells = { 6991 } },
    { key = "aspects", name = "Aspects", short = "Aspects", icon = "Spell_Nature_RavenForm", inCombat = true, choices = {
      { key = "hawk", name = "Hawk", spells = HAWK },
      { key = "cheetah", name = "Cheetah", spells = CHEETAH },
      { key = "monkey", name = "Monkey", spells = MONKEY },
      { key = "beast", name = "Beast", spells = BEAST },
      { key = "pack", name = "Pack", spells = PACK },
      { key = "wild", name = "Wild", spells = WILD } } },
  },
  -- Arrows or bullets: what the player has on. One stack is 200.
  counter = { slot = 0, low = 200, name = "Arrows or bullets", icon = "INV_Ammo_Arrow_02", spells = { 75 } },
  holds = {
    -- What the trap does to the enemy has other numbers. It can lie there for a minute before somebody steps in it.
    { key = "trap", name = "Freezing Trap", icon = "Spell_Frost_ChainsOfIce", longest = 80,
      spells = { 1499, 14310, 14311, 3355, 14308, 14309 } },
    { key = "scare", name = "Scare Beast", icon = "Ability_Druid_Cower", spells = { 1513, 14326, 14327 } },
    { key = "wyvern", name = "Wyvern Sting", icon = "INV_Spear_02", spells = { 24335 } },
  },
  dots = {
    { key = "mark", name = "Hunter's Mark", icon = "Ability_Hunter_SniperShot", spells = { 1130, 14323, 14324, 14325 } },
    -- An enemy can have one sting from each hunter: Serpent, Scorpid or Viper.
    { key = "sting", name = "Sting", icon = "Ability_Hunter_Quickshot",
      spells = { 1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295, 3043, 3034, 14279, 14280 } },
  },
  warnings = {
    { key = "growl", name = "Growl", icon = "Ability_Physical_Taunt", talent = { 883 },
      spells = { 2649, 14916, 14917, 14918, 14919, 14920, 14921 } },
    { key = "cheetah", name = "Cheetah", icon = "Ability_Mount_JungleTiger", worn = true, spells = CHEETAH, ends = ASPECTS },
    { key = "pack", name = "Pack", icon = "Ability_Mount_WhiteTiger", worn = true, spells = PACK, ends = ASPECTS },
  },
  openings = {
    { key = "mongoose", name = "Mongoose Bite", icon = "Ability_Hunter_SwiftStrike", press = { 1495, 14269, 14270, 14271 } },
    { key = "counter", name = "Counterattack", icon = "Ability_Warrior_Challange", press = { 19306, 1242634, 20909, 20910 } },
  },
  procs = {
    -- From the Hawk for what is shot, and from the Beast for blows.
    { key = "quick", name = "Quick Shots", icon = "Ability_Warrior_InnerRage", auras = { 6150, 1299448 }, talent = { 19552 } },
    { key = "killing", name = "Rapid Killing", icon = "Ability_Hunter_RapidKilling", auras = { 415407 }, talent = { 415405 } },
  },
})

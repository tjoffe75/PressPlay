local ns = PressPlay

-- Everything that is special for a warrior.
local SHOUT = { 6673, 5242, 6192, 11549, 11550, 11551, 25289 }

-- What a spell with a long cooldown does for the player, while it does it. Its buff can have another number.
local function power(key, name, icon, spell, buff)
  return { key = key, name = name, icon = icon, group = 3, talent = { spell }, press = { spell }, auras = { buff or spell } }
end

ns.Classes.Register({
  token = "WARRIOR",
  color = { 0.78, 0.61, 0.43 },
  needs = {
    { key = "shout", name = "Battle Shout", short = "Shout", icon = "Ability_Warrior_BattleShout", kind = "buff",
      inCombat = true, power = "rage", lasts = 180, spells = SHOUT },
  },
  small = "Stances",
  extras = {
    { key = "battle", name = "Battle Stance", short = "Battle", icon = "Ability_Warrior_OffensiveStance", inCombat = true,
      form = true, spells = { 2457 } },
    { key = "defensive", name = "Defensive Stance", short = "Defend", icon = "Ability_Warrior_DefensiveStance",
      inCombat = true, form = true, spells = { 71 } },
    { key = "berserker", name = "Berserker Stance", short = "Berserk", icon = "Ability_Racial_Avatar", inCombat = true,
      form = true, spells = { 2458 } },
  },
  -- The game says yes to each of these only in the stance it needs.
  openings = {
    { key = "overpower", name = "Overpower", icon = "Ability_MeleeDamage", press = { 7384, 7887, 11584, 11585 } },
    { key = "revenge", name = "Revenge", icon = "Ability_Warrior_Revenge", press = { 6572, 6574, 7379, 11600, 11601, 25288 } },
    { key = "execute", name = "Execute", icon = "INV_Sword_48", press = { 5308, 20658, 20660, 20661, 20662 } },
    { key = "victory", name = "Victory Rush", icon = "Ability_Warrior_Devastate", press = { 402927 } },
  },
  procs = {
    power("block", "Shield Block", "Ability_Defend", 2565),
    power("wall", "Shield Wall", "Ability_Warrior_ShieldWall", 871),
    power("stand", "Last Stand", "Spell_Holy_AshesToAshes", 12975, 12976),
    power("retaliation", "Retaliation", "Ability_Warrior_Challange", 20230),
    power("recklessness", "Recklessness", "Ability_CriticalStrike", 1719),
    power("wish", "Death Wish", "Spell_Shadow_DeathPact", 12328),
    power("sweeping", "Sweeping Strikes", "Ability_Rogue_SliceDice", 12292),
    power("swings", "Reckless Swings", "Ability_Warrior_BloodFrenzy", 1329555),
  },
  holds = {
    -- The one it is aimed at has another number than the others who flee.
    { key = "intimidating", name = "Intimidating Shout", icon = "Ability_GolemThunderClap", spells = { 5246, 20511 } },
    { key = "concussion", name = "Concussion Blow", icon = "Ability_ThunderBolt", spells = { 12809 } },
    { key = "disarm", name = "Disarm", icon = "Ability_Warrior_Disarm", spells = { 676 } },
  },
  dotsName = "Shout and target",
  dots = {
    { key = "shout", name = "Battle Shout", icon = "Ability_Warrior_BattleShout", onMe = true, anyones = true, spells = SHOUT },
    { key = "rend", name = "Rend", icon = "Ability_Gouge", spells = { 772, 6546, 6547, 6548, 11572, 11573, 11574 } },
    -- An enemy has these only once, whoever did it.
    { key = "sunder", name = "Sunder Armor", icon = "Ability_Warrior_Sunder", anyones = true, stacks = true,
      spells = { 7386, 7405, 8380, 11596, 11597 } },
    { key = "demoralizing", name = "Demoralizing Shout", icon = "Ability_Warrior_WarCry", anyones = true,
      spells = { 1160, 6190, 11554, 11555, 11556 } },
    { key = "clap", name = "Thunder Clap", icon = "Spell_Nature_ThunderClap", anyones = true,
      spells = { 6343, 8198, 8204, 8205, 11580, 11581 } },
  },
})

local ns = PressPlay

-- What a paladin keeps ready, casts and watches. Who in a group gives which blessing is in Core/Blessings.lua.
local SYMBOL = 21177 -- Symbol of Kings
local FIGHTER, CASTER, BOTH = { "might", "kings" }, { "wisdom", "kings" }, { "might", "kings", "wisdom" }
local CRUSADER = { 21082, 20162, 20305, 20306, 20307, 20308 }
local JUSTICE, LIGHT, WISDOM = { 20164 }, { 20165, 20347, 20348, 20349 }, { 20166, 20356, 20357 }
local SEALS = {
  { key = "righteousness", name = "Righteousness", spells = { 21084, 20287, 20288, 20289, 20290, 20291, 20292, 20293 } },
  { key = "crusader", name = "The Crusader", spells = CRUSADER },
  { key = "fury", name = "Fury", spells = { 1311649, 1311656, 20163, 20419, 20421, 20422, 20423 } },
  { key = "command", name = "Command", spells = { 20375, 20915, 20918, 20919, 20920 } },
  { key = "justice", name = "Justice", spells = JUSTICE },
  { key = "light", name = "Light", spells = LIGHT },
  { key = "wisdom", name = "Wisdom", spells = WISDOM },
}

local function all(lists)
  local ids = {}
  for _, list in ipairs(lists) do tAppendAll(ids, list) end
  return ids
end

local sealIds = { 20154 } -- the game has two numbers for the first rank of Righteousness
for _, seal in ipairs(SEALS) do tAppendAll(sealIds, seal.spells) end

ns.Classes.Register({
  token = "PALADIN",
  color = { 0.96, 0.55, 0.73 },
  needs = {
    { key = "aura", name = "Aura", short = "Aura", icon = "Spell_Holy_DevotionAura", kind = "buff", own = true, choices = {
      { key = "devotion", name = "Devotion", spells = { 465, 10290, 643, 10291, 1032, 10292, 10293 } },
      { key = "retribution", name = "Retribution", spells = { 7294, 10298, 10299, 10300, 10301 } },
      { key = "concentration", name = "Concentration", spells = { 19746 } },
      { key = "sanctity", name = "Sanctity", spells = { 20218 } },
      { key = "shadow", name = "Shadow", spells = { 19876, 19895, 19896 } },
      { key = "frost", name = "Frost", spells = { 19888, 19897, 19898 } },
      { key = "fire", name = "Fire", spells = { 19891, 19899, 19900 } } } },
    { key = "blessing", name = "Blessing", short = "Blessing", icon = "Spell_Holy_FistOfJustice", kind = "buff", own = true,
      onOthers = true, assigned = function(unit, class) return ns.Blessings.Agreed(unit, class) end, choices = {
        { key = "might", name = "Might", spells = { 19740, 19834, 19835, 19836, 19837, 19838, 25291 },
          taught = { 4, 12, 22, 32, 42, 52, 60 },
          many = { spells = { 25782, 25916 }, items = { SYMBOL, SYMBOL } } },
        { key = "wisdom", name = "Wisdom", spells = { 19742, 19850, 19852, 19853, 19854, 25290 },
          taught = { 14, 24, 34, 44, 54, 60 }, many = { spells = { 25894, 25918 }, items = { SYMBOL, SYMBOL } } },
        { key = "kings", name = "Kings", spells = { 20217 }, taught = { 20 },
          many = { spells = { 25898 }, items = { SYMBOL } } } },
      suits = { WARRIOR = FIGHTER, ROGUE = FIGHTER, PRIEST = CASTER, MAGE = CASTER, WARLOCK = CASTER,
        HUNTER = BOTH, PALADIN = BOTH, DRUID = { "kings", "wisdom", "might" }, SHAMAN = { "kings", "wisdom", "might" } } },
    -- Only the one the enemies are to hit wants it.
    { key = "fury", name = "Righteous Fury", short = "Fury", icon = "Spell_Holy_SealOfFury", kind = "buff",
      offAtFirst = true, spells = { 25780 } },
  },
  extras = {
    { key = "seal", name = "Seal", short = "Seal", icon = "Ability_ThunderBolt", inCombat = true, choices = SEALS },
    -- Divine Protection until Divine Shield is learned.
    { key = "shield", name = "Divine Shield", short = "Shield", icon = "Spell_Holy_DivineIntervention", inCombat = true,
      mixed = true, spells = { 498, 5573, 642, 1020 } },
    { key = "hands", name = "Lay on Hands", short = "Hands", icon = "Spell_Holy_LayOnHands", inCombat = true,
      spells = { 633, 2800, 10310 } },
  },
  holds = {
    { key = "repentance", name = "Repentance", icon = "Spell_Holy_PrayerOfHealing", spells = { 20066 } },
    { key = "turn", name = "Turn Undead", icon = "Spell_Holy_TurnUndead", spells = { 2878, 5627, 10326 } },
  },
  dotsName = "Seal and Judgement",
  dots = {
    { key = "seal", name = "Seal", icon = "Ability_ThunderBolt", onMe = true, spells = sealIds },
    -- Those of the other seals only do their damage and leave nothing.
    { key = "judgement", name = "Judgement", icon = "Spell_Holy_RighteousFury",
      talent = all({ CRUSADER, JUSTICE, LIGHT, WISDOM }),
      spells = { 21183, 20188, 20300, 20301, 20302, 20303, 20184, 20185, 20344, 20345, 20346, 20186, 20354, 20355 } },
  },
  procs = {
    -- Unsealed Wrath: the last hits are stored, with a buff of its own for each seal. A hit with another seal lets them go.
    { key = "wrath", name = "Change Seal", icon = "Spell_Holy_BlessedResillience", stacks = true, talent = { 1310735 },
      auras = { 1311701, 1311703, 1311704, 1311705, 1328198, 1328206 } },
    { key = "infusion", name = "Infusion of Light", icon = "Spell_Holy_HolyBolt", auras = { 437063, 53672 }, talent = { 426065 },
      press = { 635, 639, 647, 1026, 1042, 3472, 10328, 10329, 25292 } },
    { key = "favor", name = "Divine Favor", icon = "Spell_Holy_Heal", auras = { 20216 }, timeless = true, talent = { 20216 } },
  },
})

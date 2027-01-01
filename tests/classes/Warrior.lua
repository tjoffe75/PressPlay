-- Only for the tests: a first draft, to try the shared code with a real class. It is not part of the addon.
local ns = PressPlay
ns.Classes.Register({
  token = "WARRIOR",
  color = { 0.78, 0.61, 0.43 },
  needs = {
    { key = "shout", name = "Battle Shout", short = "Shout", icon = "Ability_Warrior_BattleShout", kind = "buff",
      spells = { 6673, 5242, 6192, 11549, 11550, 11551, 25289 } },
  },
})

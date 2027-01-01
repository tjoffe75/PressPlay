-- With the game's own gauge: to the left no shield, so the icon is there. Look at the picture.
known[11426], known[400647] = true, true auras[1459] = true ns.DB.ui.y = -180 ns.Button.Dress() ns.Button.EnterCombat()
check("the game tells how long the spell waits", ns.Needs.api.Cooling(11426), nil)
local get = C_Spell.GetSpellCooldown
C_Spell.GetSpellCooldown = function() return { isActive = true, startTime = GetTime() - 10, duration = 30 } end check("ten seconds later", math.floor(ns.Needs.api.Cooling(11426) + 0.5), 20)
C_Spell.GetSpellCooldown = function() return { isActive = true } end check("hidden: the time it always has", ns.Needs.api.Cooling(11426), 30)
C_Spell.GetSpellCooldown = function() return { isActive = true, isOnGCD = true } end check("the short wait after any spell does not count", ns.Needs.api.Cooling(11426), nil)
C_Spell.GetSpellCooldown = get ns.Reminders.Update()
check("it is there", ns.Reminders.Look(ns.Class.reminders[1], 2):IsVisible(), true) report()

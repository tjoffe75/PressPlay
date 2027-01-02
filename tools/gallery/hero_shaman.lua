-- class: SHAMAN
-- The same picture as hero.lua, for a shaman.
for _, need in ipairs(ns.Class.needs) do for _, c in ipairs(need.choices) do known[c.spells[1]] = true end end
for _, x in ipairs(ns.Class.procs) do known[x.talent[1]] = true end
for _, e in ipairs(ns.Class.totems) do known[e.choices[1].spells[1]] = true end known[66842] = true
standing = { [1] = { C_Spell.GetSpellTexture(3599), 42 }, [2] = { C_Spell.GetSpellTexture(8075), 255 } }
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview()
local maelstrom = ns.Alerts.Spot(ns.Class.procs[1], 1).Example
PressPlaySettings:Hide()
world("shaman")
caption("Less to remember, more time to play", "PressPlay for shamans, in WoW: Forever.")
ns.TotemRow.row:SetParent(stage)
place(maelstrom, -590, -60, 1.9)
place(ns.TotemRow.row, 0, -215, 1.7)
place(ns.BigButton.holder, 590, -75, 1.7)
local function point(x, title, line) text(38, x, -345, title, BLUE) text(27, x, -393, line, SOFT) end
point(-590, "See when to strike", "Maelstrom Weapon and Clearcasting")
point(0, "See your totems", "Which ones stand, and for how long")
point(590, "Stay prepared", "Your shield and your weapon")

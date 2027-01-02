-- class: DRUID
-- The same picture as buttons.lua, for a druid.
for _, list in ipairs({ ns.Class.needs, ns.Class.extras }) do for _, x in ipairs(list) do known[x.spells[1]] = true end end
look("circle")
world("druid", 0.1, 0.7)
caption("Mark of the Wild, Thorns, and your group", "The big button knows what comes next. The small ones are your forms.")
place(ns.BigButton.holder, -370, -110, 3)
local function of(key) for _, b in ipairs(ns.SmallButtons.column) do if b.need.key == key then return b end end end
mark(of("bear"), "Bear Form", "Or Dire Bear", true)
local cat = text(32, 0, 0, "Cat Form") cat:ClearAllPoints() cat:SetPoint("BOTTOM", of("cat"), "TOP", 0, 14)
mark(of("travel"), "Travel Form", "One click away")
mark(of("aquatic"), "Aquatic Form", "Also in a fight")
mark(of("moonkin"), "Moonkin Form", "There when you have learned it")
colors(-370)

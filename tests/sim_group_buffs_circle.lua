-- How the ring shows the group.
for _, need in ipairs(ns.Class.needs) do for _, item in ipairs(need.items or {}) do bags[item] = 1 end end
auras[1459], auras[168] = true, true
for i, m in ipairs({ { "Anna", "PRIEST" }, { "Bo", "DRUID" }, { "Gorm", "WARRIOR" } }) do group[i] = { unit = "party" .. i, name = m[1], class = m[2], level = 60, has = {} } end
ns.DB.ui.look, ns.DB.ui.y = "circle", 0 ns.BigButton.Dress()
check("the group is next", ns.BigButton.action:GetAttribute("unit1"), "party1")
check("the game tells when the group changes", type(ns.GroupBuffs.changed), "function")
report()

-- class: WARLOCK
-- What helps in a group: the alert for Torment, and the words for Ritual of Summoning.
for _, id in ipairs({ 697, 698 }) do known[id] = true end
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview()
local torment = ns.Alerts.Spot(ns.Class.warnings[1], 2).Example
PressPlaySettings:Hide()
world("warlock", 0.22)
caption("With a group", "An alert for your demon, and help with the portal.")
card(nil, -620, 280, true, "Torment", GOLD, { { "Your demon pulls", "the enemies to it" }, last = "Only in a group" })
place(torment, -620, 97, 1.6)
card(nil, -20, 280, false, "Ritual of Summoning", BLUE, { { "Your group reads", "Summoning Anna. Two more," }, last = "You can turn it off" })
text(27, -20, -130, "please click the portal.", SOFT)
local portal = CreateFrame("Frame", nil, stage)
portal:SetSize(38, 38)
local icon = Style.Icon(portal, 32)
icon:SetPoint("CENTER") icon:Set(nil, 698)
place(portal, -20, 85, 3.6)

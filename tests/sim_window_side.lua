-- The window of the class opens on the side where its button is, in every look, unless there is no room.
local B, DB, T = ns.BigButton, ns.DB, ns.Travel
for _, id in ipairs({ 3565, 10059 }) do known[id] = true end
local function opens() if T.frame and T.frame:IsShown() then T.Toggle() end T.Toggle() return T.frame:GetCenter() < B.holder:GetCenter() and "left" or "right" end
local wide = UIParent:GetWidth() / 2
for _, look in ipairs({ "circle", "bar" }) do for _, swap in ipairs({ false, true }) do for _, x in ipairs({ -120, 0, 120 }) do
  DB.ui.look, DB.ui.swap, DB.ui.x = look, swap, x B.Dress() refresh()
  local side = B.side:GetCenter() < B.action:GetCenter() and "left" or "right" local name = look .. (swap and " swapped " or " ") .. x
  check(name, opens(), side) local f, h = T.frame, B.holder check(name .. ": not over the buttons", f:GetRight() <= h:GetLeft() or f:GetLeft() >= h:GetRight(), true)
end end end
DB.ui.look, DB.ui.swap, DB.ui.x = "circle", false, 60 - wide B.Dress() refresh() check("no room to the left: to the right", opens(), "right")
DB.ui.swap, DB.ui.x = true, wide - 60 B.Dress() refresh() check("no room to the right: to the left", opens(), "left")
DB.ui.look, DB.ui.swap, DB.ui.x = "free", false, 0 DB.ui.sideX, DB.ui.sideY = 90, 60 B.Dress() refresh() check("Free, moved to the right: to the right", opens(), "right")
DB.ui.sideX, DB.ui.sideY = -90, 60 B.Dress() refresh() check("moved to the left: to the left", opens(), "left")
DB.ui.look, DB.ui.hide.travel, DB.ui.sideX, DB.ui.sideY = "circle", true, nil, nil DB.ui.x = -200 B.Dress() refresh() check("no button: where there is more room", opens(), "right")
DB.ui.hide.travel, DB.ui.x = nil, -120 B.Dress() refresh() opens() report()

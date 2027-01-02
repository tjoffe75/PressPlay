-- The timers of Polymorph and the like are a part of their own in the look "free", and only there.
local B, H, M, DB = ns.BigButton, ns.Holds, ns.Move, ns.DB
known[118] = true DB.ui.look, DB.ui.x, DB.ui.y = "free", 0, 0 B.Dress() refresh()
local function where(frame) local x, y = frame:GetCenter() local px, py = UIParent:GetCenter() local s = DB.ui.scale return math.floor(x * s - px + 0.5) .. " " .. math.floor(y * s - py + 0.5) end
local function cover(frame) for _, c in ipairs({ frame:GetChildren() }) do if c:GetScript("OnDragStart") then return c end end end
local function drag(frame, x, y)
  local c = cover(frame) c:GetScript("OnDragStart")(c)
  if M.dragging then frame:ClearAllPoints() frame:SetPoint("CENTER", UIParent, "CENTER", x / DB.ui.scale, y / DB.ui.scale) end
  c:GetScript("OnDragStop")(c)
end
local function above() return H.place:GetBottom() >= B.holder:GetTop() end
check("from the start: above the button", above(), true)
check("nothing in the way while playing", cover(H.place):IsVisible(), false)
ns.Settings.Toggle() check("it can be dragged", cover(H.place):IsVisible(), true)
drag(H.place, -250, 130) check("moved", where(H.place), "-250 130") check("the picture of it too", H.looks[1]:GetLeft() >= H.place:GetLeft() - 1, true)
drag(B.holder, 80, -40) check("it stays when the button is moved", where(H.place), "-250 130")
DB.ui.scale = 1.5 B.Dress() check("the same place in another size", where(H.place), "-250 130") DB.ui.scale = 1 B.Dress()
M.SetLocked(true) check("the lock stops it", cover(H.place):IsVisible(), false) drag(H.place, 0, 0) check("locked: not moved", where(H.place), "-250 130") M.SetLocked(false)
DB.ui.hide.hold = true B.Dress() M.Refresh() check("turned off: nothing to drag", cover(H.place):IsVisible(), false) DB.ui.hide.hold = nil B.Dress() M.Refresh()
for _, look in ipairs({ "circle", "bar" }) do
  DB.ui.look = look B.Dress() M.Refresh()
  check(look .. ": at the button", above(), true) check(look .. ": it is not a part of its own", cover(H.place):IsVisible(), false)
  local x, y = DB.ui.holdX, DB.ui.holdY drag(B.holder, 20, -60) check(look .. ": it follows the button", above(), true) check(look .. ": its place in Free is kept", DB.ui.holdX == x and DB.ui.holdY == y, true)
end
DB.ui.look = "free" B.Dress() check("back in Free: where it was", where(H.place), "-250 130")
local s = DB.Clean({ holdX = "x", holdY = 12 }) check("odd saved data is mended", tostring(s.holdX) .. s.holdY, "nil12")
DB.Reset() DB.ui.look = "free" B.Dress() check("Reset all: above the button again", above(), true)
drag(B.holder, 0, -150) drag(H.place, 250, -30) M.Refresh()
report()

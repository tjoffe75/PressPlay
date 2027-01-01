for _, id in ipairs({ 11416, 11419 }) do known[id] = true end
bags[17031], bags[17032] = 12, 8
look("ring") ns.Travel.Toggle()
caption("Every city, one click away", "All the teleports and portals you have learned, in one small row.")
place(PressPlayTravel, 0, 90, 5)
local n = 0
for _, b in ipairs(PressPlayTravel.Tiles) do
  if b:IsShown() then n = n + 1 text(28, (n - 2) * 200, -115, b.city.name) end
end
text(36, -220, -220, "Left-click") text(26, -220, -270, "Teleport", SOFT)
text(26, 0, -370, "The numbers are your runes. They are gone when you do not need any.", SOFT)
text(36, 220, -220, "Right-click") text(26, 220, -270, "Portal for the group", SOFT)

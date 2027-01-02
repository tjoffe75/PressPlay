-- The mage in the picture is undead, so these are the cities of the Horde.
for _, id in ipairs({ 3561, 3562, 3565, 10059 }) do known[id] = nil end
for _, id in ipairs({ 3567, 3563, 3566, 11417, 11418, 11420 }) do known[id] = true end
bags[17031], bags[17032] = 12, 8
look("circle") ns.Travel.Toggle()
world("mage_right")
caption("Every city, one click away", "All the teleports and portals you have learned, in one small row.")
place(PressPlayTravel, -380, 130, 4)
local n = 0
for _, b in ipairs(PressPlayTravel.Tiles) do
  if b:IsShown() then n = n + 1 text(22, -380 + (n - 2) * 160, -35, b.tile.name) end
end
text(36, -540, -150, "Left-click") text(26, -540, -200, "Teleport", SOFT)
text(26, -380, -300, "The numbers are your runes.", SOFT)
text(26, -380, -340, "They are gone when you do not need any.", SOFT)
text(36, -220, -150, "Right-click") text(26, -220, -200, "Portal for the group", SOFT)

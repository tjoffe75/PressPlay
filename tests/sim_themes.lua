-- Every theme: the words can be read, and everything is painted again.
auras[1459], auras[168] = true, true bags[2288] = 8 bags[17031], bags[17032] = 8, 3
local function light(c)
  local function f(v) return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4 end
  return 0.2126 * f(c[1]) + 0.7152 * f(c[2]) + 0.0722 * f(c[3])
end
local function contrast(a, b)
  a, b = light(a), light(b)
  if a < b then a, b = b, a end
  return (a + 0.05) / (b + 0.05)
end
local own = ns.Classes.color
for _, class in ipairs({ own, { 1, 1, 1 }, { 1, 0.49, 0.04 }, { 0.53, 0.53, 0.93 }, { 0.77, 0.12, 0.23 }, { 0, 0.44, 0.87 } }) do
  ns.Classes.color = class
  for _, name in ipairs(ns.Themes.order) do
    local c = ns.Themes.Colors(name)
    for _, pair in ipairs({ { "text", "panel" }, { "text", "tile" }, { "text", "chosen" }, { "muted", "panel" }, { "muted", "tile" },
      { "muted", "well" }, { "ink", "accent" } }) do
      local r = contrast(c[pair[1]], c[pair[2]])
      check(name .. " " .. pair[1] .. " on " .. pair[2] .. (" %.1f"):format(r), r >= 4.5, true)
    end
    check(name .. " accent on panel", contrast(c.accent, c.panel) >= 3, true)
  end
end
ns.Classes.color = own
ns.Settings.Toggle()
for _, name in ipairs(ns.Themes.order) do
  ns.DB.ui.theme = name ns.BigButton.Dress()
  local r = ns.Settings.frame.Title:GetTextColor()
  check(name .. " paints the title", math.abs(r - ns.Themes.list[name].text[1]) < 0.01, true)
end
check("an unknown theme becomes the first", ns.DB.Clean({ theme = "pink" }).theme, "midnight")
ns.Settings.Hide()
ns.DB.ui.theme = "light" ns.DB.ui.look = "bar" ns.BigButton.Dress() ns.Travel.Toggle()
report()

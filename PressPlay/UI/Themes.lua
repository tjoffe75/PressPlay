local _, ns = ...

-- The themes a player can choose. A theme is only colours, given by what they are for:
--
--   panel   a window              tile    something to press       chosen  the chosen part of a switch
--   well    sunken, behind tiles  text    words                    muted   quieter words
--   empty   not done yet          next    what comes next
--   accent  optional. Without it the theme uses the class colour, made lighter or darker to fit
--   light   true when the panel is light
--
-- The first one is what a new player gets. A new theme: one more Add below. Nothing else has to change.
local Themes = { order = {}, list = {} }
ns.Themes = Themes

local function add(name, label, colors)
  colors.label = label
  Themes.order[#Themes.order + 1] = name
  Themes.list[name] = colors
end

add("midnight", "Midnight", {
  panel = { 0.039, 0.043, 0.055 }, well = { 0.086, 0.094, 0.114 }, tile = { 0.118, 0.129, 0.157 },
  chosen = { 0.216, 0.235, 0.278 }, text = { 0.929, 0.937, 0.953 }, muted = { 0.655, 0.682, 0.729 },
  empty = { 0.255, 0.278, 0.325 }, next = { 1, 0.82, 0.25 },
})
add("slate", "Slate", {
  panel = { 0.133, 0.149, 0.176 }, well = { 0.082, 0.094, 0.110 }, tile = { 0.212, 0.235, 0.275 },
  chosen = { 0.290, 0.322, 0.369 }, text = { 0.949, 0.957, 0.965 }, muted = { 0.765, 0.792, 0.824 },
  empty = { 0.353, 0.384, 0.427 }, next = { 1, 0.82, 0.25 },
})
add("light", "Light", {
  panel = { 0.918, 0.929, 0.941 }, well = { 0.824, 0.843, 0.863 }, tile = { 1, 1, 1 },
  chosen = { 1, 1, 1 }, text = { 0.094, 0.114, 0.141 }, muted = { 0.302, 0.341, 0.388 },
  empty = { 0.635, 0.667, 0.702 }, next = { 0.851, 0.467, 0 }, light = true,
})
add("bronze", "Bronze", {
  panel = { 0.122, 0.094, 0.071 }, well = { 0.071, 0.055, 0.043 }, tile = { 0.212, 0.165, 0.122 },
  chosen = { 0.322, 0.251, 0.180 }, text = { 0.965, 0.918, 0.843 }, muted = { 0.796, 0.725, 0.620 },
  empty = { 0.384, 0.314, 0.243 }, next = { 1, 1, 1 }, accent = { 0.886, 0.675, 0.337 },
})

local function brightness(c) return 0.2126 * c[1] + 0.7152 * c[2] + 0.0722 * c[3] end

-- White for a priest cannot be read on a light panel, and dark colours cannot on a dark one.
local function fit(c, light)
  local b = brightness(c)
  if light and b > 0.38 then
    local k = 0.38 / b
    return { c[1] * k, c[2] * k, c[3] * k }
  elseif not light and b < 0.35 then
    local k = (0.35 - b) / (1 - b)
    return { c[1] + (1 - c[1]) * k, c[2] + (1 - c[2]) * k, c[3] + (1 - c[3]) * k }
  end
  return c
end

-- The finished colours of a theme: accent, and ink for words on the accent, are worked out here.
function Themes.Colors(name)
  local t = Themes.list[name]
  local colors = setmetatable({}, { __index = t })
  colors.accent = t.accent or fit(ns.Classes.color, t.light)
  colors.ink = brightness(colors.accent) > 0.4 and { 0.035, 0.078, 0.102 } or { 1, 1, 1 }
  return colors
end

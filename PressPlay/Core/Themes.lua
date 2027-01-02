local _, ns = ...

-- The themes a player can choose. A theme is only colours, given by what they are for:
--
--   panel   a window              tile    something to press       chosen  the chosen part of a switch
--   well    sunken, behind tiles  text    words                    muted   quieter words
--   empty   not done yet          next    what comes next
--   accent  optional. Without it the theme uses the class colour, made lighter to fit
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
add("arcane", "Arcane", {
  panel = { 0.090, 0.071, 0.165 }, well = { 0.055, 0.039, 0.110 }, tile = { 0.153, 0.125, 0.255 },
  chosen = { 0.231, 0.192, 0.376 }, text = { 0.945, 0.933, 0.984 }, muted = { 0.725, 0.690, 0.839 },
  empty = { 0.294, 0.255, 0.439 }, next = { 1, 0.82, 0.25 }, accent = { 0.718, 0.612, 1 },
})
add("bronze", "Bronze", {
  panel = { 0.122, 0.094, 0.071 }, well = { 0.071, 0.055, 0.043 }, tile = { 0.212, 0.165, 0.122 },
  chosen = { 0.322, 0.251, 0.180 }, text = { 0.965, 0.918, 0.843 }, muted = { 0.796, 0.725, 0.620 },
  empty = { 0.384, 0.314, 0.243 }, next = { 1, 1, 1 }, accent = { 0.886, 0.675, 0.337 },
})

-- How light it is to the eye, from 0 to 1.
local function light(c) return 0.2126 * c[1] ^ 2.2 + 0.7152 * c[2] ^ 2.2 + 0.0722 * c[3] ^ 2.2 end

-- On the way from this color to black (0) or white (1).
local function toward(c, to, part)
  return { c[1] + (to - c[1]) * part, c[2] + (to - c[2]) * part, c[3] + (to - c[3]) * part }
end

-- The dark words on the accent color. Every accent is light enough for them, and is seen on every panel.
local INK, LIGHT = { 0.035, 0.078, 0.102 }, 0.22

local function fit(c)
  local fitted, part = c, 0
  while light(fitted) < LIGHT do
    part = part + 0.05
    fitted = toward(c, 1, part)
  end
  return fitted
end

-- The player's own themes are two colors, panel and accent, and the rest is worked out from them so that the words can always
-- be read. A panel that is too bright for that, or beside the game, is made darker.
local DARK, STRONG = 0.16, 0.3 -- the most of all its colors together, and of one of them
local GOLD = { 1, 0.82, 0.25 }

local function mix(panel, accent)
  local most = math.max(panel[1], panel[2], panel[3], 0.001)
  local all = math.max(0.2126 * panel[1] + 0.7152 * panel[2] + 0.0722 * panel[3], 0.001)
  panel = toward(panel, 0, 1 - math.min(1, STRONG / most, DARK / all))
  local apart = math.abs(accent[1] - GOLD[1]) + math.abs(accent[2] - GOLD[2]) + math.abs(accent[3] - GOLD[3])
  return { panel = panel, accent = accent, well = toward(panel, 0, 0.4), tile = toward(panel, 1, 0.08),
    chosen = toward(panel, 1, 0.17), empty = toward(panel, 1, 0.25), muted = toward(panel, 1, 0.68),
    text = toward(panel, 1, 0.94), next = apart < 0.6 and { 1, 1, 1 } or GOLD }
end

local function isColor(c)
  if type(c) ~= "table" then return false end
  for i = 1, 3 do
    if type(c[i]) ~= "number" or not (c[i] >= 0 and c[i] <= 1) then return false end
  end
  return true
end

Themes.own = ns.NamedList("themes", "lastTheme", 10, function()
  local ready = {}
  for i, name in ipairs(Themes.order) do ready[i] = { Themes.list[name].label, name } end
  return ready
end, function(theme) return isColor(theme.panel) and isColor(theme.accent) and theme or nil end)

-- id: the name of a ready-made theme, or the number of one of the player's own.
function Themes.Has(id, account) return Themes.list[id] ~= nil or Themes.own.Find(id, account) ~= nil end

-- The one in use. Who had one that is deleted gets the first.
function Themes.Id() return Themes.Has(ns.DB.ui.theme) and ns.DB.ui.theme or Themes.order[1] end

-- The finished colors of a theme, or of { panel, accent } while the player tries them.
function Themes.Colors(theme)
  local own = type(theme) == "table" and theme or Themes.own.Find(theme)
  local t = own and mix(own.panel, own.accent) or Themes.list[theme] or Themes.list[Themes.order[1]]
  return setmetatable({ accent = fit(t.accent or ns.Classes.color), ink = INK }, { __index = t })
end

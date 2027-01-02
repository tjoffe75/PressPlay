local ADDON, ns = ...

-- The small parts everything is made of: words, rounded boxes, pictures and round icons.
-- Nothing here or above holds a colour of its own. It asks for one by name ("tile", "accent"),
-- and a change of theme paints everything again.
local Style = {}
ns.Style = Style

local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

function Style.Media(file) return MEDIA .. file end

-- The bundled font has Latin letters only.
local OTHER_LETTERS = { koKR = true, zhCN = true, zhTW = true, ruRU = true }
local FONT = OTHER_LETTERS[GetLocale()] and (GameFontNormal:GetFont()) or MEDIA .. "Fonts\\Inter-Regular.ttf"

-- Colours ----------------------------------------------------------------------

local painted = setmetatable({}, { __mode = "k" })
local colors
local FIXED = { white = { 1, 1, 1 }, shadow = { 0, 0, 0 }, bad = { 1, 0.33, 0.28 } } -- the same in every theme

local function put(object, name)
  local c = type(name) == "table" and name or FIXED[name] or colors[name]
  local set = object.SetTextColor or object.SetVertexColor
  set(object, c[1], c[2], c[3])
end

-- Gives an object a colour by name, now and after every change of theme. What shows a colour the player picks gets the colour
-- itself, { red, green, blue }, and keeps it.
function Style.Paint(object, name)
  painted[object] = name
  put(object, name)
end

-- theme: see Themes.Colors.
function Style.UseTheme(theme)
  colors = ns.Themes.Colors(theme)
  for object, color in pairs(painted) do put(object, color) end
end

function Style.StateColor(state, following)
  if state.met then return "accent" end
  return state == following and not state.calm and "next" or "empty"
end

-- Parts ------------------------------------------------------------------------

-- Gives text, or a field to type in, our font and a colour.
function Style.Font(object, size, color, outline)
  object:SetFont(FONT, size, outline and "OUTLINE" or "")
  Style.Paint(object, color or "text")
end

function Style.Text(parent, size, color, outline)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  Style.Font(fs, size, color, outline)
  return fs
end

-- A picture that keeps its corners when it is stretched. Kinds: round6, round10, round16, edge6, edge10.
function Style.Box(frame, kind, color, layer)
  local corner = tonumber(kind:match("%d+"))
  local t = frame:CreateTexture(nil, layer or "BACKGROUND")
  t:SetAllPoints()
  t:SetTexture(MEDIA .. kind)
  t:SetTextureSliceMargins(corner, corner, corner, corner)
  Style.Paint(t, color)
  return t
end

-- A soft shadow that lifts a window from the world.
function Style.Shadow(frame)
  local t = Style.Box(frame, "shadow24", "shadow")
  t:SetDrawLayer("BACKGROUND", -8)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", -16, 12)
  t:SetPoint("BOTTOMRIGHT", 16, -20)
end

function Style.Hover(button, kind)
  local t = Style.Box(button, kind, "white", "HIGHLIGHT")
  t:SetAlpha(0.1)
end

-- One of our own pictures, or any other with a whole path.
function Style.Picture(parent, size, file, color, layer)
  local t = parent:CreateTexture(nil, layer or "ARTWORK")
  t:SetSize(size, size)
  t:SetTexture(file:find("\\", 1, true) and file or MEDIA .. file)
  if color then Style.Paint(t, color) end
  return t
end

-- The pictures of the game have a light edge. This much of each side is left out, or it shows as white lines.
local EDGE = 0.08

-- A round icon. Set shows an item, or else a spell, or else the icon named in the class file.
local function setIcon(t, item, spell, name)
  t:SetTexture(item and C_Item.GetItemIconByID(item) or spell and C_Spell.GetSpellTexture(spell)
    or "Interface\\Icons\\" .. name)
end

local function makeRound(parent, t, whole)
  local mask = parent:CreateMaskTexture()
  mask:SetTexture(MEDIA .. "disc", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  mask:SetAllPoints(whole)
  t:AddMaskTexture(mask)
end

function Style.Icon(parent, size)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetSize(size, size)
  t:SetTexCoord(EDGE, 1 - EDGE, EDGE, 1 - EDGE)
  makeRound(parent, t, t)
  t.Set = setIcon
  return t
end

-- A round icon of two things, one in each half: split.Halves[1] and [2]. Place and size it as any other.
function Style.Split(parent, size)
  local split = parent:CreateTexture(nil, "ARTWORK")
  split:SetSize(size, size)
  split.Halves = {}
  for i = 1, 2 do
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetPoint(i == 1 and "TOPLEFT" or "TOPRIGHT", split)
    t:SetPoint(i == 1 and "BOTTOMRIGHT" or "BOTTOMLEFT", split, "BOTTOM", i == 1 and -0.5 or 0.5, 0)
    t:SetTexCoord(0.27, 0.73, EDGE, 1 - EDGE) -- the middle of the picture
    makeRound(parent, t, split)
    t.Set = setIcon
    split.Halves[i] = t
  end
  return split
end

-- The ring, with one part for each state. Update it with ring:Show(list of colour names).
function Style.Ring(parent, size)
  local ring = { parts = {} }
  for i = 1, ns.Classes.MAX_NEEDS do
    local t = parent:CreateTexture(nil, "OVERLAY")
    t:SetSize(size, size)
    t:SetPoint("CENTER")
    ring.parts[i] = t
  end
  -- Loading a picture is slow, so that is only done when the number of parts has changed.
  local function divide(n)
    ring.n = n
    for i, part in ipairs(ring.parts) do
      part:SetShown(i <= n)
      if i <= n then
        part:SetTexture(MEDIA .. "ring" .. n)
        part:SetRotation(-2 * math.pi * (i - 1) / n)
      end
    end
  end
  function ring:Show(names)
    if self.n ~= #names then divide(#names) end
    for i, name in ipairs(names) do Style.Paint(self.parts[i], name) end
  end
  return ring
end

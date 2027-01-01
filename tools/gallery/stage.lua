-- Put before every picture in this folder by tools/gallery.py: an empty stage with a glow and a
-- caption, so that only the addon's own windows are in the picture.
local Style, FONT = ns.Style, "Interface\\AddOns\\PressPlay\\Media\\Fonts\\Inter-Regular.ttf"
local stage = CreateFrame("Frame", "PPStage", nil)
stage:SetAllPoints(WorldFrame)
stage:SetFrameStrata("BACKGROUND")
local function fill(level, top, bottom, share)
  local t = stage:CreateTexture(nil, "BACKGROUND", nil, level)
  t:SetPoint("BOTTOMLEFT") t:SetPoint("BOTTOMRIGHT")
  t:SetHeight(1080 * share)
  t:SetColorTexture(1, 1, 1, 1)
  t:SetGradient("VERTICAL", CreateColor(unpack(bottom)), CreateColor(unpack(top)))
end
fill(0, { 0.03, 0.04, 0.07, 1 }, { 0.05, 0.07, 0.11, 1 }, 1)
fill(1, { 0.06, 0.36, 0.50, 0 }, { 0.06, 0.36, 0.50, 0.75 }, 1)

-- x and y are from the middle of the picture, which is 1920 x 1080.
local words = CreateFrame("Frame", nil, stage) -- above the windows and their shadows
words:SetAllPoints(stage)
words:SetFrameStrata("HIGH")
local function text(size, x, y, str, color, side)
  local fs = words:CreateFontString(nil, "OVERLAY")
  fs:SetFont(FONT, size, "")
  fs:SetTextColor(unpack(color or { 1, 1, 1 }))
  fs:SetJustifyH(side or "CENTER")
  fs:SetPoint(side or "CENTER", stage, "CENTER", x, y)
  fs:SetText(str)
  return fs
end
local SOFT, BLUE, GOLD, GREY = { 0.78, 0.83, 0.88 }, { 0.247, 0.78, 0.922 }, { 1, 0.82, 0.25 }, { 0.45, 0.49, 0.54 }
local function caption(big, small) text(58, 0, 440, big) text(28, 0, 372, small, SOFT) end
-- The soft shadow of a window turns into a hard box when it is drawn this large, so it is left out.
local function flat(frame)
  for _, t in ipairs({ frame:GetRegions() }) do
    if t.GetTexture and tostring(t:GetTexture()):find("shadow24") then t:Hide() end
  end
  for _, child in ipairs({ frame:GetChildren() }) do flat(child) end
end
local function place(frame, x, y, scale)
  if scale >= 2 then flat(frame) end
  frame:SetParent(stage)
  frame:SetFrameStrata("MEDIUM")
  frame:SetScale(scale)
  frame:ClearAllPoints()
  frame:SetPoint("CENTER", stage, "CENTER", x / scale, y / scale)
  frame:Show()
end
local function look(name) ns.DB.ui.look = name ns.Button.Dress() end
UIParent:Hide()

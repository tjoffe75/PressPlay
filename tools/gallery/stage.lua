-- Put before every picture in this folder by tools/gallery.py: an empty stage and a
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
-- Plain charcoal, so that the addon has the only colors. It is lighter than the dark windows, or they would be lost in it.
fill(0, { 0.075, 0.078, 0.086, 1 }, { 0.20, 0.205, 0.22, 1 }, 1)
-- A picture from the game, from the folder back. It is darker behind the words. close: only its left part, larger, so that
-- who stands in the middle stands to the right; the number is where that part begins, from the top (0 to 0.39).
-- share: how much of it is left, when it is not 0.61. With 0.44 nobody is there.
local function world(name, close, share)
  local t = stage:CreateTexture(nil, "BACKGROUND", nil, 1)
  t:SetAllPoints()
  t:SetTexture("Interface\\AddOns\\PressPlay\\Media\\" .. name .. ".png")
  if close then t:SetTexCoord(0, share or 0.61, close, close + (share or 0.61)) end
  t:SetVertexColor(0.72, 0.72, 0.76)
  fill(2, { 0.03, 0.03, 0.05, 0 }, { 0.03, 0.03, 0.05, 0.92 }, 0.55)
  local top = stage:CreateTexture(nil, "BACKGROUND", nil, 2)
  top:SetPoint("TOPLEFT") top:SetPoint("TOPRIGHT")
  top:SetHeight(1080 * 0.36)
  top:SetColorTexture(1, 1, 1, 1)
  top:SetGradient("VERTICAL", CreateColor(0.03, 0.03, 0.05, 0), CreateColor(0.03, 0.03, 0.05, 0.85))
end

-- x and y are from the middle of the picture, which is 1920 x 1080.
local words = CreateFrame("Frame", nil, stage) -- above the windows and their shadows
words:SetAllPoints(stage)
words:SetFrameStrata("HIGH")
local function text(size, x, y, str, color, side)
  local fs = words:CreateFontString(nil, "OVERLAY")
  fs:SetFont(FONT, size, "")
  fs:SetTextColor(unpack(color or { 1, 1, 1 }))
  fs:SetShadowColor(0, 0, 0, 0.7) fs:SetShadowOffset(2, -2)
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
  if scale > 1.4 then flat(frame) end
  frame:SetParent(stage)
  frame:SetFrameStrata("MEDIUM")
  frame:SetScale(scale)
  frame:ClearAllPoints()
  frame:SetPoint("CENTER", stage, "CENTER", x / scale, y / scale)
  frame:Show()
end
-- The addon only has one look at a time. After this the next look gets a button of its own, and the first one stays.
local function another()
  ns.Button.looks[ns.DB.ui.look].frame, ns.Button.holder, ns.SmallButtons.list, ns.SmallButtons.casts = nil, nil, {}, {}
  ns.SmallButtons.combos, ns.SmallButtons.column = {}, {}
end
local function look(name) ns.DB.ui.look = name ns.Button.Dress() end
-- A page of the settings to the left, and what it is good for beside it. rows: { title, line } for each.
local function settingsPage(page, small, rows)
  look("circle") ns.Settings.Toggle() openPage(page)
  caption("Make it yours", small)
  place(PressPlaySettings, -560, -110, math.min(1.22, 780 / PressPlaySettings:GetHeight())) -- below the words at the top
  for i, row in ipairs(rows) do
    local y = 190 - (i - 1) * 155
    text(38, -190, y, row[1], nil, "LEFT") text(25, -190, y - 46, row[2], SOFT, "LEFT")
  end
end
UIParent:Hide()

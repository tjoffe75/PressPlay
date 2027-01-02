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
  ns.BigButton.looks[ns.DB.ui.look].frame, ns.BigButton.holder, ns.SmallButtons.list, ns.SmallButtons.casts = nil, nil, {}, {}
  ns.SmallButtons.combos, ns.SmallButtons.extras, ns.SmallButtons.column = {}, {}, {}
end
local function look(name) ns.DB.ui.look = name ns.BigButton.Dress() end
-- Something that lights up, with its words under it.
local function column(frame, x, title, one, two, color)
  place(frame, x, 170, 2.4)
  text(36, x, -75, title, color or BLUE) text(26, x, -127, one, SOFT) text(26, x, -165, two, SOFT)
end
-- A timer that lies at the bottom, with its words beside it.
local function timer(frame, title, line)
  place(frame, -660, -330, 1.9)
  text(36, -430, -310, title, BLUE, "LEFT") text(26, -430, -360, line, SOFT, "LEFT")
end
-- A word and a thin line to the button it is about. gap: how far from the button the line begins.
local function mark(button, str, more, left, gap)
  local line = words:CreateTexture(nil, "ARTWORK")
  line:SetColorTexture(0.78, 0.83, 0.88, 0.8) line:SetSize(40, 2)
  local a, b, way = left and "RIGHT" or "LEFT", left and "LEFT" or "RIGHT", left and -1 or 1
  line:SetPoint(a, button, b, (gap or 26) * way, 0)
  local one, two = text(32, 0, 0, str, nil, a), text(24, 0, 0, more, SOFT, a)
  one:ClearAllPoints() one:SetPoint(a, line, b, 16 * way, 16)
  two:ClearAllPoints() two:SetPoint(a, line, b, 16 * way, -20)
end
-- What the colors of the ring mean. x is the middle of the button.
local function colors(x)
  for i, row in ipairs({ { BLUE, "Done" }, { GOLD, "Next" }, { GREY, "Still to do" } }) do
    local at = x - 230 + (i - 1) * 190
    local dot = Style.Picture(stage, 26, "disc", nil, "ARTWORK")
    local c = i == 1 and ns.Classes.color or row[1]
    dot:SetPoint("CENTER", stage, "CENTER", at, -440) dot:SetVertexColor(unpack(c))
    text(30, at + 28, -440, row[2], nil, "LEFT")
  end
end
-- The player's dots both ways, round and as bars. missing: the key of the one that is not on the target. right: how much
-- further to the right, when nobody stands there.
local function dots(missing, right)
  local D, all, icons, bars = ns.Dots, {}, -580 + (right or 0), 130 + (right or 0)
  for _, dot in ipairs(ns.Class.dots) do known[dot.spells[1]] = true end
  ns.DB.ui.dots = "bars" look("circle") ns.Settings.Toggle() openPage("Controls") D.Preview()
  ns.DB.ui.dots = "icons" ns.BigButton.Dress()
  for _, way in ipairs({ "icons", "bars" }) do
    for i, dot in ipairs(ns.Class.dots) do all[#all + 1] = { (dot.key == missing and D.lacks or D.examples)[way][dot.key], way, i } end
  end
  PressPlaySettings:Hide()
  local n = #ns.Class.dots
  local larger = n < 4 and 1.35 or 1
  for _, one in ipairs(all) do
    if one[2] == "icons" then place(one[1], icons + (one[3] - (n + 1) / 2) * 122 * larger, 20, 1.9 * larger)
    else place(one[1], bars, 20 - (one[3] - (n + 1) / 2) * 76 * larger, math.min(2, 1.7 * larger)) end
  end
  text(36, icons, -260, "Round icons", BLUE) text(36, bars, -260, "Or bars", BLUE)
  text(26, icons, -312, "What is missing is dim", SOFT) text(26, bars, -312, "With the name and the time left", SOFT)
end
-- A page of the settings to the left, and what it is good for beside it. rows: { title, line } for each.
local function settingsPage(page, small, rows, big)
  look("circle") ns.Settings.Toggle() openPage(page)
  caption(big or "Make it yours", small)
  place(PressPlaySettings, -560, -110, math.min(1.22, 780 / PressPlaySettings:GetHeight())) -- below the words at the top
  for i, row in ipairs(rows) do
    local y = 190 - (i - 1) * 155
    text(38, -190, y, row[1], nil, "LEFT") text(25, -190, y - 46, row[2], SOFT, "LEFT")
  end
end
-- One small button, drawn large on a card, with what its clicks do. key: the need it is for. wide: half the width of the card.
-- rows: { title, line } twice, and last, the words at the bottom.
local function card(key, x, wide, edge, title, color, rows)
  local f = CreateFrame("Frame", nil, stage)
  f:SetSize(wide, 290)
  Style.Box(f, "round10", "panel"):SetAlpha(0.88)
  if edge then Style.Box(f, "edge10", "next", "ARTWORK") end
  place(f, x, -45, 2)
  f:SetFrameStrata("LOW") -- below the button
  text(36, x, 190, title, color)
  for _, q in ipairs(ns.BigButton.look.frame.Buttons) do
    if q.button.need.key == key then q:SetSize(38, 38) place(q, x, 85, 3.6) else q:Hide() end
  end
  for i, row in ipairs(rows) do
    local y = -50 - (i - 1) * 110
    text(32, x, y, row[1]) text(27, x, y - 43, row[2], SOFT)
  end
  text(26, x, -285, rows.last, color)
end
UIParent:Hide()

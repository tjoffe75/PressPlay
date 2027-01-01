local _, ns = ...

-- A small window for a class that has no profile yet. It comes by itself once for each character,
-- and after that only when the player asks for it.
local Soon = {}
ns.Soon = Soon
local Style, Widgets, Copy = ns.Style, ns.Widgets, ns.Copy

local WIDTH, TEXT = 340, 92

-- The title, the text and a last line, which may be empty.
function Soon.Words()
  local Classes = ns.Classes
  local class = LOCALIZED_CLASS_NAMES_MALE[Classes.token] or Classes.token
  if Classes.turnedOff then return Copy.offTitle:format(class), Copy.offText:format(Classes.turnedOff), "" end
  local ready = Classes.Ready()
  return Copy.soonTitle:format(class), Copy.soonText, #ready > 0 and Copy.soonReady:format(table.concat(ready, ", ")) or ""
end

local function build()
  Style.UseTheme(ns.DB.ui.theme)
  local title, text, ready = Soon.Words()
  local f = Widgets.Window("PressPlaySoon", Copy.title, WIDTH)
  f:SetPoint("CENTER", 0, 120)

  local icon = Style.Icon(f, 52)
  icon:SetPoint("TOPLEFT", Widgets.PAD + 4, -54)
  icon:SetAtlas("classicon-" .. ns.Classes.token:lower())

  f.Head = Style.Text(f, 14, "accent")
  f.Head:SetPoint("TOPLEFT", TEXT, -52)
  f.Head:SetText(title)
  f.Body = Style.Text(f, 12)
  f.Body:SetPoint("TOPLEFT", f.Head, "BOTTOMLEFT", 0, -8)
  f.Body:SetWidth(WIDTH - TEXT - Widgets.PAD)
  f.Body:SetJustifyH("LEFT")
  f.Body:SetSpacing(3)
  f.Body:SetText(text)
  f.Ready = Style.Text(f, 12, "muted")
  f.Ready:SetPoint("TOPLEFT", f.Body, "BOTTOMLEFT", 0, -8)
  f.Ready:SetText(ready)

  local ok = Widgets.Tile(f, Copy.gotIt)
  ok:SetOn(true)
  ok:SetSize(96, 30)
  ok:SetPoint("BOTTOMRIGHT", -Widgets.PAD, Widgets.PAD)
  ok:SetScript("OnClick", function() f:Hide() end)
  f:SetHeight(52 + f.Head:GetStringHeight() + f.Body:GetStringHeight() + f.Ready:GetStringHeight() + 78)
  Soon.frame = f
end

function Soon.IsOpen() return Soon.frame ~= nil and Soon.frame:IsShown() end

function Soon.Toggle()
  if not Soon.frame then build() end
  Soon.frame:SetShown(not Soon.frame:IsShown())
end

-- A little after the login, because the game closes open windows while it starts.
function Soon.FirstTime()
  if ns.DB.char.told then return end
  C_Timer.After(2, function()
    ns.DB.char.told = true
    if not Soon.IsOpen() then Soon.Toggle() end
  end)
end

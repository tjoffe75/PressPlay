local _, ns = ...

-- The window with the settings, and what its pages are made of. Each page is a file of its own and adds
-- itself with Settings.AddPage; they stand in the order of the .toc. Every change shows at once.
local S = { pages = {} }
ns.Settings = S
local Style, Widgets, Copy, Combat = ns.Style, ns.Widgets, ns.Copy, ns.Combat

local WIDTH, TOP = 410, 96 -- where the pages begin, under the title and the tabs
local PAD, GAP = Widgets.PAD, Widgets.GAP
local INNER = WIDTH - 2 * PAD

-- make(f) fills the page and gives back how tall it became. wanted, optional: says whether the class has use for it.
function S.AddPage(label, make, wanted) S.pages[#S.pages + 1] = { label = label, make = make, wanted = wanted } end

-- For the pages: the sizes, and what more than one of them uses.
-- The width of a card, the margin inside it, the height of a chip and of a line on a card.
local Page = { INNER = INNER, EDGE = 12, CHIP = 26, ROW = 36 }
S.Page = Page

-- After a change: shows it on the button and in this window. dress when the look itself has changed.
function Page.Changed(dress)
  if dress then ns.BigButton.Dress() else ns.BigButton.Refresh() end
  S.Refresh()
end

-- After a change of what is on the screen.
function Page.ShowAll()
  ns.Classes.Tell("Refresh")
  ns.MinimapIcon.Refresh()
  Page.Changed(true)
end

-- Makes a chip ask first: only a second click within a few seconds does it.
function Page.AskTwice(b, text, act)
  local asked
  local function ask(now)
    asked = now
    b:SetOn(now ~= nil)
    b.Label:SetText(now and Copy.resetSure or text)
  end
  ask(nil)
  b:SetScript("OnHide", function() ask(nil) end)
  b:SetScript("OnClick", Combat.Guard(function()
    if not asked then
      local now = {}
      ask(now)
      C_Timer.After(5, function() if asked == now then ask(nil) end end)
      return
    end
    ask(nil)
    act()
  end, true))
  return b
end

function Page.Heading(f, text, x, y)
  local fs = Style.Text(f, 12, "muted")
  fs:SetPoint("TOPLEFT", x, -y)
  fs:SetText(text)
  return fs
end

-- fn is called each time the window is brought up to date.
function Page.OnUpdate(f, fn) f.Updates[#f.Updates + 1] = fn end

function Page.Card(f, y)
  local card = CreateFrame("Frame", nil, f)
  card:SetPoint("TOPLEFT", PAD, -y)
  card:SetWidth(INNER)
  card.Updates = f.Updates
  Style.Box(card, "round10", "tile")
  return card
end

-- Gives a switch its name, and keeps it up to date.
function Page.Named(f, control, label)
  control.text = label
  Page.OnUpdate(f, function() control:Update() end)
  return control
end

local function rowToggle(card, row)
  local toggle = Widgets.Toggle(card, row.text)
  toggle:SetHitRectInsets(-(INNER - 60), -Page.EDGE, -8, -8)
  toggle:SetScript("OnClick", Combat.Guard(row.press))
  Page.OnUpdate(card, function() toggle:SetOn(row.on()) end)
  return toggle
end

-- A card with a line for each setting: an on-off switch, or what control(card) makes. Each can have wanted(): without
-- it the line is not there, and the rest close up, and title(): what it is called now. label, optional: a heading above.
-- most: how many lines can be there at once. Gives back where the next part begins, and the card.
function Page.Rows(f, y, label, rows, most)
  if #rows == 0 then return y end
  if label then
    Page.Heading(f, label, PAD, y)
    y = y + 20
  end
  local card, lines, parts = Page.Card(f, y), {}, {}
  for i, row in ipairs(rows) do
    local control = row.control and row.control(card) or rowToggle(card, row)
    parts[i] = { row = row, control = control, words = Widgets.Beside(control, row.text, Page.EDGE) }
    if i > 1 then lines[i - 1] = Widgets.Line(card, (i - 1) * Page.ROW, Page.EDGE) end
  end
  Page.OnUpdate(card, function()
    local n = 0
    for _, part in ipairs(parts) do
      local on = not part.row.wanted or part.row.wanted()
      part.control:SetShown(on)
      part.words:SetShown(on)
      if part.row.title then part.words:SetText(part.row.title()) end
      if on then
        n = n + 1
        part.control:ClearAllPoints()
        part.control:SetPoint("RIGHT", card, "TOPRIGHT", -Page.EDGE, -(n - 0.5) * Page.ROW)
      end
    end
    for i, line in ipairs(lines) do line:SetShown(i < n) end
    card:SetHeight(n * Page.ROW)
  end)
  return y + (most or #rows) * Page.ROW + 14, card
end

local function build()
  local f = Widgets.Window("PressPlaySettings", Copy.title, WIDTH)
  f:SetPoint("CENTER", -410, 20) -- beside the button and the procs, so that every change can be seen
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f.Updates, f.Pages = {}, {}

  local tabs, height, open, pages = {}, 0, 1, {}
  for _, page in ipairs(S.pages) do
    if not page.wanted or page.wanted() then pages[#pages + 1] = page end
  end
  for i, page in ipairs(pages) do
    local p = CreateFrame("Frame", nil, f)
    p:SetPoint("TOPLEFT", 0, -TOP)
    p:SetWidth(WIDTH)
    p.Updates = f.Updates
    local h = page.make(p)
    p:SetHeight(h)
    height = math.max(height, h)
    tabs[i], f.Pages[i] = { page.label, i }, p
  end
  -- All pages have the height of the tallest, so that the window stays still when the page changes.
  height = TOP + height + PAD - GAP
  f.Tabs = Widgets.Switch(f, INNER, tabs, function() return open end, function(i)
    open = i
    S.Refresh()
  end)
  f.Tabs:SetPoint("TOPLEFT", PAD, -50)
  Page.OnUpdate(f, function()
    f.Tabs:Update()
    for i, p in ipairs(f.Pages) do p:SetShown(i == open) end
  end)
  f:SetHeight(height)
  f:SetScale(math.min(1, UIParent:GetHeight() / (height + 20))) -- a class with a lot to choose still fits

  local function opened()
    ns.Move.Refresh()
    ns.Holds.Preview()
    ns.Dots.Preview()
    ns.Alerts.Preview()
  end
  f:SetScript("OnShow", opened)
  f:SetScript("OnHide", opened)
  S.frame = f
end

function S.Refresh()
  if not S.frame then return end
  for _, update in ipairs(S.frame.Updates) do update() end
end

function S.IsOpen() return S.frame ~= nil and S.frame:IsShown() end

function S.Hide()
  if S.frame then S.frame:Hide() end
end

S.Toggle = Combat.Guard(function()
  if not ns.BigButton.look then return end
  if not S.frame then build() end
  S.Refresh()
  S.frame:SetShown(not S.frame:IsShown())
end, true)

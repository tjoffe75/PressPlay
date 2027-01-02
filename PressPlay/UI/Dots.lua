local _, ns = ...

-- The player's own spells on the target, such as those that hurt it for a while: how long each has left, and dim when it
-- is missing. Only those the player has learned are there. A class names them, in the order they stand:
--   dots = { { key, name, icon, spells = { every rank, and those that take the same place } }, .. }
--     onMe    optional, true for one on the player, such as a seal. It is there when the others are: with an enemy as target
--     anyones optional, true when it does not matter who cast it, such as what all of the same class share
--     stacks  optional, true when there can be more than one
--     talent  optional: what the player must know, when that is not the spells themselves, such as what leaves them there
-- In combat no addon can see them, so the game shows what is there (see UI/AuraWatch.lua). It lies over the dim one.
local Dots = { containers = {}, mine = {}, looks = {}, lacks = {}, examples = {}, spots = {} }
ns.Dots = Dots
local Style, Needs, Widgets, DB = ns.Style, ns.Needs, ns.Widgets, ns.DB

-- What the game is to look for.
local function filter(dot) return (dot.onMe and "HELPFUL" or "HARMFUL") .. (dot.anyones and "" or "|PLAYER") end
local DIM = 0.35

local function dots() return ns.Class.dots or {} end

-- The player can take each of them away.
local function hiddenKey(dot) return "dot_" .. dot.key end
function Dots.Hidden(dot) return DB.class.hidden[hiddenKey(dot)] == true end
function Dots.Hide(dot, on) DB.class.hidden[hiddenKey(dot)] = on or nil end

-- What the player has learned, and with wanted only what is not taken away.
function Dots.Learned(wanted)
  local list = {}
  for _, dot in ipairs(dots()) do
    if Needs.Best(dot.talent or dot.spells) and not (wanted and Dots.Hidden(dot)) then list[#list + 1] = dot end
  end
  return list
end

-- Drawing --------------------------------------------------------------------------------

-- Each way to show them: the size of one, from one to the next, and how it is drawn.
local ways = { icons = { width = 50, height = 50, step = 62 },
  bars = { width = Widgets.BAR_WIDTH, height = Widgets.BAR_HEIGHT, step = Widgets.BAR_HEIGHT + 6, down = true } }

function ways.icons.Draw(parent, dot)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(50, 50)
  Style.Picture(f, 50, "disc", "panel", "BACKGROUND"):SetPoint("CENTER")
  f.Icon = Style.Icon(f, 34)
  f.Icon:SetPoint("CENTER")
  f.Icon:Set(nil, nil, dot.icon)
  f.Bar = Widgets.Gauge(f, "gauge", 48, 48)
  f.Time = Style.Text(f, 13, "white", true)
  f.Time:SetPoint("TOP", f, "BOTTOM", 0, -4)
  return f
end

function ways.bars.Draw(parent, dot) return Widgets.TimeBar(parent, dot.name, nil, dot.icon) end

local function draw(way, parent, dot)
  local f = ways[way].Draw(parent, dot)
  if dot.stacks then
    local top = CreateFrame("Frame", nil, f) -- over the time left
    top:SetAllPoints()
    top:SetFrameLevel(f.Bar:GetFrameLevel() + 2)
    f.Count = Style.Text(top, 13, "white", true)
    f.Count:SetPoint("BOTTOMRIGHT", f.Icon, 4, -3)
  end
  f:SetPoint("CENTER", Dots.spots[dot.key])
  return f
end

local function dim(f)
  f.Icon:SetDesaturated(true)
  f.Icon:SetAlpha(DIM)
  f.Time:Hide()
  f.Bar:Hide()
  if f.Count then f.Count:Hide() end
  if f.Name then f.Name:SetAlpha(DIM) end
  return f
end

-- Made when it is chosen. All that the class has, also what is not learned yet: that is never on an enemy.
local function build(way)
  local lacks, looks = {}, {}
  Dots.lacks[way], Dots.looks[way] = lacks, looks
  for _, dot in ipairs(dots()) do lacks[dot.key] = dim(draw(way, Dots.body, dot)) end
  local c = ns.AuraWatch.Container(Dots.body, "target")
  Dots.containers[way] = c
  for _, dot in ipairs(dots()) do
    if dot.onMe and not Dots.mine[way] then Dots.mine[way] = ns.AuraWatch.Container(Dots.body, "player") end
    ns.AuraWatch.Add(dot.onMe and Dots.mine[way] or c, dot.key, filter(dot), { spells = dot.spells }, function(b)
      local f = draw(way, b, dot)
      b:SetIcon(f.Icon)
      b:SetDurationBar(f.Bar, { direction = Enum.StatusBarTimerDirection.RemainingTime })
      b:SetDurationText(f.Time, {})
      if f.Count then b:SetApplicationCount(f.Count, {}) end
      looks[dot.key] = f
    end)
  end
end

-- While playing ----------------------------------------------------------------------------

local watch = CreateFrame("Frame")
Dots.watch = watch

local function isPreview() return ns.Settings.IsOpen() and not ns.BigButton.fighting end

-- Made clear and not hidden, because the game's own frame is in it, and this is also done in combat.
local function update() Dots.body:SetAlpha(not isPreview() and ns.Game.IsFoe("target") and 1 or 0) end

watch:SetScript("OnEvent", function(_, event)
  -- The game's frame does not notice by itself that the target is somebody else now.
  if event == "PLAYER_TARGET_CHANGED" then Dots.containers[DB.ui.dots]:UpdateAllAuras() end
  update()
end)

local function listen(on)
  watch:UnregisterAllEvents()
  if not on then return end
  watch:RegisterEvent("PLAYER_TARGET_CHANGED")
  watch:RegisterUnitEvent("UNIT_HEALTH", "target") -- it died
  watch:RegisterUnitEvent("UNIT_FACTION", "target") -- it became an enemy
end

-- Showing it -------------------------------------------------------------------------------

local function make()
  local f = CreateFrame("Frame", "PressPlayDots", UIParent)
  f:SetFrameStrata("MEDIUM")
  Dots.place, Dots.body = f, CreateFrame("Frame", nil, f)
  Dots.body:SetAllPoints()
  for _, dot in ipairs(dots()) do
    Dots.spots[dot.key] = CreateFrame("Frame", nil, f)
    Dots.spots[dot.key]:SetSize(1, 1)
    Dots.spots[dot.key]:SetPoint("CENTER")
  end
  ns.Move.Add(f, Dots.Title(), "dots")
  ns.Move.Place()
end

-- Side by side or under each other, around the middle.
local function arrange(way, list)
  local long = (#list - 1) * way.step
  Dots.place:SetScale(DB.ui.scale)
  Dots.place:SetSize(way.width + (way.down and 0 or long), way.height + (way.down and long or 0))
  for i, dot in ipairs(list) do
    local along = (i - 1) * way.step - long / 2
    Dots.spots[dot.key]:SetPoint("CENTER", way.down and 0 or along, way.down and -along or 0)
  end
end

-- Shows those in the list, and no others, of one of the ways.
local function only(all, way, list)
  for name, frames in pairs(all) do
    for _, f in pairs(frames) do f:Hide() end
    for _, dot in ipairs(name == way and list or {}) do
      if frames[dot.key] then frames[dot.key]:Show() end
    end
  end
end

-- While the settings are open they are there to see and to drag, with a made-up time.
function Dots.Preview()
  if not Dots.place then return end
  local way, list = DB.ui.dots, isPreview() and Dots.Learned(true) or {}
  if way ~= "off" and #list > 0 and not Dots.examples[way] then Dots.examples[way] = {} end
  for i, dot in ipairs(way ~= "off" and list or {}) do
    local made = Dots.examples[way]
    local f = made[dot.key] or draw(way, Dots.place, dot)
    made[dot.key] = f
    f.Bar:SetMinMaxValues(0, 20)
    f.Bar:SetValue(17 - 3 * i)
    f.Time:SetText(17 - 3 * i .. "s")
    if f.Count then f.Count:SetText(3) end
  end
  only(Dots.examples, way, list)
  update()
end

-- After a change of the spells or the settings. Outside combat only. Nothing is made before there is something to show.
function Dots.Refresh()
  local way, list = DB.ui.dots, Dots.Learned(true)
  local on = way ~= "off" and #list > 0
  if on and not Dots.place then make() end
  if not Dots.place then return end
  if on and not Dots.containers[way] then xpcall(build, geterrorhandler(), way) end -- the button works without it
  for _, all in ipairs({ Dots.containers, Dots.mine }) do
    for name, c in pairs(all) do c:SetEnabled(on and name == way) end
  end
  listen(on and Dots.containers[way] ~= nil)
  only(Dots.lacks, way, list)
  Dots.place:SetShown(on)
  if on then arrange(ways[way], list) end
  Dots.Preview()
  ns.Move.Refresh()
end

-- The word for it in the settings. Nil when the class has nothing of the sort.
function Dots.Title() return #dots() > 0 and (ns.Class.dotsName or ns.Copy.dots) or nil end

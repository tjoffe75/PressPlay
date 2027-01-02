local _, ns = ...

-- The player's own spells on the target, such as those that hurt it for a while: how long each has left, and dim when it
-- is missing. Only those the player has learned are there, and of them those it is time for (see Core/DotSets.lua).
-- A class names them, in the order they stand:
--   dots = { { key, name, icon, spells = { every rank, and those that take the same place } }, .. }
--     onMe    optional, true for one on the player, such as a seal. It is there when the others are: with an enemy as target
--     anyones optional, true when it does not matter who cast it, such as what all of the same class share
--     stacks  optional, true when there can be more than one
--     form, onFriend  optional: when it is time for it (see Core/DotSets.lua)
--     talent  optional: what the player must know, when that is not the spells themselves, such as what leaves them there
-- In combat no addon can see them, so the game shows what is there (see UI/AuraWatch.lua). It lies over the dim one.
-- Each set has a frame of its own, in pages, and a container of the game for each way to show it.
local Dots = { pages = {}, containers = {}, mine = {}, looks = {}, lacks = {}, examples = {}, spots = {} }
ns.Dots = Dots
local Style, Needs, Widgets, DB, DotSets = ns.Style, ns.Needs, ns.Widgets, ns.DB, ns.DotSets

-- What the game is to look for.
local function filter(dot) return ((dot.onMe or dot.onFriend) and "HELPFUL" or "HARMFUL") .. (dot.anyones and "" or "|PLAYER") end
local DIM = 0.35

local function dots() return ns.Class.dots or {} end

-- The player can take each of them away.
local function hiddenKey(dot) return "dot_" .. dot.key end
function Dots.Hidden(dot) return DB.class.hidden[hiddenKey(dot)] == true end
function Dots.Hide(dot, on)
  DB.class.hidden[hiddenKey(dot)] = on or nil
  Dots.sample = DotSets.With(dot) -- the settings show what was changed
end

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

local function draw(way, parent, dot, id)
  local f = ways[way].Draw(parent, dot)
  if dot.stacks then
    local top = CreateFrame("Frame", nil, f) -- over the time left
    top:SetAllPoints()
    top:SetFrameLevel(f.Bar:GetFrameLevel() + 2)
    f.Count = Style.Text(top, 13, "white", true)
    f.Count:SetPoint("BOTTOMRIGHT", f.Icon, 4, -3)
  end
  f:SetPoint("CENTER", Dots.spots[id])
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

-- One set, all that the class has in it, also what is not learned yet: that is never on anybody.
local function buildSet(way, set)
  local page, lacks, looks = Dots.pages[set.key], Dots.lacks[way], Dots.looks[way]
  for _, p in ipairs(set.places) do lacks[p.id] = dim(draw(way, page, p.dot, p.id)) end
  local c, mine = ns.AuraWatch.Container(page, "target"), nil
  Dots.containers[way][set.key] = c
  for _, p in ipairs(set.places) do
    local dot = p.dot
    if dot.onMe and not mine then
      mine = ns.AuraWatch.Container(page, "player")
      Dots.mine[way][set.key] = mine
    end
    ns.AuraWatch.Add(dot.onMe and mine or c, dot.key, filter(dot), { spells = dot.spells }, function(b)
      local f = draw(way, b, dot, p.id)
      b:SetIcon(f.Icon)
      b:SetDurationBar(f.Bar, { direction = Enum.StatusBarTimerDirection.RemainingTime })
      b:SetDurationText(f.Time, {})
      if f.Count then b:SetApplicationCount(f.Count, {}) end
      looks[p.id] = f
    end)
  end
end

-- Made when it is chosen.
local function build(way)
  for _, all in ipairs({ Dots.containers, Dots.mine, Dots.lacks, Dots.looks }) do all[way] = {} end
  for _, set in ipairs(DotSets.All()) do buildSet(way, set) end
end

-- While playing ----------------------------------------------------------------------------

local watch = CreateFrame("Frame")
Dots.watch = watch

local function isPreview() return ns.Settings.IsOpen() and not ns.BigButton.fighting end

-- Made clear and not hidden, because the game's own frame is in it, and this is also done in combat.
local function update()
  local now = not isPreview() and DotSets.Now() or nil
  for key, page in pairs(Dots.pages) do page:SetAlpha(key == now and 1 or 0) end
end

watch:SetScript("OnEvent", function(_, event)
  -- The game's frame does not notice by itself that the target is somebody else now.
  if event == "PLAYER_TARGET_CHANGED" then
    for _, c in pairs(Dots.containers[DB.ui.dots]) do c:UpdateAllAuras() end
  end
  update()
end)

local function listen(on)
  watch:UnregisterAllEvents()
  if not on then return end
  watch:RegisterEvent("PLAYER_TARGET_CHANGED")
  watch:RegisterUnitEvent("UNIT_HEALTH", "target") -- it died
  watch:RegisterUnitEvent("UNIT_FACTION", "target") -- it became an enemy
  if DotSets.ByForm() then watch:RegisterEvent("UPDATE_SHAPESHIFT_FORM") end
end

-- Showing it -------------------------------------------------------------------------------

local function make()
  local f = CreateFrame("Frame", "PressPlayDots", UIParent)
  f:SetFrameStrata("MEDIUM")
  Dots.place = f
  for _, set in ipairs(DotSets.All()) do
    local page = CreateFrame("Frame", nil, f)
    page:SetAllPoints()
    Dots.pages[set.key] = page
    for _, p in ipairs(set.places) do
      Dots.spots[p.id] = CreateFrame("Frame", nil, f)
      Dots.spots[p.id]:SetSize(1, 1)
      Dots.spots[p.id]:SetPoint("CENTER")
    end
  end
  ns.Move.Add(f, Dots.Title(), "dots")
  ns.Move.Place()
end

-- What is shown of a set, of those the player has learned and wants.
local function shown(set, list)
  local places = {}
  for _, p in ipairs(set.places) do
    if tContains(list, p.dot) then places[#places + 1] = p end
  end
  return places
end

-- Each set side by side or under each other, around the middle. There is room for the longest.
local function arrange(way, list)
  local longest = 0
  for _, set in ipairs(DotSets.All()) do
    local places = shown(set, list)
    local long = math.max(0, #places - 1) * way.step
    longest = math.max(longest, long)
    for i, p in ipairs(places) do
      local along = (i - 1) * way.step - long / 2
      Dots.spots[p.id]:SetPoint("CENTER", way.down and 0 or along, way.down and -along or 0)
    end
  end
  Dots.place:SetScale(DB.ui.scale)
  Dots.place:SetSize(way.width + (way.down and 0 or longest), way.height + (way.down and longest or 0))
end

-- Shows those on these places, and no others, of one of the ways.
local function only(all, way, places)
  for name, frames in pairs(all) do
    for _, f in pairs(frames) do f:Hide() end
    for _, p in ipairs(name == way and places or {}) do
      if frames[p.id] then frames[p.id]:Show() end
    end
  end
end

-- The set to show in the settings: that of the last change there, or of the form the player is in. One with nothing in it
-- gives way to one that has.
local function sample(list)
  local wanted, best = Dots.sample or DotSets.OfForm(), {}
  for _, set in ipairs(DotSets.All()) do
    local places = shown(set, list)
    if #places > 0 and (#best == 0 or set.key == wanted) then best = places end
  end
  return best
end

-- While the settings are open they are there to see and to drag, with a made-up time.
function Dots.Preview()
  if not Dots.place then return end
  if not isPreview() then Dots.sample = nil end
  local way = DB.ui.dots
  local places = isPreview() and way ~= "off" and sample(Dots.Learned(true)) or {}
  if #places > 0 and not Dots.examples[way] then Dots.examples[way] = {} end
  for i, p in ipairs(places) do
    local made = Dots.examples[way]
    local f = made[p.id] or draw(way, Dots.place, p.dot, p.id)
    made[p.id] = f
    f.Bar:SetMinMaxValues(0, 20)
    f.Bar:SetValue(17 - 3 * i)
    f.Time:SetText(17 - 3 * i .. "s")
    if f.Count then f.Count:SetText(3) end
  end
  only(Dots.examples, way, places)
  update()
end

-- Tells the game to look for those of one of the ways, or of none.
local function look(wanted)
  for _, all in ipairs({ Dots.containers, Dots.mine }) do
    for way, sets in pairs(all) do
      for _, c in pairs(sets) do c:SetEnabled(way == wanted) end
    end
  end
end

-- After a change of the spells or the settings. Outside combat only. Nothing is made before there is something to show.
function Dots.Refresh()
  local way, list = DB.ui.dots, Dots.Learned(true)
  local on = way ~= "off" and #list > 0
  if on and not Dots.place then make() end
  if not Dots.place then return end
  if on and not Dots.containers[way] then xpcall(build, geterrorhandler(), way) end -- the button works without it
  look(on and way or nil)
  listen(on and Dots.containers[way] ~= nil)
  local all = {}
  for _, set in ipairs(DotSets.All()) do tAppendAll(all, shown(set, list)) end
  only(Dots.lacks, way, all)
  Dots.place:SetShown(on)
  if on then arrange(ways[way], list) end
  Dots.Preview()
  ns.Move.Refresh()
end

-- The word for it in the settings. Nil when the class has nothing of the sort.
function Dots.Title() return #dots() > 0 and (ns.Class.dotsName or ns.Copy.dots) or nil end

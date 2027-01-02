-- class: each
-- Random play: whatever the player does, in any order, nothing may break. Then the cost of it.
local B, Q, K, M, S, DB = ns.BigButton, ns.SmallButtons, ns.Keys, ns.Move, ns.Settings, ns.DB
local seed = 7
local function rnd(n) seed = (seed * 16807) % 2147483647 return seed % n + 1 end
local function pick(list) return list[rnd(#list)] end
local errors, seen = 0, {}
local function try(what, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then
    errors = errors + 1
    local short = what .. ": " .. tostring(err):gsub("^.*AddOns.", "")
    if not seen[short] then seen[short] = true failed[#failed + 1] = short end
  end
end

local spells, items = {}, { 17031, 17032 }
for _, need in ipairs(ns.Class.needs) do
  for _, part in ipairs(need.choices or { need }) do for _, id in ipairs(part.spells or {}) do spells[#spells + 1] = id end end
  for _, id in ipairs(need.items or {}) do items[#items + 1] = id end
end
for _, dot in ipairs(ns.Class.dots or {}) do for _, id in ipairs(dot.spells) do spells[#spells + 1] = id end end
for _, list in ipairs({ ns.Class.extras or {}, ns.Class.warnings or {}, ns.Class.reminders or {}, { ns.Class.counter, ns.Class.announce } }) do for _, thing in pairs(list) do for _, part in ipairs(thing.choices or { thing }) do for _, id in ipairs(part.spells) do spells[#spells + 1] = id end end end end
for _, city in ipairs(ns.Class.travel and ns.Class.travel.cities or {}) do spells[#spells + 1] = city.me spells[#spells + 1] = city.group end
for _, e in ipairs(ns.Class.totems or {}) do for _, part in ipairs(e.choices) do for _, id in ipairs(part.spells) do spells[#spells + 1] = id end end end
local R = ns.TotemRow.row
local own = ns.BlessingsWindow or { Toggle = function() end, Hide = function() end }
local Travel = ns.Travel or { Toggle = own.Toggle, Hide = own.Hide, frame = { Tiles = {} } }
S.Toggle() S.Toggle() Travel.Toggle() Travel.Toggle()
local tiles = {}
for _, c in ipairs(settingsParts()) do
  if c.Label or c.SetOn then tiles[#tiles + 1] = c end
  for _, b in ipairs(c.Buttons or {}) do tiles[#tiles + 1] = b end
end
for i = #tiles, 1, -1 do local t = tiles[i].Label and tiles[i].Label:GetText() if t == "Change" then table.remove(tiles, i) end end

local function hover(b) if b:GetScript("OnEnter") then b:GetScript("OnEnter")(b) b:GetScript("OnLeave")(b) end end
local function hoverAll()
  hover(B.action) hover(M.cover) hover(ns.MinimapIcon.button)
  for _, list in ipairs({ Q.list, Q.casts, Q.extras, Travel.frame.Tiles, tiles }) do for _, b in ipairs(list) do hover(b) end end
end
local fight = false
local steps = {
  learn = function() known[pick(spells)] = true end,
  forget = function() known[pick(spells)] = nil end,
  bag = function() bags[pick(items)] = rnd(60) - 1 end,
  aura = function() local id = pick(spells) auras[id] = not auras[id] or nil end,
  tile = function()
    if fight then return end
    local t = pick(tiles)
    if t.Slider then t.Slider:GetScript("OnValueChanged")(t.Slider, 50 + rnd(150), true) else t:Click() end
  end,
  pet = function() pet = not pet end, ride = function() riding = not riding end,
  weapon = function() local hand = 16 + rnd(2) - 1 weapons[hand] = pick({ true, false }) marks[hand] = weapons[hand] and pick({ 8059, 8061, 1803, 1825, 2628 }) or nil end,
  cost = function() for _, n in ipairs(ns.Class.needs) do if n.costs then bags[n.costs.item] = rnd(3) - 1 end end end,
  called = function() local n = pick(ns.Class.needs) if n.choices then ns.Choices.Cast(pick(pick(n.choices).spells)) end end, unarmed = function() weapons[17] = nil end,
  settings = function() if not fight then S.Toggle() end end,
  travel = function() if not fight then Travel.Toggle() end end,
  fight = function() stays = fightSpell() fight = true S.Hide() Travel.Hide() B.EnterCombat() end,
  poor = function() local on = rnd(2) == 1 ns.Game.TooPoor = function() return on end end,
  form = function() local all = { 0 } for _, e in ipairs(ns.Class.extras or {}) do if e.form then all[#all + 1] = e.spells[1] end end local on = pick(all) ns.Game.InForm = function(id) if on > 0 then return id == on end end end,
  peace = function() fight = false B.LeaveCombat() end,
  lock = function() M.ToggleLock() end,
  drag = function() if not fight then M.cover:GetScript("OnDragStart")(M.cover) if rnd(2) == 1 then M.Stop() end end end,
  hover = hoverAll,
  target = function() local foe = rnd(2) == 1 ns.Game.IsFoe = function() return foe end ns.Game.IsFriend = function() return not foe end if ns.Dots.place then local w = ns.Dots.watch if w:IsEventRegistered("PLAYER_TARGET_CHANGED") then w:GetScript("OnEvent")(w, "PLAYER_TARGET_CHANGED") end end end,
  cast = function() local id = pick(spells) ns.CastTarget.Sent(pick({ "", "Anna", "Bo Smith", UnitName("player") })) ns.Given.Cast(id) ns.Announce.Cast(id) ns.Reminders.Cast(id) Q.Cast(id) ns.FightBuff.Cast(id) end,
  give2 = function() for _, n in ipairs(ns.Class.needs) do if n.leaves then ns.CastTarget.Sent(pick({ "", "Anna" })) ns.Given.Cast(pick(n.leaves.auras)) end end end,
  look = function() ns.Given.Look() end,
  band = function() local on = rnd(2) == 1 IsInGroup = function() return on end ns.Signals.Update() end,
  petcast = function() local on = pick({ 1, 2, 3 }) ns.Game.PetCasts = function() if on < 3 then return on == 1 end end ns.Signals.Update() end,
  trade = function() trading = not trading partner = pick({ 1, 7, 30, 60, 0, -1 }) end,
  totem = function() local slot = rnd(4) standing[slot] = not standing[slot] and { 136098, rnd(300) } or nil ns.TotemRow.Paint() end,
  totems = function() if R then local b = pick(R.Buttons) hover(b) secureClick(b, "RightButton") local t = pick(b.Menu.Tiles) if t:IsVisible() then secureClick(t, "LeftButton") end end end,
  learned = function() if not fight then ns.TotemRow.Refresh() end end,
  give = function() locked[pick(items)] = rnd(20) end,
}
if #spells == 0 then steps.learn, steps.forget, steps.aura = nil, nil, nil end -- a rogue's poison is no spell
local names = {} for name in pairs(steps) do names[#names + 1] = name end table.sort(names)
local say = ns.Print ns.Print = function() end
function best(list) local top for _, id in ipairs(list) do if known[id] then top = id end end return top end
-- In a fight the big button has only a buff that is cast there too, in the rank that was the best when the fight began.
function fightSpell() for _, n in ipairs(ns.Class.needs) do if n.lasts and not ns.DB.IsOff(n) and best(n.spells) then return best(n.spells) end end end
local wrong = 0
for i = 1, 600 do
  local name = pick(names)
  try(name, steps[name]) try("refresh", refresh)
  local spell = armed()
  if fight then if spell ~= stays then wrong = wrong + 1 end
  elseif spell then
    local right = false
    for _, need in ipairs(ns.Class.needs) do
      for _, part in ipairs(need.choices or { need }) do
        if tContains(part.spells or {}, spell) and known[spell] and (need.kind == "set" or best(part.spells) == spell) then right = true end
      end
    end
    if not right then wrong = wrong + 1 end
  end
  if fight and M.dragging then wrong = wrong + 1 end
end
trading, locked = false, {}
check("random play: errors", errors, 0)
check("random play: never the wrong spell", wrong, 0)
if fight then steps.peace() end

-- Every tip, locked and not, also in Edit Mode.
for _, locked in ipairs({ true, false }) do DB.ui.locked = locked try("tips, locked " .. tostring(locked), hoverAll) end
-- The commands say what they do.
DB.ui.locked = false SlashCmdList.PRESSPLAY("unlock") check("/pp unlock never locks", DB.ui.locked, false)
-- A collection of icons that only takes the icon, and does not stop us from moving it.
local map, bag = ns.MinimapIcon.button, CreateFrame("Frame", nil, UIParent)
map:SetParent(bag) map:ClearAllPoints() map:SetPoint("CENTER", bag) ns.MinimapIcon.Refresh()
check("a collected icon is left where it is", (select(2, map:GetPoint(1))), bag)
map:SetParent(Minimap) ns.MinimapIcon.Refresh()
ns.Print = say

-- The cost of a refresh when nothing has changed, which is what nearly all of them are.
for _, id in ipairs(spells) do known[id] = true end
bags, auras, riding, pet, weapons = {}, {}, false, false, { [16] = false, [17] = false } DB.class.off, DB.ui.hide = {}, {}
for _, look in ipairs({ "circle", "bar", "free" }) do
  DB.ui.look = look B.Dress() refresh()
  local calls = 0
  local secure = { B.action }
  for _, list in ipairs({ Q.list, Q.casts, Q.extras, K.list, R and R.Buttons or {} }) do for _, b in ipairs(list) do secure[#secure + 1] = b end end
  for _, b in ipairs(secure) do
    local real = b.SetAttribute
    b.SetAttribute = function(...) calls = calls + 1 return real(...) end
  end
  refresh()
  check(look .. ": nothing is set again", calls, 0)
  for _, b in ipairs(secure) do b.SetAttribute = nil end
  collectgarbage() collectgarbage("stop")
  local kb, t = collectgarbage("count"), debugprofilestop()
  for _ = 1, 200 do refresh() end
  local ms = (debugprofilestop() - t) / 200
  note = (note or "") .. ("| %s: %.3f ms, %.2f KB "):format(look, ms, (collectgarbage("count") - kb) / 200)
  collectgarbage("restart")
  check(look .. ": a refresh is quick", ms < 1, true)
end
-- Nothing may pile up.
collectgarbage() collectgarbage()
local before = collectgarbage("count")
for _ = 1, 1000 do refresh() end
collectgarbage() collectgarbage()
check("no memory is lost", collectgarbage("count") - before < 20, true)
report()

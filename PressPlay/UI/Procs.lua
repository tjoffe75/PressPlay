local _, ns = ...

-- A round icon that lights up while the player has a proc, with the time left and how many there are. The
-- icon is the spell to press, and the words are the name of the proc. A class names its procs:
--   procs = { { key, name, icon, .. }, .. }   name of the proc, icon of the spell to press, and then:
--     press    optional: the ranks of that spell, for its own icon
--     auras    the buffs that are the proc
--     longest  in place of auras for a harmful effect the player has on itself, which the game does not let
--              us look for by its number: the longest it can last. Only for a class with no other such effect
--     talent   what gives the proc. Without it in the player's own tree, the proc is not shown
--     group    optional: the group it is in from the start, when that is not the first
--     stacks   optional, true when there can be more than one
--     timeless optional, true when it stays until it is used
--     counts   optional, for one with stacks that we can count in a fight. With it the player picks at how many the sound
--              comes. most = how many there can be, and one of these:
--              spells, within   there is one more for each cast of these, all gone so many seconds after the first one
--              faster, beside, part   each of them takes this part off the time it takes to cast the spell "faster",
--                and not off that of "beside". So what makes all spells faster does not count
-- The game shows and hides them (see UI/AuraWatch.lua), so nothing of ours runs in a fight. Where it stands and how it
-- is drawn is in UI/Alerts.lua.
local Procs = { sounds = {}, containers = {}, looks = {} } -- by group
ns.Procs = Procs
local DB, AuraWatch, Alerts = ns.DB, ns.AuraWatch, ns.Alerts

local function procs() return ns.Class.procs or {} end
function Procs.SoundFile(name) return "Interface\\AddOns\\PressPlay\\Media\\" .. name .. ".mp3" end

-- How the game is to write a number: nothing below the first step, and then in this format. Without it the game writes
-- the time in whole seconds, and how many there are from two and up.
local function written(step, format)
  local make = C_StringUtil and C_StringUtil.CreateNumericRuleFormatter
  if not make then return end
  local f = make()
  f:SetBreakpoints({ { threshold = 0, format = "" }, { threshold = step, step = step, format = format } })
  return f
end

-- Each group has a row of the game of its own, made when the group gets its first proc. So is the place of each proc in it.
local function build(group, i)
  local c, proc = Procs.containers[group], procs()[i]
  if not c then
    c = AuraWatch.Row(Alerts.root, "player")
    Procs.containers[group], Procs.looks[group] = c, {}
  end
  local filter = proc.longest and "HARMFUL|PLAYER" or "HELPFUL"
  AuraWatch.AddToRow(c, proc.key, filter, { spells = proc.auras, longest = proc.longest }, i, function(b)
    local f = Alerts.Dress(b, b, proc, group)
    b:SetDurationText(f.Time, { textFormatter = written(0.1, "%.1f") })
    if proc.stacks then b:SetApplicationCount(f.Count, { formatter = written(1, "%.0f") }) end
    Procs.looks[group][i] = f
  end)
end

-- Tells the game which of them to show, and how much room each takes.
local function choose(group)
  local c, axis = Procs.containers[group], AnchorUtil.FlowLayoutAxis
  c:SetEnabled(Alerts.Any(procs(), group))
  c:SetFlowLayoutAxis(DB.class.columns[group] and axis.Vertical or axis.Horizontal)
  for i, f in pairs(Procs.looks[group]) do
    local proc = procs()[i]
    local wide, high = Alerts.Room(proc, group)
    Alerts.Fit(f, proc, group)
    local scale = f:GetScale()
    f:SetPoint("CENTER", f:GetParent(), "TOPLEFT", wide / 2 / scale, -high / 2 / scale)
    c:SetAuraGroupLayout(proc.key, { layoutIndex = i, elementWidth = wide, elementHeight = high })
    c:SetAuraGroupEnabled(proc.key, Alerts.IsOn(proc, group))
  end
end

-- Tells the game which sounds to play, when that has changed. If it says no, it is asked again the next time.
local function setSounds()
  for _, proc in ipairs(procs()) do
    local p, now = DB.Proc(proc.key), Procs.sounds[proc.key] or { handles = {} }
    local sound = Alerts.IsOn(proc) and proc.auras and not proc.counts and p.sound or nil
    if sound ~= now.sound and AuraWatch.Silence(now.handles) then
      now.sound = nil
      if sound then
        local done
        now.handles, done = AuraWatch.Sound(proc.auras, Procs.SoundFile(sound), proc.stacks)
        now.sound = done and sound or nil
      end
    end
    Procs.sounds[proc.key] = now
  end
end

-- The game plays no sound at a certain number, and hides the number in combat. So we count: the casts, or how much
-- faster a spell has become.
local counted = {}

-- There are number of them now, and there were before.
local function sound(proc, before, number)
  local p = DB.Proc(proc.key)
  local at = p.at or proc.counts.most
  if before < at and number >= at and p.sound and Alerts.IsOn(proc) then
    PlaySoundFile(Procs.SoundFile(p.sound), "Master")
  end
end

-- After a cast of the player, also in combat.
function Procs.Cast(spell)
  if ns.Game.IsSecret(spell) then return end
  for _, proc in ipairs(procs()) do
    local counts = proc.counts
    if counts and counts.spells and tContains(counts.spells, spell) then
      local now, c = GetTime(), counted[proc.key]
      if not c or now >= c.ends then c = { number = 0, ends = now + counts.within } end
      counted[proc.key] = c
      c.number = c.number + 1 -- more casts than the most are not the most once more
      sound(proc, c.number - 1, c.number)
    end
  end
end

-- How many there are, from how long the cast takes now as a part of how long it takes without any. Two of a quarter
-- each may be a half off, or a quarter and then a quarter of the rest: the number that comes closest to either.
local function stacks(now, part, most)
  local best, number = math.huge, 0
  for n = 0, most do
    local off = math.min(math.abs(now - (1 - n * part)), math.abs(now - (1 - part) ^ n))
    if off < best then best, number = off, n end
  end
  return number
end

local function measure(proc)
  local counts, Game = proc.counts, ns.Game
  local fast, beside = Game.CastTime(counts.faster), Game.CastTime(counts.beside)
  if not fast or not beside or fast == 0 or beside == 0 then return end -- something else makes the next one instant
  local c = counted[proc.key] or { number = 0 }
  counted[proc.key] = c
  if not ns.Combat.Locked() and not Game.HasAura(proc.auras[1]) then c.without = fast / beside end
  if not c.without then return end
  local number = stacks(fast / beside / c.without, counts.part, counts.most)
  sound(proc, c.number, number)
  c.number = number
end

local function measured(proc) return proc.counts and proc.counts.faster and DB.Proc(proc.key).sound and Alerts.IsOn(proc) end

-- After a change of the player's buffs, also in combat. The time to cast follows a moment later, and many changes
-- come together, so it looks once after them.
local waiting = false
function Procs.Auras()
  if waiting then return end
  for _, proc in ipairs(procs()) do
    if measured(proc) then
      waiting = true
      C_Timer.After(0.1, function()
        waiting = false
        for _, one in ipairs(procs()) do if measured(one) then measure(one) end end
      end)
      return
    end
  end
end

-- Called by Alerts.Refresh, outside combat only.
function Procs.Refresh()
  if #procs() == 0 then return end
  for group = 1, DB.GROUPS do
    for i, proc in ipairs(procs()) do
      if Alerts.IsOn(proc, group) and not (Procs.looks[group] and Procs.looks[group][i]) then
        xpcall(build, geterrorhandler(), group, i) -- the button works without it
      end
    end
    if Procs.containers[group] then choose(group) end
  end
  setSounds()
  Procs.Auras()
end

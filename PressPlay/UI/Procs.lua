local _, ns = ...

-- A round icon that lights up while the player has a proc, with the time left and how many there are. The
-- icon is the spell to press, and the words are the name of the proc. A class names its procs:
--   procs = { { key, name, icon, .. }, .. }   name of the proc, icon of the spell to press, and then:
--     press    optional: the ranks of that spell, for its own icon
--     auras    the buffs that are the proc
--     longest  in place of auras for a harmful effect the player has on itself, which the game does not let
--              us look for by its number: the longest it can last. Only for a class with no other such effect
--     talent   what gives the proc. Without it in the player's own tree, the proc is not shown
--     stacks   optional, true when there can be more than one
--     timeless optional, true when it stays until it is used
--     counts   optional, when there is one more for each cast of the player: { spells, most, within }. within: the
--              seconds from the first one until all are gone. With it the player picks at how many the sound comes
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

-- Each group has a frame of the game of its own, made when the group gets its first proc.
local function build(group)
  local c, looks = AuraWatch.Container(Alerts.root, "player"), {}
  Procs.containers[group], Procs.looks[group] = c, looks
  local time, count = written(0.1, "%.1f"), written(1, "%.0f")
  for i, proc in ipairs(procs()) do
    local filter = proc.longest and "HARMFUL|PLAYER" or "HELPFUL"
    AuraWatch.Add(c, proc.key, filter, { spells = proc.auras, longest = proc.longest }, function(b)
      local f = Alerts.Dress(b, proc, group)
      b:SetDurationText(f.Time, { textFormatter = time })
      if proc.stacks then b:SetApplicationCount(f.Count, { formatter = count }) end
      looks[i] = f
    end)
  end
end

-- Tells the game which of them to show.
local function choose(group)
  local c, looks = Procs.containers[group], Procs.looks[group]
  c:SetEnabled(Alerts.Any(procs(), group))
  for i, proc in ipairs(procs()) do
    if looks[i] then Alerts.Fit(looks[i], proc) end
    c:SetAuraSlotEnabled(proc.key, Alerts.IsOn(proc, group))
  end
end

-- Tells the game which sounds to play, when that has changed. If it says no, it is asked again the next time.
local function setSounds()
  for _, proc in ipairs(procs()) do
    local p, now = DB.Proc(proc.key), Procs.sounds[proc.key] or { handles = {} }
    local sound = Alerts.IsOn(proc) and proc.auras and p.sound or nil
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

-- The game plays no sound at a certain number, and hides the number in combat. So the casts are counted.
local counted = {}

-- After a cast of the player, also in combat.
function Procs.Cast(spell)
  if ns.Needs.IsSecret(spell) then return end
  for _, proc in ipairs(procs()) do
    local counts = proc.counts
    if counts and tContains(counts.spells, spell) then
      local now, c, p = GetTime(), counted[proc.key], DB.Proc(proc.key)
      if not c or now >= c.ends then c = { number = 0, ends = now + counts.within } end
      counted[proc.key] = c
      c.number = c.number + 1 -- more casts than the most are not the most once more
      if c.number == (p.at or counts.most) and p.sound and Alerts.IsOn(proc) then
        PlaySoundFile(Procs.SoundFile(p.sound), "Master")
      end
    end
  end
end

-- Called by Alerts.Refresh, outside combat only.
function Procs.Refresh()
  if #procs() == 0 then return end
  for group = 1, DB.GROUPS do
    if not Procs.containers[group] and Alerts.Any(procs(), group) then
      xpcall(build, geterrorhandler(), group) -- the button works without it
    end
    if Procs.containers[group] then choose(group) end
  end
  setSounds()
end

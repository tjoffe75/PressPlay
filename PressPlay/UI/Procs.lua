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
--     counts   optional, for one with stacks that we can count in a fight, see Core/ProcCount.lua. With it the player picks at
--              how many the sound comes
-- The game shows and hides them (see UI/AuraWatch.lua), so nothing of ours runs in a fight. Where it stands and how it
-- is drawn is in UI/Alerts.lua.
local Procs = { sounds = {}, containers = {}, looks = {} } -- by group
ns.Procs = Procs
local DB, AuraWatch, Alerts, ProcCount = ns.DB, ns.AuraWatch, ns.Alerts, ns.ProcCount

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

-- The game plays no sound at a certain number, so we do when Core/ProcCount.lua says it is reached.
local function sound(proc)
  local file = DB.Proc(proc.key).sound
  if file and Alerts.IsOn(proc) then PlaySoundFile(Procs.SoundFile(file), "Master") end
end

-- After a cast of the player, also in combat.
function Procs.Cast(spell)
  for _, proc in ipairs(procs()) do
    if ProcCount.Cast(proc, spell) then sound(proc) end
  end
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
        for _, one in ipairs(procs()) do if measured(one) and ProcCount.Measure(one) then sound(one) end end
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

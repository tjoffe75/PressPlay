local _, ns = ...

-- Reminds of a shield: an icon that lights up when the player has none and can cast it. A class names them:
--   reminders = { { key, name, icon, spells }, .. }   spells: its ranks, weakest first. No proc has the same key
-- While the shield is up, UI/ShieldGauge.lua shows how much is left of it. It also knows how to see that there is none,
-- which the game does not tell in combat. The game counts all shields together, so one from another player also counts.
local Reminders = {}
ns.Reminders = Reminders
local Needs, DB, Alerts, ShieldGauge = ns.Needs, ns.DB, ns.Alerts, ns.ShieldGauge

local ROOM = 320 -- more than the largest icon, in the largest group, with its light and words

local looks, timers, watch = {}, {}, nil -- looks: of each item, by group
local function reminders() return ns.Class.reminders or {} end

local function build(item, group)
  local at = Alerts.End(item, group)
  local gate = ShieldGauge.Gate(at, ROOM, true)
  gate.Look = Alerts.Dress(gate.Inside, at, item, group)
  return gate
end

-- When the spell can be cast again the game does not always say so, and then a timer looks.
local function isReady(item)
  local left = Needs.api.Cooling(Needs.Best(item.spells))
  local timer = timers[item.key]
  if timer and not left then
    timer:Cancel()
    timers[item.key] = nil
  elseif left and not timer then
    timers[item.key] = C_Timer.NewTimer(left + 0.1, function()
      timers[item.key] = nil
      Reminders.Update()
    end)
  end
  return not left
end

-- Also in combat: none of this is a button.
function Reminders.Update()
  local shield = Needs.api.Shield()
  local told = Needs.IsSecret(shield) or shield ~= nil
  for _, item in ipairs(reminders()) do
    if looks[item.key] then
      local now = ns.Button.fighting or DB.Proc(item.key).always and not ns.Settings.IsOpen()
      local shown = Alerts.IsOn(item) and now
      local ready = shown and isReady(item)
      for group, gate in pairs(looks[item.key]) do
        gate:SetShown(ready and Alerts.Active(item, group))
        if told then gate.Gauge:SetValue(shield) end
      end
      ShieldGauge.Show(item, shown and told, shield)
    end
  end
end

-- Called by Alerts.Refresh. Nothing is listened to when there is nothing to remind of.
function Reminders.Refresh()
  local any = false
  for _, item in ipairs(reminders()) do
    if Alerts.IsOn(item) then
      any = true
      local mine = looks[item.key] or {}
      looks[item.key] = mine
      for group = 1, DB.GROUPS do
        if Alerts.IsOn(item, group) then mine[group] = mine[group] or build(item, group) end
        if mine[group] then Alerts.Fit(mine[group].Look, item, group) end
      end
    end
  end
  ShieldGauge.Refresh(reminders())
  if any and not watch then
    watch = CreateFrame("Frame")
    watch:SetScript("OnEvent", function(_, event)
      if event == "UNIT_ABSORB_AMOUNT_CHANGED" then ShieldGauge.Changed() end
      Reminders.Update()
    end)
  end
  if not watch then return end
  watch:UnregisterAllEvents()
  if any then
    ShieldGauge.Changed() -- one that is up already
    watch:RegisterUnitEvent("UNIT_ABSORB_AMOUNT_CHANGED", "player")
    watch:RegisterEvent("SPELL_UPDATE_COOLDOWN")
  else
    ShieldGauge.Forget()
  end
end

-- After a cast of the player.
function Reminders.Cast(spell)
  if not watch then return end
  for _, item in ipairs(reminders()) do ShieldGauge.Cast(item, spell) end
  Reminders.Update()
end

function Reminders.Look(item, group) return looks[item.key] and looks[item.key][group] end

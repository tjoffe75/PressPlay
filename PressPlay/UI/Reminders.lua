local _, ns = ...

-- Reminds of a shield: an icon that lights up when the player has none and can cast it. A class names them:
--   reminders = { { key, name, icon, spells }, .. }   spells: its ranks, weakest first. No proc has the same key
--     after   optional, { aura, seconds }: what the shield leaves on the one who got it, and how long that
--             stops a new one
--     talent  optional: what the player must know, when that is not the spells themselves, such as those of a pet
--     byPet   optional, true when the pet casts it
--     quiet   optional, true for one that is not always wanted: only how much is left is shown, never that it is missing
-- While the shield is up, UI/ShieldGauge.lua shows how much is left of it. It also knows how to see that there is none,
-- which the game does not tell in combat. The game counts all shields together, so one from another player also counts.
local Reminders = { watch = nil } -- watch: the frame that listens
ns.Reminders = Reminders
local Needs, DB, Alerts, ShieldGauge, CastTarget = ns.Needs, ns.DB, ns.Alerts, ns.ShieldGauge, ns.CastTarget

local ROOM = 320 -- more than the largest icon, in the largest group, with its light and words

local looks = {} -- of each item, by group
local stopped, late = {}, {} -- until when each item can not be had again
local LATE = 1 -- seconds after a cast in which the game may not tell yet what it left
local function reminders() return ns.Class.reminders or {} end

local function build(item, group)
  local at = Alerts.End(item, group)
  local gate = ShieldGauge.Gate(at, ROOM, true)
  gate.Look = Alerts.Dress(gate.Inside, at, item, group)
  return gate
end

-- How long the last shield stops a new one, or nil. In combat the game hides it, and then it is counted from the
-- player's own cast. So one that another player gave in the fight is not known.
local function stops(item)
  if not item.after then return end
  local key, now = item.key, GetTime()
  if not ns.Game.AurasHidden() then
    local ends = ns.Game.AuraEnds(item.after.aura)
    if ends or now > (late[key] or 0) then stopped[key] = ends end
  end
  return stopped[key] and stopped[key] > now and stopped[key] - now or nil
end

-- When the spell can be cast again the game does not always say so, and then a timer looks.
local function isReady(item)
  if item.quiet then return false end
  local left, stop = ns.Game.Cooling(Needs.Best(item.spells)), stops(item)
  left = stop and math.max(stop, left or 0) or left
  ns.Later.Look(item, left, Reminders.Update)
  return not left
end

-- Also in combat: none of this is a button.
function Reminders.Update()
  local shield = ns.Game.Shield()
  local told = ns.Game.IsSecret(shield) or shield ~= nil
  for _, item in ipairs(reminders()) do
    if looks[item.key] then
      local now = ns.BigButton.fighting or DB.Proc(item.key).always and not ns.Settings.IsOpen()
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

-- What the game is to tell, when there is something to remind of.
local function listen(any)
  local watch = Reminders.watch
  watch:UnregisterAllEvents()
  if not any then return end
  watch:RegisterUnitEvent("UNIT_ABSORB_AMOUNT_CHANGED", "player")
  watch:RegisterEvent("SPELL_UPDATE_COOLDOWN")
  for _, item in ipairs(reminders()) do
    if item.byPet then watch:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "pet") end
  end
end

-- One for each group it is in.
local function makeEach(item)
  local mine = looks[item.key] or {}
  looks[item.key] = mine
  for group = 1, DB.GROUPS do
    if Alerts.IsOn(item, group) and not item.quiet then mine[group] = mine[group] or build(item, group) end
    if mine[group] then Alerts.Fit(mine[group].Look, item, group) end
  end
end

-- Called by Alerts.Refresh. Nothing is listened to when there is nothing to remind of.
function Reminders.Refresh()
  local any = false
  for _, item in ipairs(reminders()) do
    if Alerts.IsOn(item) then
      any = true
      makeEach(item)
    end
  end
  ShieldGauge.Refresh(reminders())
  if any and not Reminders.watch then
    Reminders.watch = CreateFrame("Frame")
    Reminders.watch:SetScript("OnEvent", function(_, event, _, ...)
      if event == "UNIT_SPELLCAST_SUCCEEDED" then return Reminders.Cast(select(2, ...)) end -- of the pet
      if event == "UNIT_ABSORB_AMOUNT_CHANGED" then ShieldGauge.Changed() end
      Reminders.Update()
    end)
  end
  if not Reminders.watch then return end
  listen(any)
  if any then ShieldGauge.Changed() else ShieldGauge.Forget() end -- one may be up already
end

-- After a cast of the player, or of the pet.
function Reminders.Cast(spell)
  if not Reminders.watch then return end
  for _, item in ipairs(reminders()) do
    ShieldGauge.Cast(item, spell)
    if item.after and not ns.Game.IsSecret(spell) and tContains(item.spells, spell) and CastTarget.AtMe() then
      stopped[item.key], late[item.key] = GetTime() + item.after.seconds, GetTime() + LATE
    end
  end
  Reminders.Update()
end

function Reminders.Look(item, group) return looks[item.key] and looks[item.key][group] end

local _, ns = ...

-- The icons we light ourselves, for as long as the game answers yes to a question. A class names them in two lists:
--   warnings = { { key, name, icon, spells, talent, worn, ends }, .. }   what should not be so
--     without worn: the pet casts one of spells by itself, such as drawing the enemies to it, and the player is in a group
--     with worn: the player has one of spells on in a fight, such as what is only good for running. ends = the spells that
--       take it away again, for the game hides in a fight what the player has on
--     talent: what the player must know, when that is not the spells themselves, such as the one that calls the pet
--   openings = { { key, name, icon, press }, .. }   a spell that can only be cast for a moment, such as after a dodge: it is
--     lit while it can. press = its ranks
-- No other alert has the same key. Where each stands and how it is drawn is in UI/Alerts.lua.
local Signals = { watch = nil } -- watch: the frame that listens
ns.Signals = Signals
local DB, Alerts, Game = ns.DB, ns.Alerts, ns.Game

local looks, last, lit = {}, {}, {} -- looks: of each item, by group. last: what the game said before it hid it

local function each() return ipairs(Alerts.Signals()) end

-- Each sort: the question, and the events after which it is asked again.
local pet = { events = { "PET_BAR_UPDATE", "GROUP_ROSTER_UPDATE" } }
function pet.Ask(item)
  local now = Game.PetCasts(item.spells)
  if now ~= nil then last[item.key] = now end
  return last[item.key] and IsInGroup()
end

local worn = { events = { "UNIT_AURA" } }
function worn.Ask(item)
  if not Game.AurasHidden() then
    last[item.key] = false
    for _, id in ipairs(item.spells) do
      if Game.HasAura(id) then last[item.key] = true end
    end
  end
  return last[item.key] and ns.BigButton.fighting
end

local opening = { events = { "SPELL_UPDATE_USABLE", "SPELL_UPDATE_COOLDOWN" } }
function opening.Ask(item)
  local spell = ns.Needs.Best(item.press)
  return spell and Game.Open((Game.Usable(spell))) == true and not Game.Cooling(spell)
end

local function sortOf(item) return Alerts.IsOpening(item) and opening or item.worn and worn or pet end

-- Also in combat: none of this is a button.
function Signals.Update()
  for _, item in each() do
    if looks[item.key] then
      local on = sortOf(item).Ask(item) and Alerts.IsOn(item) and not ns.Settings.IsOpen() or false
      for group, f in pairs(looks[item.key]) do f:SetShown(on and Alerts.Active(item, group)) end
      local sound = DB.Proc(item.key).sound
      if on and not lit[item.key] and sound then PlaySoundFile(ns.Procs.SoundFile(sound), "Master") end
      lit[item.key] = on
    end
  end
end

-- After a cast of the player.
function Signals.Cast(spell)
  if not Signals.watch or Game.IsSecret(spell) then return end
  for _, item in each() do
    if item.worn and tContains(item.spells, spell) then
      last[item.key] = true
    elseif item.worn and tContains(item.ends, spell) then
      last[item.key] = false
    end
  end
  Signals.Update()
end

-- Only to what something that is on needs.
local function listen(sorts)
  if next(sorts) and not Signals.watch then
    Signals.watch = CreateFrame("Frame")
    Signals.watch:SetScript("OnEvent", Signals.Update)
  end
  if not Signals.watch then return end
  Signals.watch:UnregisterAllEvents()
  for sort in pairs(sorts) do
    for _, event in ipairs(sort.events) do
      if event:find("^UNIT_") then
        Signals.watch:RegisterUnitEvent(event, "player")
      else
        Signals.watch:RegisterEvent(event)
      end
    end
  end
end

-- Called by Alerts.Refresh, outside combat only.
function Signals.Refresh()
  local sorts = {}
  for _, item in each() do
    for group = 1, DB.GROUPS do
      local mine = looks[item.key] or {}
      if Alerts.IsOn(item, group) then
        sorts[sortOf(item)], looks[item.key] = true, mine
        local at = Alerts.End(item, group)
        mine[group] = mine[group] or Alerts.Dress(at, at, item, group)
      end
      if mine[group] then Alerts.Fit(mine[group], item, group) end
    end
  end
  listen(sorts)
  Signals.Update()
end

function Signals.Look(item, group) return looks[item.key] and looks[item.key][group] end

local _, ns = ...

local frame = CreateFrame("Frame")
local on = {}

-- Several events often come together. One refresh in the next frame is enough.
local waiting = false
local function soon()
  if waiting then return end
  waiting = true
  C_Timer.After(0, function()
    waiting = false
    ns.BigButton.Refresh()
    ns.Classes.Tell("Refresh")
    if ns.Settings.IsOpen() then ns.Settings.Refresh() end
  end)
end

-- In combat the buttons are locked and only show what is in the bags, so buffs are not looked at then.
-- They change all the time in a fight.
function on.UNIT_AURA()
  ns.Procs.Auras()
  if not ns.Combat.fighting then soon() end
end
on.BAG_UPDATE_DELAYED = soon
-- What is learned in a fight waits until it is over.
local learned = false
function on.SPELLS_CHANGED()
  learned = ns.Combat.Locked()
  if not learned and ns.BigButton.look then
    ns.Holds.Refresh()
    ns.Dots.Refresh()
    ns.Alerts.Refresh()
    ns.TotemRow.Refresh()
  end
  soon()
end
on.PLAYER_ENTERING_WORLD = soon

function on.PLAYER_REGEN_DISABLED()
  ns.Classes.Tell("Hide")
  ns.Settings.Hide()
  ns.BigButton.EnterCombat()
end
function on.PLAYER_REGEN_ENABLED()
  ns.BigButton.LeaveCombat()
  if learned then on.SPELLS_CHANGED() end
end

function on.UNIT_SPELLCAST_START(_, _, spell)
  if not ns.Game.IsSecret(spell) then ns.Classes.Tell("CastStart", spell) end
end

function on.UNIT_SPELLCAST_SUCCEEDED(_, _, spell)
  ns.Holds.Cast(spell)
  ns.GroupBuffs.Cast(spell)
  ns.Choices.Cast(spell)
  ns.Reminders.Cast(spell)
  ns.Procs.Cast(spell)
  ns.Given.Cast(spell)
  ns.Announce.Cast(spell)
  ns.SmallButtons.Cast(spell)
  ns.Signals.Cast(spell)
  ns.FightBuff.Cast(spell)
end

-- Events about a unit are only asked for when it is the player.
local function listen(event)
  if event:find("^UNIT_") then frame:RegisterUnitEvent(event, "player") else frame:RegisterEvent(event) end
end

-- What is locked in the bags only matters while something is handed over.
local function followTrade()
  function on.TRADE_SHOW()
    frame:RegisterEvent("ITEM_LOCK_CHANGED")
    soon()
  end
  function on.TRADE_CLOSED()
    frame:UnregisterEvent("ITEM_LOCK_CHANGED")
    soon()
  end
end

-- The buffs of the others, for a class that has any to give.
local function followGroup()
  local function look()
    ns.GroupBuffs.Watch(soon)
    soon()
  end
  function on.GROUP_ROSTER_UPDATE()
    ns.GroupBuffs.Forget()
    look()
  end
  on.PLAYER_ENTERING_WORLD = look
  function on.UNIT_SPELLCAST_FAILED(_, _, spell)
    if ns.GroupBuffs.Failed(spell) then soon() end
  end
end

-- One more thing to do at an event.
local function also(event, fn)
  local first = on[event]
  on[event] = first and function(...)
    first(...)
    fn(...)
  end or fn
end

-- What the player has given to one of them, such as a soul stored.
local function followGiven()
  for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "PLAYER_REGEN_ENABLED" }) do
    also(event, ns.Given.Look)
  end
end

-- What only some classes have.
local function followMore()
  if ns.Counter.Follows() then on.UNIT_INVENTORY_CHANGED = soon end
  if ns.Totems.Any() then
    on.PLAYER_TOTEM_UPDATE = ns.TotemRow.Paint
    also("PLAYER_ENTERING_WORLD", ns.TotemRow.Paint)
  end
  if ns.Forms.Any() then on.UPDATE_SHAPESHIFT_FORM = soon end
  if ns.Needs.Any("power") then
    function on.SPELL_UPDATE_USABLE()
      if not ns.Combat.fighting then soon() end
    end
  end
  if ns.Needs.Any("levels") then followTrade() end
  if ns.Needs.Any("onOthers") then followGroup() end
  if ns.Needs.Any("leaves") then followGiven() end
  if ns.CastTarget.Wanted() then function on.UNIT_SPELLCAST_SENT(_, name) ns.CastTarget.Sent(name) end end
end

local function start()
  local _, class = UnitClass("player")
  local ready = ns.Classes.Use(class)
  ns.DB.Load()
  ns.OptionsPage.Register()
  if not ready then
    ns.ComingSoon.FirstTime()
    return
  end
  for _, need in ipairs(ns.Class.needs) do
    for _, event in ipairs(ns.Needs.kinds[need.kind].events or {}) do on[event] = on[event] or soon end
  end
  followMore()
  for event in pairs(on) do listen(event) end
  on.ITEM_LOCK_CHANGED = soon
  ns.Style.UseTheme(ns.DB.ui.theme)
  ns.MinimapIcon.Refresh()
  if ns.Combat.Locked() then ns.Combat.fighting = true else ns.BigButton.Dress() end
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, ...)
  if event ~= "PLAYER_LOGIN" then return on[event](...) end
  start()
  C_Timer.After(0, ns.Command.Choose) -- others add theirs at the same event
end)

function _G.PressPlay_OnCompartmentClick()
  if ns.Class then ns.Settings.Toggle() else ns.ComingSoon.Toggle() end
end

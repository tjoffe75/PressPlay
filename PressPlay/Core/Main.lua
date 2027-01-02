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
    ns.Button.Refresh()
    ns.Classes.Tell("Refresh")
    if ns.Settings.IsOpen() then ns.Settings.Refresh() end
  end)
end

-- In combat the buttons are locked and only show what is in the bags, so buffs are not looked at then.
-- They change all the time in a fight.
function on.UNIT_AURA()
  ns.Procs.Auras()
  if not ns.Button.fighting then soon() end
end
on.BAG_UPDATE_DELAYED = soon
function on.SPELLS_CHANGED()
  if not ns.Combat.Locked() and ns.Button.look then
    ns.Holds.Refresh()
    ns.Dots.Refresh()
    ns.Alerts.Refresh()
  end
  soon()
end
on.PLAYER_ENTERING_WORLD = soon

function on.PLAYER_REGEN_DISABLED()
  ns.Classes.Tell("Hide")
  ns.Settings.Hide()
  ns.Button.EnterCombat()
end
function on.PLAYER_REGEN_ENABLED() ns.Button.LeaveCombat() end

function on.UNIT_SPELLCAST_START(_, _, spell)
  if not ns.Needs.IsSecret(spell) then ns.Classes.Tell("CastStart", spell) end
end

function on.UNIT_SPELLCAST_SUCCEEDED(_, _, spell)
  ns.Holds.Cast(spell)
  ns.Group.Cast(spell)
  ns.Choices.Cast(spell)
  ns.Reminders.Cast(spell)
  ns.Procs.Cast(spell)
  ns.Given.Cast(spell)
  ns.Announce.Cast(spell)
  ns.SmallButtons.Cast(spell)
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
    ns.Group.Watch(soon)
    soon()
  end
  function on.GROUP_ROSTER_UPDATE()
    ns.Group.Forget()
    look()
  end
  on.PLAYER_ENTERING_WORLD = look
  function on.UNIT_SPELLCAST_FAILED(_, _, spell)
    if ns.Group.Failed(spell) then soon() end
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

local function start()
  local _, class = UnitClass("player")
  local ready = ns.Classes.Use(class)
  ns.DB.Load()
  ns.Menu.Register()
  if not ready then
    ns.ComingSoon.FirstTime()
    return
  end
  for _, need in ipairs(ns.Class.needs) do
    for _, event in ipairs(ns.Needs.kinds[need.kind].events or {}) do on[event] = on[event] or soon end
  end
  if ns.Needs.Any("levels") then followTrade() end
  if ns.Needs.Any("onOthers") then followGroup() end
  if ns.Needs.Any("leaves") then followGiven() end
  if ns.Aimed.Wanted() then function on.UNIT_SPELLCAST_SENT(_, name) ns.Aimed.Sent(name) end end
  for event in pairs(on) do listen(event) end
  on.ITEM_LOCK_CHANGED = soon
  ns.Style.UseTheme(ns.DB.ui.theme)
  ns.MinimapIcon.Refresh()
  if ns.Combat.Locked() then ns.Button.fighting = true else ns.Button.Dress() end
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, ...)
  if event == "PLAYER_LOGIN" then start() else on[event](...) end
end)

function _G.PressPlay_OnCompartmentClick()
  if ns.Class then ns.Settings.Toggle() else ns.ComingSoon.Toggle() end
end

_G.SLASH_PRESSPLAY1, _G.SLASH_PRESSPLAY2 = "/pressplay", "/pp"
SlashCmdList.PRESSPLAY = function(text)
  local word, side = (text or ""):lower():match("%a*"), ns.Classes.side
  if ns.Class and word == "lock" then
    ns.Move.ToggleLock()
  elseif ns.Class and word == "unlock" then
    ns.Move.SetLocked(false)
  elseif side and word == side.button.key then
    side.Toggle()
  else
    _G.PressPlay_OnCompartmentClick()
  end
end

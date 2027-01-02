local _, ns = ...

-- Who the last cast of the player is for. The game tells that only when the cast begins.
local Aimed = {}
ns.Aimed = Aimed

local target

-- Has the class any use for it?
function Aimed.Wanted()
  for _, item in ipairs(ns.Class.reminders or {}) do
    if item.after then return true end
  end
  return ns.Class.announce ~= nil or ns.Needs.Any("leaves")
end

-- A cast is on its way to somebody.
function Aimed.Sent(name) target = ns.Needs.Open(name) end

-- The name, or nil when the game does not tell or there is none.
function Aimed.Name() return target ~= "" and target or nil end

-- Is it the same player? The long name may have a surname or a realm after it.
function Aimed.Same(long, short)
  return long == short or long:sub(1, #short) == short and long:sub(#short + 1, #short + 1):find("[ %-]") ~= nil
end

-- Without a name it is for the player.
function Aimed.AtMe()
  local name = Aimed.Name()
  return name == nil or Aimed.Same(name, (UnitName("player")))
end

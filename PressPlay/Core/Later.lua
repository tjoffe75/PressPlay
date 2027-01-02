local _, ns = ...

-- Looking at something again when some time has passed, such as a spell that cannot be cast yet. Each thing has one timer
-- at most, and none while there is nothing to wait for.
local Later = {}
ns.Later = Later

local timers = {}

-- left: in how many seconds look() is to be called, or nil when there is nothing to wait for. key: anything of its own.
-- While one waits already, it keeps its time.
function Later.Look(key, left, look)
  local timer = timers[key]
  if timer and not left then
    timer:Cancel()
    timers[key] = nil
  elseif left and not timer then
    timers[key] = C_Timer.NewTimer(left + 0.1, function()
      timers[key] = nil
      look()
    end)
  end
end

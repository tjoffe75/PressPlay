local _, ns = ...

-- What the player can type: /pressplay, and a short one. Another addon may already have /pp. Then it is the next one in
-- the list, and nothing is taken from anybody.
--   Command.short   the one to show in help texts. With all the short ones taken it is the long one
local Command = {}
ns.Command = Command
local OURS, LONG, SHORT = "PRESSPLAY", "/pressplay", { "/pp", "/ppl", "/prp" }
Command.short = SHORT[1]

-- The game reads the commands from a list, and may move those it has read to a list of its own.
local function isTaken(word)
  local read = _G.hash_SlashCmdList
  local owner = read and read[word:upper()]
  if owner and owner ~= Command.Do then return true end
  for key in pairs(SlashCmdList) do
    local i = 1
    while key ~= OURS and _G["SLASH_" .. key .. i] do
      if _G["SLASH_" .. key .. i]:lower() == word then return true end
      i = i + 1
    end
  end
  return false
end

function Command.Do(text)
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

-- Called when all addons are there.
function Command.Choose()
  local free
  for _, word in ipairs(SHORT) do
    if not free and not isTaken(word) then free = word end
  end
  Command.short = free or LONG
  _G.SLASH_PRESSPLAY1, _G.SLASH_PRESSPLAY2 = LONG, free
  SlashCmdList[OURS] = Command.Do
end

local _, ns = ...

-- In combat the game tells no addon which buffs there are. But it has a frame of its own for this, the aura
-- container: it is told which spells to look for on which unit, and then the game itself shows what we put in
-- it, counts it down, and takes it away when the spell is gone. So what is shown is never a guess. Such a
-- frame can only be made and changed outside combat.
local AuraWatch = {}
ns.AuraWatch = AuraWatch

function AuraWatch.Container(parent, unit)
  C_AddOns.LoadAddOn("Blizzard_AuraContainer")
  local c = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")
  c:SetUnit(unit)
  return c
end

-- Adds one thing to look for. what = { spells, longest }: the spells that count, or nil for any, and the
-- longest it can last in seconds. fill(b) puts what we draw in the game's frame b. Its own place does not
-- matter: what we draw in it has a place of its own, near parent.
function AuraWatch.Add(container, key, filter, what, fill)
  local ids = what.spells and {} or nil -- the game wants them as keys
  for _, id in ipairs(what.spells or {}) do ids[id] = true end
  container:AddAuraSlot(key, filter, {
    candidateFilters = { includeSpellIDs = ids, maxDuration = what.longest },
    initializeFrame = function(b)
      b:SetSize(1, 1)
      b:SetPoint("CENTER", container:GetParent())
      b:EnableMouse(false)
      fill(b)
    end,
  })
end

-- Asks the game to play a sound file when one of the spells comes on the player, and with more also when the number
-- of it goes up. It does so in combat too. Gives back what to hand to AuraWatch.Silence, and whether the game said yes to
-- all of them: it says no during a boss fight.
function AuraWatch.Sound(spells, file, more)
  local when = Enum.UnitAuraSoundTrigger or { Added = 0, ApplicationsIncreased = 1 }
  local handles = {}
  for _, trigger in ipairs({ when.Added, more and when.ApplicationsIncreased or nil }) do
    for _, id in ipairs(spells) do
      local ok, handle = pcall(ns.Needs.api.AddSound, trigger,
        { unitToken = "player", spellID = id, soundFileName = file, outputChannel = "Master", throttleSeconds = 0.5 })
      if not ok or not handle then return handles, false end
      handles[#handles + 1] = handle
    end
  end
  return handles, true
end

-- Takes them away again, and says whether the game let us.
function AuraWatch.Silence(handles)
  while #handles > 0 do
    if not pcall(ns.Needs.api.RemoveSound, handles[#handles]) then return false end
    handles[#handles] = nil
  end
  return true
end

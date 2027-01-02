local _, ns = ...

-- Something the player gives to one other player, such as a soul stored for later: who has it, and for how long. A need
-- says what it leaves on the one who gets it:
--   leaves = { auras = { .. }, seconds }
-- It is counted from the player's own cast. Outside combat it is also looked for in the group, so that it is found again
-- after a reload, and forgotten when it is used.
local Given = {}
ns.Given = Given
local CastTarget, Copy, Game = ns.CastTarget, ns.Copy, ns.Game

local SOON = 300 -- seconds before the end when it is time to think of a new one
local has = {} -- by key: { name, me, ends }

local function each(fn)
  for _, need in ipairs(ns.Class.needs) do
    if need.leaves then fn(need) end
  end
end

-- The words change each minute. That is also often enough to see that it is gone.
local function wait(need)
  local given = has[need.key]
  local left = given and given.ends - GetTime()
  ns.Later.Look(need, nil)
  if left and left > 0 then
    ns.Later.Look(need, left % 60, Given.Look)
  else
    has[need.key] = nil
  end
end

-- Who has it now, how many whole minutes are left, and whether that is soon. Nil when nobody has it.
function Given.Now(need)
  local given = need.leaves and has[need.key]
  local left = given and given.ends - GetTime()
  if not left or left <= 0 then return end
  return given.me and Copy.you or given.name or Copy.somebody, math.ceil(left / 60 - 0.01), left <= SOON
end

-- After a cast of the player, also in combat.
function Given.Cast(spell)
  if Game.IsSecret(spell) then return end
  each(function(need)
    if not tContains(need.leaves.auras, spell) then return end
    has[need.key] = { name = CastTarget.Name(), me = CastTarget.AtMe(), ends = GetTime() + need.leaves.seconds }
    wait(need)
    ns.BigButton.Refresh()
  end)
end

local function isHolder(given, me, name)
  if me or given.me then return me == given.me end
  return name ~= nil and given.name ~= nil and CastTarget.Same(given.name, name)
end

-- Does this one have it? A player too far away to be seen may have it without the game telling.
local function look(need, unit, buff)
  local given, name = has[need.key], Game.Who(unit)
  local me = unit == "player"
  local ends = Game.Gave(unit, buff)
  if ends then
    has[need.key] = { name = name, me = me, ends = ends }
  elseif given and Game.Sees(unit) and isHolder(given, me, name) then
    has[need.key] = nil
  end
end

function Given.Look()
  if not Game.AurasHidden() then
    each(function(need)
      local buff = C_Spell.GetSpellName(need.leaves.auras[1])
      look(need, "player", buff)
      for _, unit in ipairs(Game.Members()) do look(need, unit, buff) end
    end)
  end
  each(wait)
  ns.BigButton.Refresh()
end

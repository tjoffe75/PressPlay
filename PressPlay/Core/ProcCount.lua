local _, ns = ...

-- How many there are of a proc, in a fight too, where the game hides the number. A class says with counts how to know it:
--   most            how many there can be, and one of these:
--   spells, within  there is one more for each cast of these, all gone so many seconds after the first one
--   faster, beside, part   each of them takes this part off the time it takes to cast the spell "faster", and not off that
--                   of "beside". So what makes all spells faster does not count
-- Both functions say true at the moment the number the player has picked is reached. UI/Procs.lua plays the sound.
local ProcCount = {}
ns.ProcCount = ProcCount
local DB, Game = ns.DB, ns.Game

local counted = {} -- by the key of the proc

-- There are number of them now, and there were before.
local function reached(proc, before, number)
  local at = DB.Proc(proc.key).at or proc.counts.most
  return before < at and number >= at
end

-- After a cast of the player.
function ProcCount.Cast(proc, spell)
  local counts = proc.counts
  if Game.IsSecret(spell) or not (counts and counts.spells and tContains(counts.spells, spell)) then return false end
  local now, c = GetTime(), counted[proc.key]
  if not c or now >= c.ends then c = { number = 0, ends = now + counts.within } end
  counted[proc.key] = c
  c.number = c.number + 1 -- more casts than the most are not the most once more
  return reached(proc, c.number - 1, c.number)
end

-- How many there are, from how long the cast takes now as a part of how long it takes without any. Two of a quarter
-- each may be a half off, or a quarter and then a quarter of the rest: the number that comes closest to either.
local function stacks(now, part, most)
  local best, number = math.huge, 0
  for n = 0, most do
    local off = math.min(math.abs(now - (1 - n * part)), math.abs(now - (1 - part) ^ n))
    if off < best then best, number = off, n end
  end
  return number
end

-- After a change of the player's buffs, for one with faster.
function ProcCount.Measure(proc)
  local counts = proc.counts
  local fast, beside = Game.CastTime(counts.faster), Game.CastTime(counts.beside)
  if not fast or not beside or beside == 0 then return false end
  -- At once: all of them together can do that, or else it is something else.
  if fast == 0 and counts.part * counts.most < 1 then return false end
  local c = counted[proc.key] or { number = 0 }
  counted[proc.key] = c
  if fast > 0 and not ns.Combat.Locked() and not Game.HasAura(proc.auras[1]) then c.without = fast / beside end
  if not c.without then return false end
  local before = c.number
  c.number = stacks(fast / beside / c.without, counts.part, counts.most)
  return reached(proc, before, c.number)
end

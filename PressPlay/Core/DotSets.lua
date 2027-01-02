local _, ns = ...

-- Which of the class's dots belong together, and which of them it is time for: those of the form the player is in, with an
-- enemy as target, or those for a friend. UI/Dots.lua shows them. A class without forms has only one set.
--   form      optional, for a dot: the key of the form it is cast in, or "none" for outside those the others name. Without
--             it the dot is in every form
--   onFriend  optional, true for a dot that is good for a friend, such as one that heals. It is there outside the forms
local DotSets = { FRIEND = "friend" }
ns.DotSets = DotSets
local Forms, Game = ns.Forms, ns.Game

local function dots() return ns.Class.dots or {} end

local function belongs(dot, key)
  if dot.onFriend then return key == DotSets.FRIEND end
  return key ~= DotSets.FRIEND and (not dot.form or dot.form == key)
end

-- The keys of all sets. The first is the one outside the forms.
local function keys()
  local list = { Forms.NONE }
  for _, dot in ipairs(dots()) do
    local key = dot.onFriend and DotSets.FRIEND or dot.form
    if key and not tContains(list, key) then list[#list + 1] = key end
  end
  return list
end

-- Every set: { key, places = { { id, dot }, .. } }. A dot in more than one set has a place in each, and so more than one id.
function DotSets.All()
  local sets, used = {}, {}
  for _, key in ipairs(keys()) do
    local set = { key = key, places = {} }
    for _, dot in ipairs(dots()) do
      if belongs(dot, key) then
        set.places[#set.places + 1] = { id = used[dot] and dot.key .. "_" .. key or dot.key, dot = dot }
        used[dot] = true
      end
    end
    sets[#sets + 1] = set
  end
  return sets
end

-- The set for the form the player is in.
function DotSets.OfForm()
  local now = Forms.Now()
  for _, dot in ipairs(dots()) do
    if dot.form == now then return now end
  end
  return Forms.NONE
end

-- The set to look for on the target now, or nil.
function DotSets.Now()
  local now = DotSets.OfForm()
  if Game.IsFoe("target") then return now end
  return now == Forms.NONE and Game.IsFriend("target") and DotSets.FRIEND or nil
end

-- A set where this dot can be seen: the one it is time for, if the dot is in it.
function DotSets.With(dot)
  local now = DotSets.OfForm()
  if belongs(dot, now) then return now end
  return dot.onFriend and DotSets.FRIEND or dot.form
end

-- Does it matter which form the player is in?
function DotSets.ByForm()
  for _, dot in ipairs(dots()) do
    if dot.form or dot.onFriend then return Forms.Any() end
  end
  return false
end

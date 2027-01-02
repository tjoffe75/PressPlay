local _, ns = ...

-- Buffs for the party and the raid. When the player has the buff, the big button goes on with the others
-- who miss it, one for each click, or with the spell that gives it to all. It works for every need with onOthers, in any class.
-- The game hides the buffs of others in combat, so nobody is looked at then.
local Group = {}
ns.Group = Group
local Needs, Copy = ns.Needs, ns.Copy
local api = Needs.api

local AGAIN = 10 -- seconds that one the spell did not reach waits behind the others
local YOUNGER = 10 -- how many levels below a rank a player can be and still get it
local ENOUGH = 3 -- this many without it, the player too, are worth the spell for all
local PAUSE = 60 -- seconds after that spell before it is offered again
local tried, gave = {}, nil -- when a cast on a unit failed, such as behind a wall, and when the one for all worked

-- The game functions. The tests replace these too.

-- The others in the party or raid. Nobody while the game hides their buffs.
function api.Members()
  local units = {}
  if not IsInGroup() or api.AurasHidden() then return units end
  local raid = IsInRaid()
  for i = 1, raid and GetNumGroupMembers() or GetNumSubgroupMembers() do
    local unit = (raid and "raid" or "party") .. i
    if not UnitIsUnit(unit, "player") then units[#units + 1] = unit end
  end
  return units
end

-- Alive, online and close enough for the spell.
function api.Reach(unit, spell)
  return UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) and UnitCanAssist("player", unit)
    and C_Spell.IsSpellInRange(spell, unit) == true
end

-- A buff the game does not tell about counts as there, so that nobody is pointed out by mistake. The second value
-- is from Needs.Renew.
function api.UnitHas(unit, name)
  local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, "HELPFUL")
  return not ok or Needs.IsSecret(aura) or aura ~= nil, ok and Needs.Renew(aura) or nil
end

-- When a buff that the player gave this one ends. Nil when there is none, and when the game does not tell.
function api.Gave(unit, name)
  local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, "HELPFUL")
  if not ok or aura == nil or Needs.IsSecret(aura) or Needs.Open(aura.sourceUnit) ~= "player" then return end
  return Needs.Open(aura.expirationTime)
end

-- Is this one so close that the game tells about all the buffs?
function api.Sees(unit) return UnitIsVisible(unit) == true end

-- Name, class and level. What the game hides is nil.
function api.Who(unit)
  local _, class = UnitClass(unit)
  return Needs.Open((UnitName(unit))), Needs.Open(class), Needs.Open(UnitLevel(unit))
end

-- The names of the buff and its group version, and of every kind when there is a choice, such as the
-- blessings. All ranks have the same name.
local names = {}
local function namesOf(need)
  if names[need] then return names[need] end
  local list, seen, all = {}, {}, { need.spells or {}, need.auras or {} }
  for _, choice in ipairs(need.choices or {}) do all[#all + 1] = choice.spells end
  for _, ids in ipairs(all) do
    for _, id in ipairs(ids) do
      local name = C_Spell.GetSpellName(id)
      if name and not seen[name] then
        seen[name] = true
        list[#list + 1] = name
      end
    end
  end
  names[need] = list
  return list
end

-- One that ends soon does not count.
local function has(unit, need)
  for _, name in ipairs(namesOf(need)) do
    local there, later = api.UnitHas(unit, name)
    if there and not (later and later <= 0) then return true end
  end
  return false
end

-- The highest rank that works on a player of this level.
local function spellFor(need, level, best)
  if not need.taught or not level or level < 1 then return best end
  for i = #need.spells, 1, -1 do
    if need.taught[i] <= level + YOUNGER and api.Known(need.spells[i]) then return need.spells[i] end
  end
  return best
end

-- Lowest first: those with the least use for it come late, and one it just failed on comes last.
local function turn(unit, need, class)
  local late = tried[unit] and GetTime() - tried[unit] < AGAIN
  return (late and 2 or 0) + (need.last and need.last[class] and 1 or 0)
end

local function wanted(need) return need.onOthers and not ns.DB.IsOff(need) end

-- How many of the others miss it, and who is next: the unit, the name and the level.
local function missing(need, spell)
  local left, first, next, name, level = 0, nil, nil, nil, nil
  for _, unit in ipairs(api.Members()) do
    if api.Reach(unit, spell) and not has(unit, need) then
      left = left + 1
      local who, class, lvl = api.Who(unit)
      local at = turn(unit, need, class)
      if not first or at < first then first, next, name, level = at, unit, who, lvl end
    end
  end
  return left, next, name, level
end

-- The spell that gives it to all of them at once, when enough of them miss it, and how many of what it uses
-- up are left. Just after a cast it is not offered again: those it did not work on get it one by one.
local function atOnce(need, count)
  local all = need.together
  if not all or count < ENOUGH or gave and GetTime() - gave < PAUSE then return end
  for i = #all.spells, 1, -1 do
    local spell = all.spells[i]
    local have = api.Known(spell) and ns.Reagents.Left(all.items[i], spell)
    if api.Known(spell) and have ~= 0 then return spell, have or nil end
  end
end

-- state becomes one cast for all.
local function castForAll(need, state, spell, count, have)
  state.spell, state.unit, state.have = spell, "player", count
  state.name = C_Spell.GetSpellName(spell) or state.name
  state.progress = have and Copy.allUses:format(count, have, need.together.word) or Copy.allLeft:format(count)
  state.brief = Copy.allLeft:format(count)
end

-- Looks for others who miss a buff. With enough of them, state becomes the cast for all, also when the player
-- still misses it. Else it points at the next one of them, once the player has it.
function Group.Add(need, state)
  if not wanted(need) or ns.Button.fighting then return end
  local mine = not state.met
  local left, unit, name, level = missing(need, state.spell)
  if left == 0 then return end
  local count = left + (mine and 1 or 0)
  local spell, have = atOnce(need, count)
  if spell then
    castForAll(need, state, spell, count, have)
  elseif mine then
    return
  else
    state.spell, state.unit, state.have = spellFor(need, level, state.spell), unit, left
    state.progress = Copy.groupLeft:format(name or Copy.someone, left)
    state.brief = name or Copy.someone
  end
  state.met, state.other = false, unit
  if not mine then state.wait = 0.5 end -- after all the player has nothing of, before filling up
end

-- Is there anything to look at in a group now?
function Group.Used()
  for _, need in ipairs(ns.Class.needs) do
    if wanted(need) then return true end
  end
  return false
end

-- The one the button points at. Only that one's buffs are followed, so a raid costs nothing extra.
local follower, now = CreateFrame("Frame"), nil
follower:SetScript("OnEvent", function() if Group.changed then Group.changed() end end)

function Group.Follow(state)
  local unit = state and state.other or nil
  if unit ~= (now and now.other) then
    follower:UnregisterEvent("UNIT_AURA")
    if unit then follower:RegisterUnitEvent("UNIT_AURA", unit) end
  end
  now = unit and state or nil
end

-- A cast of the player failed. When it was this buff, somebody else gets a turn.
function Group.Failed(spell)
  if not now or Needs.IsSecret(spell) or spell ~= now.spell then return false end
  tried[now.unit] = GetTime()
  return true
end

-- A cast of the player worked.
function Group.Cast(spell)
  if Needs.IsSecret(spell) then return end
  for _, need in ipairs(ns.Class.needs) do
    if need.together and tContains(need.together.spells, spell) then gave = GetTime() end
  end
end

-- The units are other players now.
function Group.Forget()
  wipe(tried)
  gave = nil
end

-- People walk in and out of reach without the game telling, so a group is looked at now and then.
local EVERY, ticker = 2, nil
function Group.Watch(changed)
  Group.changed = changed
  local on = IsInGroup()
  if on and not ticker then
    ticker = C_Timer.NewTicker(EVERY, function()
      if not ns.Button.fighting and Group.Used() then changed() end
    end)
  elseif not on and ticker then
    ticker:Cancel()
    ticker = nil
  end
end

local _, ns = ...

-- The engine every class shares: which needs are met, and which one comes next. It knows nothing
-- about frames or about any class.
--
-- A need: { key, name, short, icon, kind, spells = { low rank .. high rank }, ... }
--   kind "buff": auras = more spell IDs that count (a group version of the buff)
--   kind "item": items = what each rank makes, want = how many, or "amount": the player chooses
--   kind "set": one of each rank the player has picked. items as above, names = one for each rank,
--     label = the heading in the settings. full = what the big button calls it, with %s for the name, such as "Mana %s".
--     Without a pick it is the highest rank learned.
--     same = { [item] = { .. } }: other numbers for the same thing, such as what a talent makes of it
--   kind "pet": the spells call it. auras = effects that count as one. The last of the choices called is called again
--     change = the word for calling it: it gets a small button, which calls the one shown. A right-click shows the
--     next one
--   kind "weapon": hand = 16 or 17. items in place of spells for something from the bags, such as poison.
--     swap = the word for putting it on, when it is made first: see Core/Weapon.lua. It gets a small button, a
--     left-click for the first of the choices and a right-click for the second. The last one put on is kept there
--   The kinds are in Core/Kinds.lua. A class can add its own.
--   costs: optional, { item, name }: one is used up each time, and no vendor sells it. Without any the need is shown
--     as missing, but not asked for. free = { [spell] = true }: those that cost nothing
--   withPet: optional, for a buff that is only of use with a pet
--   onTarget: optional, for an item that is used on the player's target, or on the player
--   use, make: for an item: the words for it, such as "drink" and "conjure". It gets a small button
--   onOthers: optional, for a buff that can also be cast on other players (see Core/Group.lua). With it:
--     last = { WARRIOR = true }: classes with little use for it, who get it after the others
--     together = { spells, items, word }: spells that give it to the whole group at once, what each of them
--       uses up, and a short word for that. Their IDs are in auras too
--     taught = the level at which each rank is learned, to find one that works on a low player
--   own: optional, true for a buff of which each giver can have only one on each player, with suits for which of them each
--     class gets (see Core/Own.lua)
--   few: optional, for a buff that is used up bit by bit: with this many uses left it is cast again
--   leaves: optional, for what is given to one other player (see Core/Given.lua)
--   inCombat: optional, true when it is used in combat too, so that its button is never dimmed
--   choices: in place of spells when there is more than one to choose from, such as armors: { key, name,
--     spells } for each (see Core/Choices.lua). The first one learned is cast, always in its highest rank, or the one the player
--     has picked. For a buff on others each can have taught, as above
--   offAtFirst: optional, true for what only some players want: it is off until the player turns it on
--   levels: optional, the level a player must have to use each of the items. With it, the small button hands
--     them over while a trade window is open (see Core/Trade.lua)
--   click: optional, the word for what a click does when it is not casting, such as "apply"
local Needs = { kinds = {} }
ns.Needs = Needs

-- Has the class anything with this in its data, such as onOthers?
function Needs.Any(field)
  for _, need in ipairs(ns.Class.needs) do
    if need[field] then return true end
  end
  return false
end

-- The game functions, in one table so that the tests can replace them.
local api = {}
Needs.api = api

function Needs.IsSecret(v)
  return type(issecretvalue) == "function" and issecretvalue(v) == true
end

-- What the game hides becomes nil.
function Needs.Open(v) if not Needs.IsSecret(v) then return v end end

function api.Known(id)
  return C_SpellBook.IsSpellKnown(id) == true or (type(IsPlayerSpell) == "function" and IsPlayerSpell(id) == true)
end

-- How many seconds until a buff should be cast again: five minutes before it ends, or less for a short one. Zero or
-- below means now. Nil when the game does not tell, and for one that somebody else cast: that may be a better one.
local EARLY, PART = 300, 6
function Needs.Renew(aura)
  if aura == nil or Needs.IsSecret(aura) or Needs.Open(aura.sourceUnit) ~= "player" then return end
  local ends, long = Needs.Open(aura.expirationTime), Needs.Open(aura.duration)
  if ends and long and long > 0 then return ends - GetTime() - math.min(EARLY, long / PART) end
end

-- Does the game hide which buffs there are now, as it does in combat?
function api.AurasHidden()
  local ask = C_Secrets and C_Secrets.ShouldAurasBeSecret
  return ask ~= nil and ask() == true
end

-- When something on the player ends, or nil when it is not there. Only to be asked while the game does not hide it.
function api.AuraEnds(id)
  local aura = C_UnitAuras.GetPlayerAuraBySpellID(id)
  return aura and Needs.Open(aura.expirationTime)
end

-- How many times a buff still works, for one that is used up bit by bit. Nil when the game does not tell, and for others.
function Needs.Uses(aura)
  if aura == nil or Needs.IsSecret(aura) then return end
  for _, n in ipairs({ Needs.Open(aura.charges) or 0, Needs.Open(aura.applications) or 0 }) do
    if n > 0 then return n end
  end
end

-- The second value is from Needs.Renew, and the third from Needs.Uses.
function api.HasAura(id)
  local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, id)
  if not ok then return false end
  return Needs.IsSecret(aura) or aura ~= nil, Needs.Renew(aura), Needs.Uses(aura)
end

-- The second value is true when the game hides the number, which it may do in combat.
function api.Count(item)
  local n = C_Item.GetItemCount(item)
  if Needs.IsSecret(n) or type(n) ~= "number" then return 0, true end
  return n
end

-- Every stack of it in the bags that is not locked: "bag slot" of the biggest one, and how many in all.
function api.Stack(item)
  local place, most, all = nil, 0, 0
  for bag = 0, NUM_BAG_SLOTS do
    for slot = 1, C_Container.GetContainerNumSlots(bag) do
      local info = C_Container.GetContainerItemID(bag, slot) == item and C_Container.GetContainerItemInfo(bag, slot)
      if info and not info.isLocked then
        all = all + info.stackCount
        if info.stackCount > most then place, most = bag .. " " .. slot, info.stackCount end
      end
    end
  end
  return place, all
end

function api.Trading() return TradeFrame ~= nil and TradeFrame:IsShown() end
function api.PartnerLevel() return UnitLevel("npc") end -- the game's own name for the other one in a trade
function api.Usable(spell) return C_Spell.IsSpellUsable(spell) end

-- Can the player fight it? Dead ones do not count. What the game hides counts as yes.
function api.IsFoe(unit)
  return UnitExists(unit) and Needs.Open(UnitCanAttack("player", unit)) ~= false and Needs.Open(UnitIsDead(unit)) ~= true
end
function api.HasPet() return UnitExists("pet") end
-- Does the pet cast this by itself? Nil when the game hides it.
function api.PetCasts(spells)
  local name = C_Spell.GetSpellName(spells[1]) -- of every rank
  for i = 1, NUM_PET_ACTION_SLOTS do
    local this, _, _, _, _, auto = GetPetActionInfo(i)
    if Needs.IsSecret(this) or Needs.IsSecret(auto) then return end
    if this and this == name then return auto == true end
  end
  return false
end
function api.Mounted() return IsMounted() or UnitOnTaxi("player") end -- pets are away on a flight too
-- How long until the spell can be cast, or nil when it can. Whether it waits is told in combat too, how long is not:
-- then it is the time the spell always has.
function api.Cooling(spell)
  local c = C_Spell.GetSpellCooldown(spell)
  if not c or not Needs.Open(c.isActive) or Needs.Open(c.isOnGCD) then return end
  local start, long = Needs.Open(c.startTime), Needs.Open(c.duration)
  if start and long then return math.max(0, start + long - GetTime()) end
  return (GetSpellBaseCooldown(spell) or 0) / 1000
end
-- How long it takes to cast now, in milliseconds, also in combat. 0 is at once, nil when the game does not tell.
function api.CastTime(spell)
  local info = C_Spell.GetSpellInfo(spell)
  return info and Needs.Open(info.castTime)
end
function api.Shield() return UnitGetTotalAbsorbs("player") end -- hidden in combat
-- A sound the game plays by itself when a buff comes (see UI/AuraWatch.lua).
function api.AddSound(trigger, sound) return C_UnitAuras.AddAuraSound(trigger, sound) end
function api.RemoveSound(handle) C_UnitAuras.RemoveAuraSound(handle) end

-- Is there a weapon in this hand (16 or 17), and is there something on it? The third value is the game's number for that.
-- A shield is not a weapon.
local WEAPON = 2 -- the game's number for that class of items
function api.Weapon(hand)
  local item = GetInventoryItemID("player", hand)
  local class = item and select(6, C_Item.GetItemInfoInstant(item))
  local treated, _, _, mark = select(hand == 16 and 1 or 5, GetWeaponEnchantInfo())
  return class == WEAPON, treated == true, mark
end

-- The highest rank the player knows, and its place in the list.
function Needs.Best(spells)
  for i = spells and #spells or 0, 1, -1 do
    if api.Known(spells[i]) then return spells[i], i end
  end
end

-- The ranks to cast from, or nil for a need without spells.
function Needs.Spells(need)
  if need.choices then return ns.Choices.Now(need).spells end
  return need.spells
end

-- All the numbers the same thing can have.
function Needs.Same(need, item)
  local list = { item }
  tAppendAll(list, need.same and need.same[item] or {})
  return list
end

-- The one of those that is in the bags, how many, and whether the game hides it.
local NONE = {}
local function carried(need, item)
  local n, hidden = api.Count(item)
  if n > 0 or hidden then return item, n, hidden end
  for _, id in ipairs(need.same and need.same[item] or NONE) do
    n = api.Count(id)
    if n > 0 then return id, n end
  end
  return item, 0
end

-- The items in the order they are used: the strongest first, or for a set the other way if the player
-- wants that, to get the first cooldown going early.
local function inOrder(need)
  local n, list = #need.items, {}
  local weakest = need.kind == "set" and ns.DB.class.weakest[need.key]
  for i = 1, n do list[i] = need.items[weakest and i or n + 1 - i] end
  return list
end

-- The item in the bags that is used next, also one of a lower rank, and how many there are. Of a set
-- it is the number of all ranks together, because the player has one of each. Nil when it is hidden.
function Needs.InBags(need)
  local first, count = nil, 0
  for _, item in ipairs(inOrder(need)) do
    local id, n, hidden = carried(need, item)
    if hidden then return nil, nil end
    if n > 0 then
      first, count = first or id, count + n
      if need.kind ~= "set" then break end
    end
  end
  return first, count
end

-- The same, but while a trade window is open it is what the other player can use.
function Needs.Carried(need)
  if ns.Trade.For(need) then return ns.Trade.Carried(need) end
  return Needs.InBags(need)
end

-- What a click does to use it, for Secure.Set. The game locks that in combat, when the first gem may
-- be used up. So for a set it is a macro that tries every rank in order. A rank that is not in the
-- bags is passed over, and after the first one the others are on cooldown.
function Needs.User(need)
  if ns.Trade.For(need) then return "slot", (select(3, ns.Trade.Carried(need))) end
  if need.kind ~= "set" then return "item", (Needs.Carried(need)) end
  local lines, use = {}, need.onTarget and "/use [@target,help,nodead][@player] item:" or "/use item:"
  for _, item in ipairs(inOrder(need)) do
    for _, id in ipairs(Needs.Same(need, item)) do lines[#lines + 1] = use .. id end
  end
  return "macro", table.concat(lines, "\n")
end

-- A click that casts a buff on the player's target, for Secure.Set. With nobody friendly as target it
-- is cast on the player. The game checks that at the click, so it is right in combat too.
function Needs.OnTarget(spell)
  local name = spell and C_Spell.GetSpellName(spell)
  if not name then return "spell", spell, "player" end
  return "macro", "/cast [@target,help,nodead][@player] " .. name
end

-- What the player has picked of a set. The best one learned is saved as "best" and not as its spell, so
-- the pick moves on to the next rank when the player learns it. Nothing is saved while it is only that.
local ONLY_BEST = { best = true }
local function picksOf(need) return ns.DB.char.picks[need.key] or ONLY_BEST end

-- The ranks of a set to carry, strongest first, each of them once. A pick that is not learned yet
-- waits for its turn. With nothing of it learned, it is the best one.
function Needs.Picked(need)
  local picks, ranks = picksOf(need), {}
  local _, best = Needs.Best(need.spells)
  for i = #need.spells, 1, -1 do
    local id = need.spells[i]
    if (picks[id] and api.Known(id)) or (picks.best and i == best) then ranks[#ranks + 1] = i end
  end
  if #ranks == 0 then ranks[1] = best end
  return ranks
end

-- The first picked rank that is not in the bags, and how many of the picked ones are.
function Needs.FirstMissing(need, ranks)
  local missing, have = nil, 0
  for _, rank in ipairs(ranks) do
    if select(2, carried(need, need.items[rank])) > 0 then have = have + 1 else missing = missing or rank end
  end
  return missing, have
end

-- The spell that makes more of this, or casts it.
function Needs.Maker(need)
  if ns.Trade.For(need) then return ns.Trade.Maker(need) end
  if need.kind ~= "set" then return (Needs.Best(Needs.Spells(need))) end
  local ranks = Needs.Picked(need)
  return need.spells[Needs.FirstMissing(need, ranks) or ranks[1]]
end

function Needs.IsPicked(need, rank)
  for _, picked in ipairs(Needs.Picked(need)) do
    if picked == rank then return true end
  end
  return false
end

-- Picks a rank, or takes the pick away. With none left it is the best one again.
function Needs.Pick(need, rank)
  local on, picks, spell = not Needs.IsPicked(need, rank), {}, need.spells[rank]
  for key in pairs(picksOf(need)) do picks[key] = true end
  picks[spell] = nil
  picks[rank == select(2, Needs.Best(need.spells)) and "best" or spell] = on or nil
  local first = next(picks)
  local onlyBest = first == nil or (first == "best" and next(picks, first) == nil)
  ns.DB.char.picks[need.key] = not onlyBest and picks or nil
end

-- Nothing left to pay with. Such a need waits behind all others.
local LAST = 9
local function pay(need, state)
  if state.met or state.item or not ns.Reagents.Lacks(need, state.spell) then return end
  state.lacks, state.wait = true, LAST
  state.progress = ns.Copy.lacks:format(need.costs.name)
  state.brief = ns.Copy.lacksBrief:format(need.costs.name)
end

-- How it is with one need now. Nil when it is not learned, or of no use.
function Needs.One(need)
  local spells = Needs.Spells(need)
  local spell, rank = Needs.Best(spells)
  if spells and not spell then return end
  local state = { key = need.key, name = need.name, short = need.short, icon = need.icon, spell = spell }
  if Needs.kinds[need.kind].Read(need, state, rank) == false then return end
  if state.want and state.want > 1 then state.progress = ("%d / %d"):format(state.have, state.want) end
  if need.costs then pay(need, state) end
  return state
end

-- What a click does to meet it, for Secure.Set. Nothing when it cannot be paid for.
function Needs.Action(state)
  if state and not state.lacks then return state.kind or "spell", state.id or state.spell, state.unit end
end

-- Everything the player has learned and wants, and the one to do next. That is the first
-- one the player has nothing of. Filling up what there already is some of can wait (see state.wait).
function Needs.Read(list)
  local states, following = {}, nil
  for _, need in ipairs(list) do
    local state = not ns.DB.IsOff(need) and Needs.One(need)
    if state then
      ns.Group.Add(need, state)
      states[#states + 1] = state
      if not state.met and (not following or (state.wait or 0) < (following.wait or 0)) then following = state end
    end
  end
  return states, following
end

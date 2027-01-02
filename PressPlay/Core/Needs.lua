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
--     revive = the spells that bring a dead one back. It gets a small button, a left-click for what is needed now and a
--     right-click to revive. unless = talents with which the player wants no pet
--   kind "weapon": hand = 16 or 17. items in place of spells for something from the bags, such as poison.
--     swap = the word for putting it on, when it is made first: see Core/Weapon.lua. It gets a small button, a
--     left-click for the first of the choices and a right-click for the second. The last one put on is kept there
--   The kinds are in Core/Kinds.lua. A class can add its own.
--   costs: optional, { item, name }: one is used up each time, and no vendor sells it. Without any the need is shown
--     as missing, but not asked for. free = { [spell] = true }: those that cost nothing
--   withPet: optional, for a buff that is only of use with a pet
--   onTarget: optional, for an item that is used on the player's target, or on the player
--   use, make: for an item: the words for it, such as "drink" and "conjure". It gets a small button
--   onOthers: optional, for a buff that can also be cast on other players (see Core/GroupBuffs.lua). With it:
--     last = { WARRIOR = true }: classes with little use for it, who get it after the others
--     together = { spells, items, word }: spells that give it to the whole group at once, what each of them
--       uses up, and a short word for that. Their IDs are in auras too
--     taught = the level at which each rank is learned, to find one that works on a low player
--   own: optional, true for a buff of which each giver can have only one on each player, with suits for which of them each
--     class gets (see Core/OnePerGiver.lua)
--   few: optional, for a buff that is used up bit by bit: with this many uses left it is cast again
--   power: optional, the word for what it costs when that runs out between the fights, such as "rage". Without enough of it
--     the need is shown as missing, but does not ask for anything
--   noForm: optional, true when it cannot be cast in a form. There it is shown as missing, but does not ask for anything, so
--     that nobody leaves a form for it (see Core/Forms.lua)
--   lasts: optional, for a buff that is cast in a fight too: how many seconds it lasts (see Core/FightBuff.lua)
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

local Game = ns.Game

-- The highest rank the player knows, and its place in the list.
function Needs.Best(spells)
  for i = spells and #spells or 0, 1, -1 do
    if Game.Known(spells[i]) then return spells[i], i end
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
  local n, hidden = Game.Count(item)
  if n > 0 or hidden then return item, n, hidden end
  for _, id in ipairs(need.same and need.same[item] or NONE) do
    n = Game.Count(id)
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
    if (picks[id] and Game.Known(id)) or (picks.best and i == best) then ranks[#ranks + 1] = i end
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

-- It cannot be cast just now, and that passes by itself. What is still on can wait until then. state.calm: shown as
-- missing, without asking for anything.
local function calm(state, progress, brief)
  if state.met then return end
  if state.progress then
    state.met, state.progress, state.brief = true, nil, nil
    return
  end
  state.calm, state.wait = true, LAST
  state.progress, state.brief = progress, brief
end

-- Too little to pay with, or the wrong form. state.held: in this form nobody else gets it either.
local function hold(need, state)
  if need.power and Game.TooPoor(state.spell) then
    calm(state, ns.Copy.needsPower:format(need.power), ns.Copy.noPower:format(need.power))
  end
  if need.noForm and ns.Forms.Now() ~= ns.Forms.NONE then
    state.held = true
    calm(state, ns.Copy.leaveForm, ns.Copy.inForm)
  end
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
  if need.power or need.noForm then hold(need, state) end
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
      ns.GroupBuffs.Add(need, state)
      states[#states + 1] = state
      if not state.met and (not following or (state.wait or 0) < (following.wait or 0)) then following = state end
    end
  end
  return states, following
end

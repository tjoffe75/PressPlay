local _, ns = ...

-- While a trade window is open, the small buttons serve the other player: a left-click puts a stack of
-- the best that player can use in the trade, and a right-click makes more of just that. It works for every
-- need with levels, in any class. Nothing here is saved or runs by itself; the game is asked when it matters.
local Trade = {}
ns.Trade = Trade
local api = ns.Needs.api

-- Not in combat. The buttons are locked then, and a place in the bags may get something else in it.
function Trade.For(need) return need.levels ~= nil and not ns.Button.fighting and api.Trading() end

-- The level of the other player. Nil when the game does not tell, such as for one far above the player.
function Trade.Level()
  local level = api.PartnerLevel()
  if not ns.Needs.IsSecret(level) and type(level) == "number" and level > 0 then return level end
end

-- The ranks the other player can use, the best one first.
local function ranks(need)
  local level, list = Trade.Level(), {}
  for i = #need.levels, 1, -1 do
    if not level or need.levels[i] <= level then list[#list + 1] = i end
  end
  return list
end

-- What to give next: the item, how many are left to give, and "bag slot" of the stack.
function Trade.Carried(need)
  for _, rank in ipairs(ranks(need)) do
    local item = need.items[rank]
    local place, count = api.Stack(item)
    if place then return item, count, place end
  end
  return nil, 0
end

-- The spell that makes the best one the other player can use.
function Trade.Maker(need)
  for _, rank in ipairs(ranks(need)) do
    if api.Known(need.spells[rank]) then return need.spells[rank] end
  end
end

-- Has the class anything to hand over?
function Trade.Used(class)
  for _, need in ipairs(class.needs) do
    if need.levels then return true end
  end
  return false
end

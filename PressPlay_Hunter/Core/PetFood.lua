local ns = PressPlay

-- What the pet can eat of what is in the bags now, and which of it to give. There is no list of foods: the game says what
-- this pet eats, so new food and another pet just work.
--   PetFood.List()   { item, count, place, level, fills, saved, why }, .. in the order they are given
--   PetFood.Next()   the one to give now, or nil
--   PetFood.Turn(food)   the player's own choice: save it, or let the pet have it
local PetFood = { NO = 0, LITTLE = 1, LESS = 2, WELL = 3 } -- how well food fills
ns.PetFood = PetFood
local Game = ns.Game

-- Questions to the game that only this class has. Happiness: 3 happy, 2 content, 1 unhappy, nil without a pet.
function Game.Eats(item)
  local ask = C_PetInfo and C_PetInfo.CanPetEatItem
  return ask ~= nil and ask(item) == true
end

function Game.Happiness()
  local ask = C_PetInfo and C_PetInfo.GetPetHappiness
  return ask and Game.Open((ask()))
end

function Game.ItemLevel(item) return (select(4, C_Item.GetItemInfo(item))) end

function Game.ForQuest(bag, slot)
  local info = C_Container.GetContainerItemQuestInfo(bag, slot)
  return info ~= nil and info.isQuestItem == true
end

-- What the game writes about eating it. Empty for raw meat and the like, which only a pet eats. Nil until the game has
-- fetched it.
function Game.FoodText(item)
  if not C_Item.IsItemDataCachedByID(item) then
    C_Item.RequestLoadItemDataByID(item)
    return
  end
  local _, spell = C_Item.GetItemSpell(item)
  if not spell then return "" end
  local text = Game.Open(C_Spell.GetSpellDescription(spell))
  if text and text ~= "" then return text end
  C_Spell.RequestLoadSpellData(spell)
end

-- Plain food says how much health in how many seconds, and some also how much mana: three numbers at most. Food that gives
-- a buff also says how much of what, and for how long. That is so in every language.
local PLAIN = 3
local function givesBuff(text)
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("(%d)[.,](%d%d%d)", "%1%2")
  return select(2, text:gsub("%d+", "")) > PLAIN
end

-- The pet gets less out of food far below its own level, and does not touch what is further down.
local function fills(level, pet)
  local below = (pet or 0) - (level or 0)
  return below < 10 and PetFood.WELL or below < 20 and PetFood.LESS or below < 30 and PetFood.LITTLE or PetFood.NO
end

local function choices()
  if type(ns.DB.char.food) ~= "table" then ns.DB.char.food = {} end
  return ns.DB.char.food
end

-- The most filling first. Of those the simplest, so that better food is left for the player, and then the smallest stack.
local function before(a, b)
  for _, by in ipairs({ "fills", "level", "count", "item" }) do
    local x, y = a[by] or 0, b[by] or 0
    if x ~= y then
      if by == "fills" then return x > y end
      return x < y
    end
  end
  return false
end

local list, old, tries = {}, true, 0

-- Something in the bags or with the pet has changed.
function PetFood.Changed() old = true end

-- What is saved until the player says something else: what a quest wants, what gives a buff, and what we do not know yet.
local function judge(food)
  local text = Game.FoodText(food.item)
  if food.quest then food.why = "quest" elseif not text or givesBuff(text) then food.why = "buff" end
  local own = choices()[food.item]
  food.saved = food.why ~= nil
  if type(own) == "boolean" then food.saved = own end
  return text ~= nil
end

-- The pet and the bags, as they are now. One line for each food, with the smallest stack as the place to take it from.
local function look()
  local found, pet, all = {}, UnitLevel("pet"), true
  list = {}
  Game.EachSlot(function(item, bag, slot)
    local food = found[item]
    if food == nil then
      food = Game.Eats(item) and { item = item, count = 0, level = Game.ItemLevel(item), quest = Game.ForQuest(bag, slot) }
      found[item] = food
      if food then list[#list + 1] = food end
    end
    local info = food and C_Container.GetContainerItemInfo(bag, slot)
    if info and not info.isLocked then
      food.count = food.count + info.stackCount
      if not food.least or info.stackCount < food.least then food.place, food.least = bag .. " " .. slot, info.stackCount end
    end
  end)
  for _, food in ipairs(list) do
    all = judge(food) and all
    food.fills = fills(food.level, pet)
  end
  table.sort(list, before)
  return all
end

local MOST, WAIT = 5, 1 -- how many times the game is asked again for its words, and how many seconds between
function PetFood.List()
  if not old then return list end
  old = false
  local again = not look() and tries < MOST
  tries = again and tries + 1 or 0
  ns.Later.Look(PetFood, again and WAIT or nil, function()
    old = true
    ns.BigButton.Refresh()
  end)
  return list
end

local function isGiven(food) return not food.saved and food.fills > PetFood.NO and food.place ~= nil end

function PetFood.Next()
  for _, food in ipairs(PetFood.List()) do
    if isGiven(food) then return food end
  end
end

-- How many the pet may have, of all sorts.
function PetFood.Count()
  local n = 0
  for _, food in ipairs(PetFood.List()) do
    if isGiven(food) then n = n + food.count end
  end
  return n
end

function PetFood.Turn(food)
  choices()[food.item] = not food.saved
  PetFood.Changed()
end

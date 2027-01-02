local ns = PressPlay

-- The small button that feeds the pet: left-click gives it the next food, right-click opens the list. Its ring shows how the
-- pet feels. The game does not let anybody feed a pet in a fight.
local Secure, Copy, Game, PetFood = ns.Secure, ns.Copy, ns.Game, ns.PetFood
local part = {}
ns.Classes.AddPart(part)

local WORDS = {
  give = "give your pet %s",
  list = "choose what it may eat",
  nothing = "There is no food it may have in your bags.",
  feels = { "Your pet is unhappy.", "Your pet is content.", "Your pet is happy." },
  key = "Feed your pet",
}
local COLORS = { "bad", "next", "accent" } -- unhappy, content, happy
local FEED = { 6991 }
local sort = {}
ns.SmallButtons.AddSort("food", sort)

function sort.Tip(need)
  local food = PetFood.Next()
  local give = food and Copy.leftClick:format(WORDS.give:format(C_Item.GetItemNameByID(food.item) or "")) or WORDS.nothing
  return need.name, WORDS.feels[Game.Happiness() or 0], ns.Keys.With(give, need.key),
    Copy.rightClick:format(WORDS.list)
end

function sort.Read(b)
  local food = PetFood.Next()
  b.item, b.count, b.mark = food and food.item, PetFood.Count(), COLORS[Game.Happiness() or 0]
end

-- For Secure.Set: the spell, and the place in the bags it is cast on.
local function feed()
  local food = PetFood.Next()
  return "spell", food and ns.Needs.Best(FEED), nil, food and food.place
end

function sort.Arm(b) Secure.Set(b, Secure.LEFT, feed()) end

function sort.PostClick(_, mouse, down)
  if mouse == "RightButton" and not down then ns.FoodList.Toggle() end
end

function part.Keys(add) add("food", WORDS.key, feed) end

-- The bags, another pet, or how it feels.
local watch = CreateFrame("Frame")
watch:RegisterEvent("BAG_UPDATE_DELAYED")
watch:RegisterUnitEvent("UNIT_PET", "player")
for _, event in ipairs({ "UNIT_HAPPINESS", "UNIT_LEVEL" }) do watch:RegisterUnitEvent(event, "pet") end
watch:SetScript("OnEvent", function(_, event)
  PetFood.Changed()
  if event == "UNIT_HAPPINESS" or event == "UNIT_LEVEL" then ns.BigButton.Refresh() end
end)

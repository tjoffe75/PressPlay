local ns = PressPlay

-- The window with the food in the bags that the pet eats. A click on one saves it, or lets the pet have it.
local FoodList = {}
ns.FoodList = FoodList
ns.Classes.AddPart(FoodList)
local Style, Widgets, Combat, PetFood = ns.Style, ns.Widgets, ns.Combat, ns.PetFood

local WORDS = {
  title = "Food for your pet",
  help = "Your pet only gets what is turned on.",
  none = "You have nothing in your bags that your pet eats.",
  noPet = "Call your pet first, to see what it eats.",
  fills = { [0] = "Too simple for your pet", "Fills a little", "Fills less", "Fills well" },
  why = { buff = "gives you a buff", quest = "for a quest" },
  off = "Your pet does not get this.",
  on = "Your pet may have this.",
}
local WIDE, ROW, TOP, COLUMN = 290, 42, 66, 12 -- COLUMN: how many under each other before there is one more column
local PAD = Widgets.PAD

local function newRow(f, i)
  local b = CreateFrame("Button", nil, f)
  b:SetSize(WIDE - 2 * PAD, ROW - 4)
  local column, row = math.floor((i - 1) / COLUMN), (i - 1) % COLUMN
  b:SetPoint("TOPLEFT", PAD + column * (WIDE - PAD), -TOP - row * ROW)
  Style.Box(b, "round10", "tile")
  Style.Hover(b, "round10")
  b.Icon = Style.Icon(b, 26)
  b.Icon:SetPoint("LEFT", 8, 0)
  b.Name = Style.Text(b, 12)
  b.Name:SetPoint("TOPLEFT", 42, -6)
  b.Name:SetWidth(WIDE - 2 * PAD - 42 - 56)
  b.Name:SetJustifyH("LEFT")
  b.Name:SetWordWrap(false)
  b.Note = Style.Text(b, 10, "muted")
  b.Note:SetPoint("BOTTOMLEFT", 42, 6)
  b.Toggle = Widgets.Toggle(b)
  b.Toggle:SetPoint("RIGHT", -10, 0)
  b.Toggle:EnableMouse(false) -- the whole line is the button
  b:SetScript("OnClick", Combat.Guard(function()
    PetFood.Turn(b.food)
    ns.BigButton.Refresh()
    FoodList.Fill()
  end))
  Widgets.Tooltip(b, function() return b.Name:GetText(), b.food.saved and WORDS.off or WORDS.on end)
  return b
end

local function note(food)
  local text = ("%d  ·  %s"):format(food.count, WORDS.fills[food.fills])
  return food.why and text .. ", " .. WORDS.why[food.why] or text
end

function FoodList.Fill()
  local f, list = FoodList.frame, PetFood.List()
  for i = 1, math.max(#list, #f.Rows) do
    local food = list[i]
    f.Rows[i] = f.Rows[i] or newRow(f, i)
    local b = f.Rows[i]
    b:SetShown(food ~= nil)
    if food then
      b.food = food
      b.Icon:Set(food.item, nil, "INV_Misc_QuestionMark")
      b.Icon:SetDesaturated(food.saved)
      b.Name:SetText(C_Item.GetItemNameByID(food.item) or "")
      b.Note:SetText(note(food))
      b.Toggle:SetOn(not food.saved)
    end
  end
  f.Help:SetText(#list > 0 and WORDS.help or ns.Game.HasPet() and WORDS.none or WORDS.noPet)
  local columns = math.max(1, math.ceil(#list / COLUMN))
  f:SetSize(WIDE + (columns - 1) * (WIDE - PAD), TOP + math.min(#list, COLUMN) * ROW + PAD - 4)
end

FoodList.Hide = Combat.Guard(function()
  if FoodList.frame then FoodList.frame:Hide() end
end)

FoodList.Toggle = Combat.Guard(function()
  local f = FoodList.frame
  if f and f:IsShown() then return f:Hide() end
  if not f then
    f = Widgets.Window("PressPlayFood", WORDS.title, WIDE)
    f.Rows = {}
    f.Help = Style.Text(f, 11, "muted")
    f.Help:SetPoint("TOPLEFT", PAD, -42)
    FoodList.frame = f
  end
  FoodList.Fill()
  ns.BigButton.PutBeside(f)
  f:Show()
end, true)

function FoodList.Refresh()
  if FoodList.frame and FoodList.frame:IsShown() then FoodList.Fill() end
end

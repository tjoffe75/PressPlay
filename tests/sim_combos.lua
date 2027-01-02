-- Eat and drink with one click, and hiding the small buttons one by one.
local Q, DB, B = ns.SmallButtons, ns.DB, ns.BigButton
local both, water, food = Q.combos[1], Q.list[1], Q.list[2]
local function left() return both:GetAttribute("type1") == "macro" and both:GetAttribute("macrotext1") or both:GetAttribute("type1") end
local function right() return both:GetAttribute("spell2") end
bags[2288], bags[1113] = 20, 14 refresh()
check("both at once", left(), "/use item:2288\n/use item:1113") check("the number that is enough for both", both.count, 14)
check("less food: make food", right(), 597) bags[2288] = 3 refresh() check("less water: make water", right(), 5505)
check("the key does the same", PressPlayKey_meal_use:GetAttribute("macrotext1"), left()) check("and makes the same", PressPlayKey_meal_make:GetAttribute("spell1"), 5505)
local ring = B.looks.circle.frame.Buttons[4]
check("two pictures", ring.Icon.Halves[1]:GetTexture() ~= ring.Icon.Halves[2]:GetTexture(), true)
bags[1113] = nil refresh() check("no food: it still drinks", left(), "/use item:2288") check("zero of both", ring.Count:GetText(), "0")
check("the food half is grey, and only that", ring.Icon.Halves[2]:IsDesaturated() and not ring.Icon.Halves[1]:IsDesaturated(), true)
bags[2288] = nil refresh() check("nothing at all: the click does nothing", left(), nil)
bags[2288], bags[1113] = 20, 14 refresh()
local lines = {} both:GetScript("OnEnter")(both) for i = 1, GameTooltip:NumLines() do lines[i] = _G["GameTooltipTextLeft" .. i]:GetText() end both:GetScript("OnLeave")(both)
check("the tip", table.concat(lines, "|"), "Food and water|Left-click: eat and drink|Right-click: conjure what you have least of")
-- In a trade the single buttons give, and this one is still the player's own.
bags[5350] = 9 trading, partner = true, 1 refresh() check("a trade: still for you", left(), "/use item:2288\n/use item:1113") check("a trade: your number", both.count, 14)
trading = false refresh()
-- Only when both can be had.
local a, b = known[587], known[597] known[587], known[597], bags[1113] = nil, nil, nil refresh() check("no food learned: no button", both:IsShown(), false)
known[587], known[597], bags[1113] = a, b, 14 refresh() check("learned: it comes", both:IsShown(), true)
check("it is on top", both:GetTop() > water:GetTop(), true)
do -- In an arc: all as far from the ring, none over another, and none down where the words are.
  local cx, cy = B.action:GetCenter()
  for _, swap in ipairs({ false, true }) do
    DB.ui.swap = swap B.Dress() local last
    for _, b in ipairs(Q.column) do
      local x, y = b:GetCenter() cx, cy = B.action:GetCenter()
      check("as far away as the others: " .. b.need.key, math.floor(math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2) + 0.5), 73)
      check("on the right side: " .. b.need.key, (x > cx) ~= swap, true)
      if last then check("next to the last one: " .. b.need.key, math.sqrt((x - last[1]) ^ 2 + (y - last[2]) ^ 2) >= 38, true) end
      check("not down at the words: " .. b.need.key, b:GetBottom() >= B.action:GetBottom() - 6, true) last = { x, y }
    end
  end
  DB.ui.swap = false B.Dress()
end
-- Hiding, one at a time, in every look.
ns.Settings.Toggle() openPage("Controls")
local chip = {} for _, c in ipairs(settingsParts()) do if c.hides then chip[c.hides] = c end end
for _, look in ipairs(DB.LOOKS) do
  DB.ui.look = look B.Dress()
  local room = look == "free" and B.looks.free.frame.Small or B.holder -- what they stand in
  local wide, tall = room:GetWidth(), room:GetHeight()
  for key, button in pairs({ meal = both, water = water, food = food }) do
    chip[key]:Click() check(look .. ": hidden " .. key, button:IsShown(), false)
    for _, q in ipairs(B.looks[look].frame.Buttons or {}) do if q.button == button then check(look .. ": and its picture " .. key, q:IsVisible(), false) end end
    local n = 0 for _, other in ipairs({ both, water, food }) do if other:IsShown() then n = n + 1 end end
    check(look .. ": only " .. key, n, 2) check(look .. ": it takes no room", room:GetWidth() < wide or room:GetHeight() < tall, true)
    chip[key]:Click() check(look .. ": back " .. key, button:IsShown(), true)
  end
  check(look .. ": as it was", room:GetWidth() + room:GetHeight(), wide + tall)
end
chip.water:Click() check("hidden, but still kept ready", ns.Needs.One(water.need) ~= nil, true) check("and its key works", PressPlayKey_water_use:GetAttribute("item1"), "item:2288") chip.water:Click()
-- Those who had turned all of them off.
local function load(look) PressPlayDB.hide.quick, PressPlayDB.look = true, look DB.Load() local n = 0 for _ in pairs(DB.class.hidden) do n = n + 1 end return n end
check("all off before, in the bar: it had no meaning", load("bar"), 0) check("all off before, in the ring: all hidden", load("circle"), 4) check("moved only once", DB.ui.hide.quick, nil)
DB.class.hidden = {} DB.ui.look = "bar" DB.ui.y = -330 B.Dress() ns.Settings.Refresh()
report()

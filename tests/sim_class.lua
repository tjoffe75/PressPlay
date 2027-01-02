-- class: each
-- What every class must manage, with nothing but its own folder.
local DB, N, B, Q = ns.DB, ns.Needs, ns.BigButton, ns.SmallButtons
local class = ns.Class
check("its own part is in use", class and class.token, select(2, UnitClass("player")))
for token in pairs(ns.Classes.list) do check("no other class is loaded", token, class.token) end

-- The data: every spell is in the game, and the ranks of one thing have one name.
for _, need in ipairs(class.needs) do
  for _, part in ipairs(need.choices or { need }) do
    local name = {}
    for _, id in ipairs(part.spells or {}) do
      local n = C_Spell.GetSpellName(id)
      check(need.key .. " spell " .. id .. " is in the game", n ~= nil, true)
      if n then name[n] = true end
    end
    local n = 0 for _ in pairs(name) do n = n + 1 end
    if need.kind == "buff" or need.kind == "weapon" then check(need.key .. " " .. part.key .. ": one name for all ranks", n <= 1, true) end
    for _, id in ipairs(part.spells or {}) do known[id] = true end
  end
  if need.costs then bags[need.costs.item] = 5 end
  for _, id in ipairs(need.items or {}) do check(need.key .. " item " .. id .. " is in the game", C_Item.GetItemInfoInstant(id) ~= nil, true) end
  if need.kind == "weapon" and need.items then bags[need.items[#need.items]] = 5 end -- poison to put on
end

for _, need in ipairs(class.needs) do if need.offAtFirst then check(need.key .. ": off from the start", DB.IsOff(need), true) DB.Turn(need) end end

for _, hold in ipairs(class.holds or {}) do
  for _, id in ipairs(hold.spells) do check("hold " .. id .. " is in the game", C_Spell.GetSpellName(id) ~= nil, true) known[id] = true end
end

for _, dot in ipairs(class.dots or {}) do
  for _, id in ipairs(dot.spells) do check("dot " .. id .. " is in the game", nameOf(id) ~= nil, true) known[id] = true end
  for _, id in ipairs(dot.talent or {}) do known[id] = true end
end
check("dots: words for them only when there are any", ns.Dots.Title() ~= nil, class.dots ~= nil)

-- Each thing in turn: the button offers it, and when it is done the next one comes.
local function meet(need, state)
  if need.kind == "buff" then auras[state.spell] = true
  elseif need.kind == "pet" then pet = true
  elseif need.kind == "weapon" then weapons[need.hand] = true marks[need.hand] = need.swap and ns.Choices.Now(need).marks[#ns.Choices.Now(need).marks]
  else
    for i, id in ipairs(need.spells) do if id == state.spell then bags[need.items[i]] = state.want > 1 and state.want or need.want == "amount" and DB.Amount(need.key) or 1 end end
  end
end
DB.ui.look = "bar" B.Dress()
local a = B.action
for i, need in ipairs(class.needs) do
  refresh()
  local states, following = N.Read(class.needs)
  check(need.key .. ": it is next", following and following.key, need.key)
  check(need.key .. ": a part in the bar", states[i] and states[i].key, need.key)
  local kind, id = N.Action(following)
  check(need.key .. ": the big button does it", a:GetAttribute("type1"), kind)
  check(need.key .. ": and nothing else", a:GetAttribute("spell1") or a:GetAttribute("macrotext1"), id)
  if need.kind ~= "weapon" or not need.items then
    local top = false
    for _, part in ipairs(need.choices or { need }) do if part.spells[#part.spells] == id then top = true end end
    check(need.key .. ": in the highest rank", top, true)
  end
  local over
  for _, list in ipairs({ Q.casts, Q.list }) do for _, b in ipairs(list) do if b.need == need then over = b end end end
  check(need.key .. ": its own button in the bar", over and over:IsVisible(), true)
  check(need.key .. ": it does something", over:GetAttribute("type1") ~= nil or over:GetAttribute("type2") ~= nil, true)
  meet(need, following)
end
for _, cell in ipairs(B.looks.bar.frame.Cells) do
  for _, fs in ipairs({ cell:GetRegions() }) do
    if fs.GetStringWidth and cell:IsShown() then check("the word fits its place in the bar: " .. (fs:GetText() or ""), fs:GetStringWidth() <= cell:GetWidth(), true) end
  end
end
refresh()
check("all done: ready", B.label, "Ready")
check("all done: nothing to cast", a:GetAttribute("type1"), nil)

check("dots: made only for a class that has them", ns.Dots.place ~= nil, class.dots ~= nil)

-- What lights up: no name runs into the one beside it.
for _, item in ipairs(ns.Alerts.All()) do
  local look = ns.Alerts.Dress(UIParent, UIParent, item, 1)
  local name, scale = look.Name, look:GetScale()
  check("room for the name: " .. item.name, name:GetWidth() * scale < ns.Alerts.Room(item, 1) and name:GetNumLines() <= 2, true)
  check("the time is under it: " .. item.name, look.Time:GetTop() <= name:GetTop() - name:GetStringHeight() + 1, true)
  look:Hide()
end

-- What it keeps to itself.
DB.class.off[class.needs[1].key] = true
check("turned off for this class", PressPlayDB.classes[class.token].off[class.needs[1].key], true)
for token, other in pairs(PressPlayDB.classes) do
  if token ~= class.token then check("not for " .. token, other.off[class.needs[1].key], nil) end
end
DB.class.off[class.needs[1].key] = nil
local old = DB.Clean({ off = { armor = true }, amounts = { water = 60 } })
check("settings from before: kept for the mage", old.classes.MAGE.off.armor and old.classes.MAGE.amounts.water, 60)
check("and gone from the others", old.off, nil)

-- The settings: everything is there, and on the screen.
ns.Settings.Toggle()
local f = ns.Settings.frame
check("the settings fit", f:GetHeight() * f:GetScale() <= UIParent:GetHeight(), true)
for _, c in ipairs(settingsParts()) do
  for _, b in ipairs(c.Label and { c } or c.Buttons or {}) do
    local text = b.Label:GetText() or ""
    if text ~= "" then check("the words fit: " .. text, b.Label:GetStringWidth() <= b:GetWidth(), true) end
  end
end
-- On each page: nothing sticks out of its box, and no words run into a control.
local function box(r) return r:GetLeft(), r:GetRight(), r:GetBottom(), r:GetTop() end
local seen = 0
local function inside(parent, where)
  local l, r, b, t = box(parent)
  local kids = {}
  for _, c in ipairs({ parent:GetChildren() }) do if c:IsShown() then kids[#kids + 1] = c end end
  for _, c in ipairs(kids) do
    local cl, cr, cb, ct = box(c)
    seen = seen + 1
    check(where .. ": a part is inside its box", cl >= l - 0.5 and cr <= r + 0.5 and cb >= b - 0.5 and ct <= t + 0.5, true)
    inside(c, where)
  end
  for _, fs in ipairs({ parent:GetRegions() }) do
    if fs.GetStringWidth and fs:IsShown() and (fs:GetText() or "") ~= "" and not parent.Label then
      local fl, _, fb, ft = box(fs)
      local fr = fl + fs:GetStringWidth()
      check(where .. ": words inside: " .. fs:GetText(), fl >= l and fr <= r, true)
      for _, c in ipairs(kids) do
        local cl, cr, cb, ct = box(c)
        if cb < ft - 2 and ct > fb + 2 and cl < fr and cr > fl then check(where .. ": words run into a control: " .. fs:GetText(), false, true) end
      end
    end
  end
end
for i, tab in ipairs(f.Tabs.Buttons) do
  tab:Click()
  check("only page " .. i, f.Pages[1]:IsShown() == (i == 1) and f.Pages[2]:IsShown() == (i == 2) and f.Pages[3]:IsShown() == (i == 3), true)
  inside(f, "page " .. i)
end
check("the boxes were looked at", seen > 35, true)
f.Tabs.Buttons[1]:Click()
for _, look in ipairs(DB.LOOKS) do
  DB.ui.look = look B.Dress()
  check(look .. " is shown", B.looks[look].frame:IsVisible(), true)
end
DB.ui.look, DB.ui.y = "bar", -330 auras, bags, pet = {}, {}, false
for _, need in ipairs(class.needs) do if need.kind == "weapon" and need.items then bags[need.items[1]] = 5 weapons[need.hand] = false end end
B.Dress() ns.Settings.Refresh()
-- The procs of the class, if it has any.
for _, item in ipairs(ns.Class.reminders or {}) do
  for _, id in ipairs(item.spells) do check("reminder " .. id .. " is in the game", C_Spell.GetSpellName(id) ~= nil, true) end
  known[(item.talent or item.spells)[1]] = true B.Dress() ns.Game.Shield = function() return 0 end B.EnterCombat()
  if item.quiet then check(item.key .. ": it never says that it is missing", ns.Reminders.Look(item, 2), nil)
  else check(item.key .. ": it reminds", ns.Reminders.Look(item, 2):IsVisible(), true) end
  ns.Game.Shield = function() return 50 end ns.Reminders.Cast(item.spells[1])
  check(item.key .. ": how much is left", ns.ShieldGauge.View(item, "ring", 2).Look.Amount:GetText(), "50") B.LeaveCombat()
end
for _, list in ipairs({ class.warnings or {}, class.extras or {} }) do for _, thing in ipairs(list) do for _, part in ipairs(thing.choices or { thing }) do
  for _, id in ipairs(part.spells) do
    local name = C_Spell.GetSpellName(id) check(thing.key .. " " .. id .. " is in the game", name ~= nil, true)
    if not thing.mixed and not thing.form then check( -- a better form has a name of its own
      thing.key .. " " .. id .. ": one name for all ranks", name, C_Spell.GetSpellName(part.spells[1])) end
  end
end end end
for _, proc in ipairs(ns.Class.procs or {}) do known[proc.talent[1]] = true end B.Dress() -- made when there is a talent for one
local pictures = 0 for group = 1, ns.DB.GROUPS do for _ in pairs(ns.Procs.looks[group] or {}) do pictures = pictures + 1 end end -- a class can start one in another group
check("procs: one picture for each", pictures, #(ns.Class.procs or {}))
for _, proc in ipairs(ns.Class.procs or {}) do check(proc.key .. ": can be found", (proc.auras ~= nil) ~= (proc.longest ~= nil), true) end
report()

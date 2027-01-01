-- class: each
-- What every class must manage, with nothing but its own folder.
local DB, N, B, Q = ns.DB, ns.Needs, ns.Button, ns.Quick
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
  for _, id in ipairs(need.items or {}) do check(need.key .. " item " .. id .. " is in the game", C_Item.GetItemInfoInstant(id) ~= nil, true) end
  if need.kind == "weapon" and need.items then bags[need.items[#need.items]] = 5 end -- poison to put on
end

-- Each thing in turn: the button offers it, and when it is done the next one comes.
local function meet(need, state)
  if need.kind == "buff" then auras[state.spell] = true
  elseif need.kind == "pet" then pet = true
  elseif need.kind == "weapon" then weapons[need.hand] = true
  else
    for i, id in ipairs(need.spells) do if id == state.spell then bags[need.items[i]] = state.want > 1 and state.want or need.want == "amount" and DB.Amount(need.key) or 1 end end
  end
end
DB.ui.look = "bar" B.Dress()
local a = B.action
for i, need in ipairs(class.needs) do
  refresh()
  local states, following = N.Read(class.needs, {})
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
refresh()
check("all done: ready", B.label, "Ready")
check("all done: nothing to cast", a:GetAttribute("type1"), nil)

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
for _, c in ipairs({ f:GetChildren() }) do
  for _, b in ipairs(c.Label and { c } or c.Buttons or {}) do
    local text = b.Label:GetText() or ""
    if text ~= "" then check("the words fit: " .. text, b.Label:GetStringWidth() <= b:GetWidth(), true) end
  end
end
for _, look in ipairs(DB.LOOKS) do
  DB.ui.look = look B.Dress()
  check(look .. " is shown", B.looks[look].frame:IsVisible(), true)
end
DB.ui.look, DB.ui.y = "bar", -330 auras, bags, pet = {}, {}, false
for _, need in ipairs(class.needs) do if need.kind == "weapon" and need.items then bags[need.items[1]] = 5 weapons[need.hand] = false end end
B.Dress() ns.Settings.Refresh()
report()

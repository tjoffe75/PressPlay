local _, ns = ...

-- The small buttons. The looks decide where they are and dress them.
--   list   one for each thing the player can use up, such as water: left-click uses it, right-click makes more
--   combos one for things used together, such as food and water (see Core/Combo.lua)
--   column those two, in the order the ring shows them
--   casts  one for everything else, such as a buff: a click does it. Only the bar has room for those
local Quick = { list = {}, combos = {}, column = {}, casts = {} }
ns.Quick = Quick
local Secure, Needs, Copy, Combo = ns.Secure, ns.Needs, ns.Copy, ns.Combo

local function giveTip(need)
  local level = ns.Trade.Level()
  return need.name, Copy.leftClick:format(Copy.give),
    Copy.rightClick:format(level and Copy.makeFor:format(need.make, level) or need.make)
end

local function useTip(need)
  if not need.parts and ns.Trade.For(need) then return giveTip(need) end
  local With = ns.Keys.With
  return need.name, With(Copy.leftClick:format(need.use), need.key .. "_use"),
    With(Copy.rightClick:format(need.make), need.key .. "_make")
end

local function castTip(need)
  if need.kind ~= "buff" then return need.name, Copy.leftClick:format(need.click or Copy.cast) end
  return need.name, Copy.leftClick:format(need.onOthers and Copy.castTarget or Copy.castSelf),
    Copy.rightClick:format(Copy.castSelf)
end

local function add(list, need, holder, tip)
  local b = Secure.Create(nil, holder)
  b.need, b.count = need, 0
  ns.Widgets.Tooltip(b, function() return tip(need) end)
  ns.Live.Add(b, not need.inCombat and ns.Button.Free or nil):SetIgnoreParentAlpha(need.inCombat == true)
  list[#list + 1] = b
  return b
end

function Quick.Build(holder)
  for _, combo in ipairs(ns.Class.combos or {}) do
    add(Quick.combos, combo, holder, useTip).parts = combo.parts
  end
  for _, need in ipairs(ns.Class.needs) do
    if need.use then add(Quick.list, need, holder, useTip) else add(Quick.casts, need, holder, castTip) end
  end
  for _, list in ipairs({ Quick.combos, Quick.list }) do
    for _, b in ipairs(list) do Quick.column[#Quick.column + 1] = b end
  end
end

function Quick.Title() return ns.Class.small or Copy.showQuick end

-- The small buttons in two groups: what is used together, such as food and water, and the rest.
function Quick.Groups()
  local together, rest = {}, {}
  for _, b in ipairs(Quick.column) do
    local list = b.parts and together or rest
    for _, combo in ipairs(Quick.combos) do
      if tContains(combo.need.of, b.need.key) then list = together end
    end
    list[#list + 1] = b
  end
  return together, rest
end

function Quick.InOrder(restFirst)
  local first, last = Quick.Groups()
  if restFirst then first, last = last, first end
  tAppendAll(first, last)
  return first
end

function Quick.Hidden(key) return ns.DB.class.hidden[key] == true end

local hasUse
function hasUse(b)
  for _, part in ipairs(b.parts or {}) do
    if not hasUse(part) then return false end
  end
  return b.parts ~= nil or (b.spell or b.item or Needs.Best(b.need.spells)) ~= nil
end

-- Has the player a use for it, and not turned it off? Nobody needs a gem button before the first gem
-- is learned.
function Quick.Wanted(b) return not Quick.Hidden(b.need.key) and hasUse(b) end

-- Before another look is put on. It shows the ones it has a place for.
function Quick.Hide()
  for _, b in ipairs(Quick.column) do b:Hide() end
  for _, b in ipairs(Quick.casts) do b:Hide() end
end

-- What is in the bags now. Also in combat, unless the game hides it then.
function Quick.Read()
  for _, b in ipairs(Quick.list) do
    local item, count = Needs.Carried(b.need)
    if count then b.item, b.count = item, count end
  end
  for _, b in ipairs(Quick.combos) do b.count = Combo.Read(b.need) end
end

-- Gives every button what it does. Outside combat only.
function Quick.Refresh()
  Quick.Read()
  for _, b in ipairs(Quick.list) do
    b.spell = Needs.Maker(b.need)
    Secure.Set(b, Secure.LEFT, Needs.User(b.need))
    Secure.Set(b, Secure.RIGHT, "spell", b.spell)
  end
  for _, b in ipairs(Quick.combos) do
    Combo.Plan(b.need)
    Secure.Set(b, Secure.LEFT, "macro", b.need.text)
    Secure.Set(b, Secure.RIGHT, "spell", b.need.spell)
  end
  for _, b in ipairs(Quick.casts) do
    local state = Needs.One(b.need)
    Secure.Set(b, Secure.RIGHT, Needs.Action(state))
    if state and b.need.onOthers then
      Secure.Set(b, Secure.LEFT, Needs.OnTarget(state.spell))
    else
      Secure.Set(b, Secure.LEFT, Needs.Action(state))
    end
  end
end

-- The icon is the thing the next click uses. With none left it is grey, and what can be made.
function Quick.Paint(icon, b)
  if b.parts then
    for i, part in ipairs(b.parts) do Quick.Paint(icon.Halves[i], part) end
    return
  end
  icon:Set(b.item, b.spell or b.need.spells[1], b.need.icon)
  icon:SetDesaturated(b.item == nil)
end

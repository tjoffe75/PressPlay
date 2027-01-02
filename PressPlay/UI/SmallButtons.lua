local _, ns = ...

-- The small buttons. The looks decide where they are and dress them.
--   list   one for each thing the player can use up, such as water: left-click uses it, right-click makes more
--          For a need with swap it puts on the first of the choices, and a right-click the second.
--          With change it calls the pet shown, and a right-click shows the next one
--   combos one for things used together, such as food and water (see Core/Combos.lua)
--   column those two, in the order the ring shows them
--   casts  one for everything else, such as a buff: a click does it. Only the bar has room for those
local SmallButtons = { list = {}, combos = {}, column = {}, casts = {} }
ns.SmallButtons = SmallButtons
local Secure, Needs, Copy, Combos, Choices = ns.Secure, ns.Needs, ns.Copy, ns.Combos, ns.Choices

-- The sorts of buttons in list, by the word a need has for its left-click. Each one has:
--   Tip(need)   the words under the mouse
--   Read(b)     what is there now: b.item and b.count, or b.there. Also in combat
--   Arm(b)      gives the two clicks what they do. Outside combat only
--   Wanted(b), PostClick   optional: has the player a use for it, and what a click does besides
local sorts = { use = {}, swap = {}, change = {} }

local function sortOf(need) return need.use and sorts.use or need.swap and sorts.swap or need.change and sorts.change end

local function giveTip(need)
  local level = ns.Trade.Level()
  return need.name, Copy.leftClick:format(Copy.give),
    Copy.rightClick:format(level and Copy.makeFor:format(need.make, level) or need.make)
end

function sorts.use.Tip(need)
  if not need.parts and ns.Trade.For(need) then return giveTip(need) end
  local With = ns.Keys.With
  local use = need.onTarget and Copy.useTarget:format(need.use) or need.use
  return need.name, With(Copy.leftClick:format(use), need.key .. "_use"),
    With(Copy.rightClick:format(need.make), need.key .. "_make")
end

function sorts.use.Read(b)
  local item, count = Needs.Carried(b.need)
  if count then b.item, b.count = item, count end
end

function sorts.use.Arm(b)
  Secure.Set(b, Secure.LEFT, Needs.User(b.need))
  Secure.Set(b, Secure.RIGHT, "spell", b.spell)
end

function sorts.swap.Tip(need)
  local lines = {}
  for i, text in ipairs({ Copy.leftClick, Copy.rightClick }) do
    local choice = need.choices[i]
    if Needs.Best(choice.spells) then
      lines[i] = ns.Keys.With(text:format(need.swap .. " " .. choice.name), need.key .. "_" .. choice.key)
    else
      lines[i] = Copy.notLearned:format(choice.name)
    end
  end
  return need.name, lines[1], lines[2]
end

function sorts.swap.Read(b) b.there = ns.Weapon.On(b.need) == Choices.Now(b.need) end

function sorts.swap.Arm(b)
  for i = Secure.LEFT, Secure.RIGHT do
    local kind, id = ns.Weapon.Step(b.need, b.need.choices[i])
    Secure.Set(b, i, kind, id)
  end
end

function sorts.change.Tip(need)
  local now, next = Choices.Now(need), Choices.Next(need)
  return need.name, ns.Keys.With(Copy.leftClick:format(need.change .. " " .. now.name), need.key .. "_" .. now.key),
    next and Copy.rightClick:format(Copy.changeTo:format(next.name))
end

function sorts.change.Read(b) b.there = Choices.IsOut(b.need) end
function sorts.change.Arm(b) Secure.Set(b, Secure.LEFT, "spell", b.spell) end
function sorts.change.Wanted(b) return Choices.Next(b.need) ~= nil end

-- The next pet is shown. Nothing is cast, so the game has no part in it.
function sorts.change.PostClick(b, mouse, down)
  local next = mouse == "RightButton" and not down and ns.Button.Free() and Choices.Next(b.need)
  if not next then return end
  ns.DB.char.choice[b.need.key] = next.key
  ns.Button.Refresh()
  if ns.Settings.IsOpen() then ns.Settings.Refresh() end
  if b:IsMouseOver() then b:GetScript("OnEnter")(b) end
end

local function castTip(need)
  if need.kind ~= "buff" then return need.name, Copy.leftClick:format(need.click or Copy.cast) end
  return need.name, Copy.leftClick:format(need.onOthers and Copy.castTarget or Copy.castSelf),
    Copy.rightClick:format(Copy.castSelf)
end

local function add(list, need, holder, tip)
  local b = Secure.Create(nil, holder)
  b.need = need
  ns.Widgets.Tooltip(b, function() return tip(need) end)
  ns.Feedback.Add(b, not need.inCombat and ns.Button.Free or nil):SetIgnoreParentAlpha(need.inCombat == true)
  list[#list + 1] = b
  return b
end

function SmallButtons.Build(holder)
  for _, combo in ipairs(ns.Class.combos or {}) do
    add(SmallButtons.combos, combo, holder, sorts.use.Tip).parts = combo.parts
  end
  for _, need in ipairs(ns.Class.needs) do
    local sort = sortOf(need)
    if sort then
      local b = add(SmallButtons.list, need, holder, sort.Tip)
      b.sort = sort
      if sort.PostClick then b:SetScript("PostClick", sort.PostClick) end
    else
      add(SmallButtons.casts, need, holder, castTip)
    end
  end
  for _, list in ipairs({ SmallButtons.combos, SmallButtons.list }) do
    for _, b in ipairs(list) do SmallButtons.column[#SmallButtons.column + 1] = b end
  end
end

function SmallButtons.Title() return ns.Class.small or Copy.smallButtons end

-- The small buttons in two groups: what is used together, such as food and water, and the rest.
function SmallButtons.Groups()
  local together, rest = {}, {}
  for _, b in ipairs(SmallButtons.column) do
    local list = b.parts and together or rest
    for _, combo in ipairs(SmallButtons.combos) do
      if tContains(combo.need.of, b.need.key) then list = together end
    end
    list[#list + 1] = b
  end
  return together, rest
end

function SmallButtons.InOrder(restFirst)
  local first, last = SmallButtons.Groups()
  if restFirst then first, last = last, first end
  tAppendAll(first, last)
  return first
end

function SmallButtons.Hidden(key) return ns.DB.class.hidden[key] == true end

local hasUse
function hasUse(b)
  for _, part in ipairs(b.parts or {}) do
    if not hasUse(part) then return false end
  end
  if b.sort and b.sort.Wanted then return b.sort.Wanted(b) end
  return b.parts ~= nil or (b.spell or b.item or Needs.Best(Needs.Spells(b.need))) ~= nil
end

-- Has the player a use for it, and not turned it off? Nobody needs a gem button before the first gem
-- is learned.
function SmallButtons.Wanted(b) return not SmallButtons.Hidden(b.need.key) and hasUse(b) end

-- Before another look is put on. It shows the ones it has a place for.
function SmallButtons.Hide()
  for _, b in ipairs(SmallButtons.column) do b:Hide() end
  for _, b in ipairs(SmallButtons.casts) do b:Hide() end
end

-- What is in the bags now. Also in combat, unless the game hides it then.
function SmallButtons.Read()
  for _, b in ipairs(SmallButtons.list) do b.sort.Read(b) end
  for _, b in ipairs(SmallButtons.combos) do b.count = Combos.Read(b.need) end
end

-- Gives every button what it does. Outside combat only.
function SmallButtons.Refresh()
  SmallButtons.Read()
  for _, b in ipairs(SmallButtons.list) do
    b.spell = Needs.Maker(b.need)
    b.sort.Arm(b)
  end
  for _, b in ipairs(SmallButtons.combos) do
    Combos.Plan(b.need)
    Secure.Set(b, Secure.LEFT, "macro", b.need.text)
    Secure.Set(b, Secure.RIGHT, "spell", b.need.spell)
  end
  for _, b in ipairs(SmallButtons.casts) do
    local state = Needs.One(b.need)
    Secure.Set(b, Secure.RIGHT, Needs.Action(state))
    if state and b.need.onOthers then
      Secure.Set(b, Secure.LEFT, Needs.OnTarget(state.spell))
    else
      Secure.Set(b, Secure.LEFT, Needs.Action(state))
    end
  end
end

-- The icon is the thing the next click uses. With none left it is grey, and what can be made. For a need with swap it
-- or change it is the one chosen, grey while it is not there.
function SmallButtons.Paint(icon, b)
  if b.parts then
    for i, part in ipairs(b.parts) do SmallButtons.Paint(icon.Halves[i], part) end
    return
  end
  icon:Set(b.item, b.spell or Needs.Spells(b.need)[1], b.need.icon)
  icon:SetDesaturated(not (b.item or b.there))
end

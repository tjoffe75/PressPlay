local _, ns = ...

-- The small buttons. The looks decide where they are and dress them.
--   list   one for each thing the player can use up, such as water: left-click uses it, right-click makes more
--          For a need with swap it puts on the first of the choices, and a right-click the second.
--          With change it calls the pet shown, and a right-click shows the next one
--          With revive it calls the pet or revives it, and a right-click always revives
--   combos one for things used together, such as food and water (see Core/Combos.lua)
--   extras one for each spell a class wants there, such as one with a long cooldown: a click casts it, and it is grey
--          until it can be cast again. A class lists them:
--            extras = { { key, name, short, icon, spells, onOthers, inCombat }, .. }   onOthers: cast on the target with a
--            left-click, and on the player with a right-click
--          With choices in place of spells it has two of them, one for each click. The player picks which
--          With form = true it is a form or a stance, and has a ring while the player is in it
--          With sort = "name" it does what the class has made for it with SmallButtons.AddSort(name, sort)
--   column those three, in the order the ring shows them
--   casts  one for everything else, such as a buff: a click does it. Only the bar has room for those
local SmallButtons = { list = {}, combos = {}, extras = {}, column = {}, casts = {} }
ns.SmallButtons = SmallButtons
local Secure, Needs, Copy, Combos, Choices = ns.Secure, ns.Needs, ns.Copy, ns.Combos, ns.Choices

-- The sorts of buttons in list, by the word a need has for its left-click. Each one has:
--   Tip(need)   the words under the mouse
--   Read(b)     what is there now: b.item and b.count, or b.there. b.mark is a color for how it is. Also in combat
--   Arm(b)      gives the two clicks what they do. Outside combat only
--   Wanted(b), PostClick   optional: has the player a use for it, and what a click does besides
local sorts = { use = {}, swap = {}, change = {}, revive = {}, cast = {}, pair = {}, form = {} }

function SmallButtons.AddSort(name, sort) sorts[name] = sort end

local function sortOf(need)
  return need.use and sorts.use or need.swap and sorts.swap or need.change and sorts.change or need.revive and sorts.revive
end

local function giveTip(need)
  local level = ns.Trade.Level()
  return need.name, Copy.leftClick:format(Copy.give),
    Copy.rightClick:format(level and Copy.makeFor:format(need.make, level) or need.make)
end

function sorts.use.Tip(need)
  if not need.parts and ns.Trade.For(need) then return giveTip(need) end
  local With = ns.Keys.With
  local use = need.onTarget and Copy.useTarget:format(need.use) or need.use
  local who, left = ns.Given.Now(need)
  return need.name, With(Copy.leftClick:format(use), need.key .. "_use"),
    With(Copy.rightClick:format(need.make), need.key .. "_make"), who and Copy.hasIt:format(who, left)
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
  local next = mouse == "RightButton" and not down and ns.BigButton.Free() and Choices.Next(b.need)
  if not next then return end
  ns.DB.char.choice[b.need.key] = next.key
  ns.BigButton.Refresh()
  if ns.Settings.IsOpen() then ns.Settings.Refresh() end
  if b:IsMouseOver() then b:GetScript("OnEnter")(b) end
end

function sorts.revive.Tip(need)
  return need.name, ns.Keys.With(Copy.leftClick:format(Copy.callPet), need.key), Copy.rightClick:format(Copy.revivePet)
end

function sorts.revive.Read(b) b.there = ns.Game.HasPet() and not ns.Game.PetDead() end

function sorts.revive.Arm(b)
  Secure.Set(b, Secure.LEFT, Needs.CallPet(b.need))
  Secure.Set(b, Secure.RIGHT, "spell", (Needs.Best(b.need.revive)))
end

function sorts.cast.Tip(need)
  local With = ns.Keys.With
  if not need.onOthers then return need.name, With(Copy.leftClick:format(Copy.cast), need.key) end
  return need.name, With(Copy.leftClick:format(Copy.castTarget), need.key), Copy.rightClick:format(Copy.castSelf)
end

-- The game does not say when the time is over, so it is looked at again then.
function sorts.cast.Read(b)
  local spell = Needs.Best(b.need.spells)
  local left = spell and ns.Game.Cooling(spell)
  b.there = not left
  ns.Later.Look(b, left, ns.BigButton.Refresh)
end

function sorts.cast.Arm(b)
  if b.need.onOthers then
    Secure.Set(b, Secure.LEFT, Needs.OnTarget(b.spell))
    Secure.Set(b, Secure.RIGHT, "spell", b.spell, "player")
  else
    Secure.Set(b, Secure.LEFT, "spell", b.spell, "player")
  end
end

function sorts.pair.Tip(need)
  local lines = {}
  for i, choice in ipairs({ Choices.Pair(need) }) do
    local what = Copy.castThis:format(C_Spell.GetSpellName(choice.spells[1]) or choice.name)
    lines[i] = ns.Keys.With((i == 1 and Copy.leftClick or Copy.rightClick):format(what), need.key .. "_" .. i)
  end
  return need.name, lines[1], lines[2]
end

function sorts.pair.Read(b) b.there = true end

function sorts.pair.Arm(b)
  for i = Secure.LEFT, Secure.RIGHT do
    local choice = select(i, Choices.Pair(b.need))
    Secure.Set(b, i, "spell", choice and Needs.Best(choice.spells), "player")
  end
end

sorts.form.Tip, sorts.form.Arm = sorts.cast.Tip, sorts.cast.Arm

-- As it was when the game does not tell.
function sorts.form.Read(b)
  b.there = true
  local spell = Needs.Best(b.need.spells)
  local on = spell and ns.Game.InForm(spell)
  if on ~= nil then b.mark = on and "accent" or nil end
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
  ns.Feedback.Add(b, not need.inCombat and ns.BigButton.Free or nil):SetIgnoreParentAlpha(need.inCombat == true)
  list[#list + 1] = b
  return b
end

local function extraSort(extra)
  return sorts[extra.sort] or extra.choices and sorts.pair or extra.form and sorts.form or sorts.cast
end

local function addSorted(list, need, holder, sort)
  local b = add(list, need, holder, sort.Tip)
  b.sort = sort
  if sort.PostClick then b:SetScript("PostClick", sort.PostClick) end
end

function SmallButtons.Build(holder)
  for _, combo in ipairs(ns.Class.combos or {}) do
    add(SmallButtons.combos, combo, holder, sorts.use.Tip).parts = combo.parts
  end
  for _, need in ipairs(ns.Class.needs) do
    local sort = sortOf(need)
    if sort then
      addSorted(SmallButtons.list, need, holder, sort)
    else
      add(SmallButtons.casts, need, holder, castTip)
    end
  end
  for _, extra in ipairs(ns.Class.extras or {}) do
    addSorted(SmallButtons.extras, extra, holder, extraSort(extra))
  end
  for _, list in ipairs({ SmallButtons.combos, SmallButtons.list, SmallButtons.extras }) do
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
  for _, b in ipairs(SmallButtons.extras) do b.sort.Read(b) end
  for _, b in ipairs(SmallButtons.combos) do b.count = Combos.Read(b.need) end
end

-- After a cast of the player. The game tells a moment later that the spell waits.
function SmallButtons.Cast(spell)
  if ns.Game.IsSecret(spell) then return end
  for _, b in ipairs(SmallButtons.extras) do
    if b.need.spells and tContains(b.need.spells, spell) then C_Timer.After(0.2, ns.BigButton.Refresh) end
  end
end

-- Gives every button what it does. Outside combat only.
function SmallButtons.Refresh()
  SmallButtons.Read()
  for _, b in ipairs(SmallButtons.list) do
    b.spell = Needs.Maker(b.need)
    b.sort.Arm(b)
  end
  for _, b in ipairs(SmallButtons.extras) do
    b.spell = Needs.Best(Needs.Spells(b.need))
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

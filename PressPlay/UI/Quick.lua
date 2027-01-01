local _, ns = ...

-- The small buttons. The looks decide where they are and dress them.
--   list   one for each thing the player can use up, such as water: left-click uses it, right-click makes more
--   casts  one for everything else, such as a buff: a click does it. Only the bar has room for those
local Quick = { list = {}, casts = {} }
ns.Quick = Quick
local Secure, Needs, Copy = ns.Secure, ns.Needs, ns.Copy

local function giveTip(need)
  local level = ns.Trade.Level()
  return need.name, Copy.leftClick:format(Copy.give), not ns.DB.class.noRight.make
    and Copy.rightClick:format(level and Copy.makeFor:format(need.make, level) or need.make) or nil
end

local function useTip(need)
  if ns.Trade.For(need) then return giveTip(need) end
  local With = ns.Keys.With
  return need.name, With(Copy.leftClick:format(need.use), need.key .. "_use"),
    not ns.DB.class.noRight.make and With(Copy.rightClick:format(need.make), need.key .. "_make") or nil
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
  ns.Widgets.Live(b, not need.inCombat and ns.Button.Free or nil):SetIgnoreParentAlpha(need.inCombat == true)
  list[#list + 1] = b
end

function Quick.Build(holder)
  for _, need in ipairs(ns.Class.needs) do
    if need.use then add(Quick.list, need, holder, useTip) else add(Quick.casts, need, holder, castTip) end
  end
end

-- Has the player a use for it, and not turned it off? Nobody needs a gem button before the first gem
-- is learned.
function Quick.Wanted(b) return not ns.DB.ui.hide.quick and (b.spell or b.item or Needs.Best(b.need.spells)) ~= nil end

-- Before another look is put on. It shows the ones it has a place for.
function Quick.Hide()
  for _, b in ipairs(Quick.list) do b:Hide() end
  for _, b in ipairs(Quick.casts) do b:Hide() end
end

-- What is in the bags now. Also in combat, unless the game hides it then.
function Quick.Read()
  for _, b in ipairs(Quick.list) do
    local item, count = Needs.Carried(b.need)
    if count then b.item, b.count = item, count end
  end
end

-- Gives every button what it does. Outside combat only.
function Quick.Refresh()
  Quick.Read()
  for _, b in ipairs(Quick.list) do
    b.spell = Needs.Maker(b.need)
    Secure.Set(b, Secure.LEFT, Needs.User(b.need))
    Secure.Set(b, Secure.RIGHT, "spell", not ns.DB.class.noRight.make and b.spell or nil)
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
  icon:Set(b.item, b.spell or b.need.spells[1], b.need.icon)
  icon:SetDesaturated(b.item == nil)
end

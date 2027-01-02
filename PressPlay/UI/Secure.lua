local _, ns = ...

-- Buttons that cast or use something. Made and changed in one place, because the game is strict
-- about them.
local Secure = { LEFT = 1, RIGHT = 2 }
ns.Secure = Secure

local HOLDS = { spell = "spell", item = "item", macro = "macrotext" } -- where the game looks for each kind

function Secure.Create(name, parent)
  local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
  -- Both, so that the player's own "cast on key down" setting decides.
  b:RegisterForClicks("AnyUp", "AnyDown")
  b.does = { {}, {} } -- what each mouse button does now
  return b
end

local function aim(button, on)
  local bag, slot = strsplit(" ", on or "")
  button:SetAttribute("target-bag", tonumber(bag))
  button:SetAttribute("target-slot", tonumber(slot))
end

-- What one mouse button does. kind is "spell", "item", "slot", where id is "bag slot", or "macro", where id
-- is the text. An item in a slot goes into the trade while that window is open. Without an id
-- the click does nothing. on: optional, the "bag slot" of the thing a spell is cast on, for one of the two mouse buttons.
-- Nearly every call changes nothing, and then the game is left alone.
-- Outside combat only.
function Secure.Set(button, mouse, kind, id, unit, on)
  if id == nil then kind, unit, on = nil, nil, nil end
  local now = button.does[mouse]
  if now.kind == kind and now.id == id and now.unit == unit and now.on == on then return end
  local does, value = kind, id
  if kind == "item" then value = "item:" .. id elseif kind == "slot" then does = "item" end
  button:SetAttribute("type" .. mouse, does)
  for what, attribute in pairs(HOLDS) do
    button:SetAttribute(attribute .. mouse, what == does and value or nil)
  end
  button:SetAttribute("unit" .. mouse, unit)
  if on ~= now.on then aim(button, on) end
  now.kind, now.id, now.unit, now.on = kind, id, unit, on
end

-- A list that opens at a right-click on a button, also in combat. Then only these words may do it: the game runs them itself,
-- and our code is not allowed to. self is the button that was pressed, and owner the home of all the lists.

-- One is open at a time, and it closes when the mouse has been away from it for a second.
Secure.OPEN = [[
  if button ~= "RightButton" then return end
  if down then return false end
  local menu = self:GetFrameRef("menu")
  if open and open ~= menu then open:Hide() end
  open = menu
  if menu:IsShown() then
    menu:Hide()
    return false
  end
  menu:Show()
  menu:RegisterAutoHide(1)
  menu:AddToAutoHide(self)
  return false
]]

-- After a click in the list has cast, the button casts the same from then on.
Secure.PICKED = [[
  if button ~= "LeftButton" or down then return end
  local opener = self:GetFrameRef("opener")
  opener:SetAttribute("type1", "spell")
  opener:SetAttribute("spell1", self:GetAttribute("spell1"))
  opener:GetFrameRef("menu"):Hide()
]]

-- The frame that all lists which close each other belong to.
function Secure.MenuHome(parent) return CreateFrame("Frame", nil, parent, "SecureHandlerBaseTemplate") end

-- Its size and place are up to the caller, outside combat.
function Secure.AddMenu(home, button)
  local menu = CreateFrame("Frame", nil, button, "SecureHandlerBaseTemplate")
  menu:SetFrameStrata("DIALOG")
  menu:EnableMouse(true)
  menu:Hide()
  button.home = home
  SecureHandlerSetFrameRef(button, "menu", menu)
  SecureHandlerWrapScript(button, "OnClick", home, Secure.OPEN)
  return menu
end

-- pick: a button made with Secure.Create, in the list of the other one. picked() is called after a click on it.
function Secure.AddPick(pick, button, picked)
  pick.home, pick.isPick = button.home, true
  SecureHandlerSetFrameRef(pick, "opener", button)
  SecureHandlerWrapScript(pick, "OnClick", button.home, "return nil, true", Secure.PICKED)
  pick:SetScript("PostClick", function(_, mouse, down)
    if mouse ~= "LeftButton" or down then return end
    button.does[Secure.LEFT] = CopyTable(pick.does[Secure.LEFT]) -- or the next Set would not know
    picked()
  end)
end

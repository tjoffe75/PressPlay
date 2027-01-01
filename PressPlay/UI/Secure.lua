local _, ns = ...

-- Buttons that cast or use something. Made and changed in one place, because the game is strict
-- about them.
local Secure = { LEFT = 1, RIGHT = 2 }
ns.Secure = Secure

function Secure.Create(name, parent)
  local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
  -- Both, so that the player's own "cast on key down" setting decides.
  b:RegisterForClicks("AnyUp", "AnyDown")
  b.does = { {}, {} } -- what each mouse button does now
  return b
end

-- What one mouse button does. kind is "spell", "item" or "macro", where id is the text. Without an id
-- the click does nothing. Nearly every call changes nothing, and then the game is left alone.
-- Outside combat only.
function Secure.Set(button, mouse, kind, id, unit)
  if id == nil then kind, unit = nil, nil end
  local now = button.does[mouse]
  if now.kind == kind and now.id == id and now.unit == unit then return end
  button:SetAttribute("type" .. mouse, kind)
  button:SetAttribute("spell" .. mouse, kind == "spell" and id or nil)
  button:SetAttribute("item" .. mouse, kind == "item" and "item:" .. id or nil)
  button:SetAttribute("macrotext" .. mouse, kind == "macro" and id or nil)
  button:SetAttribute("unit" .. mouse, unit)
  now.kind, now.id, now.unit = kind, id, unit
end

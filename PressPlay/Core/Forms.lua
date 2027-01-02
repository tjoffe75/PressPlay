local _, ns = ...

-- Which form, or stance, the player is in. A class lists its forms among its extras, with form = true, and here each
-- goes by its key. In a form that is not in the list, and in none at all, it is "none".
local Forms = { NONE = "none" }
ns.Forms = Forms

local function extras() return ns.Class.extras or {} end

function Forms.Any()
  for _, extra in ipairs(extras()) do
    if extra.form then return true end
  end
  return false
end

-- Is the player in this one, in any of its ranks? Nil when the game does not tell.
local function isIn(extra)
  local told
  for _, spell in ipairs(extra.spells) do
    local is = ns.Game.InForm(spell)
    if is then return true end
    if is == false then told = false end
  end
  return told
end

-- As it was when the game does not tell.
local last = Forms.NONE
function Forms.Now()
  local told = not Forms.Any()
  for _, extra in ipairs(extras()) do
    local is = extra.form and isIn(extra)
    if is then
      last = extra.key
      return last
    end
    told = told or extra.form and is == false
  end
  if told then last = Forms.NONE end
  return last
end

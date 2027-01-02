local _, ns = ...

-- Key bindings. Each key has a small button nobody sees, so that it works also when the windows are
-- closed and the buttons on the screen are hidden. The player chooses the keys in the game's own menu.
local Keys = { list = {} }
ns.Keys = Keys
local Secure, Needs, Copy = ns.Secure, ns.Needs, ns.Copy

local function binding(id) return "CLICK PressPlayKey_" .. id .. ":LeftButton" end

-- The small buttons with spells of their own.
local function addExtras(add)
  for _, extra in ipairs(ns.Class.extras or {}) do
    for i, word in ipairs(extra.choices and { Copy.firstOne, Copy.secondOne } or {}) do
      add(extra.key .. "_" .. i, word:format(extra.name), function()
        local choice = select(i, ns.Choices.Pair(extra))
        return "spell", choice and Needs.Best(choice.spells), "player"
      end)
    end
    if extra.spells and not extra.sort then -- the class adds the key of its own sort
      add(extra.key, Copy.keyItem:format(Copy.castKey, extra.name), function()
        local spell = Needs.Best(extra.spells)
        if extra.onOthers then return Needs.OnTarget(spell) end
        return "spell", spell, "player"
      end)
    end
  end
end

-- Everything the class can have on a key: { id, name, read }. read gives a kind and an id for Secure.Set.
local function actions()
  local list = {}
  local function add(id, name, read) list[#list + 1] = { id = id, name = name, read = read } end
  for _, need in ipairs(ns.Class.needs) do
    if need.use then
      local function name(word) return Copy.keyItem:format(Copy.Capital(word), need.name) end
      add(need.key .. "_make", name(need.make), function() return "spell", Needs.Maker(need) end)
      add(need.key .. "_use", name(need.use), function() return Needs.User(need) end)
    end
  end
  for _, need in ipairs(ns.Class.needs) do
    if need.revive then add(need.key, Copy.Capital(Copy.callPet), function() return Needs.CallPet(need) end) end
    local word = need.swap or need.change
    for _, choice in ipairs(word and need.choices or {}) do
      add(need.key .. "_" .. choice.key, Copy.keyItem:format(Copy.Capital(word), choice.name), function()
        if need.swap then return ns.Weapon.Step(need, choice) end
        return "spell", (Needs.Best(choice.spells))
      end)
    end
  end
  addExtras(add)
  for _, combo in ipairs(ns.Class.combos or {}) do
    add(combo.key .. "_make", Copy.Capital(combo.make), function() return "spell", combo.spell end)
    add(combo.key .. "_use", Copy.Capital(combo.use), function() return "macro", combo.text end)
  end
  ns.Classes.Tell("Keys", add)
  return list
end

-- For a button that has a key binding of its own: its words in the menu. Gives back the name the button must have.
function Keys.Name(id, text)
  _G["BINDING_NAME_" .. binding(id)] = text
  return "PressPlayKey_" .. id
end

function Keys.Build(holder)
  for i, action in ipairs(actions()) do
    local b = Secure.Create(Keys.Name(action.id, action.name), holder)
    b.read = action.read
    Keys.list[i] = b
  end
end

-- Outside combat only.
function Keys.Refresh()
  for _, b in ipairs(Keys.list) do
    Secure.Set(b, Secure.LEFT, b.read())
  end
end

-- The text with its key after it, when it has one.
function Keys.With(text, id)
  local key = GetBindingKey(binding(id))
  return key and ("%s  |cffffd100%s|r"):format(text, GetBindingText(key)) or text
end

-- Opens the game's own menu for key bindings.
Keys.Open = ns.Combat.Guard(function()
  ns.Settings.Hide()
  local menu = _G.Settings
  if not (menu and menu.OpenToCategory and menu.KEYBINDINGS_CATEGORY_ID
    and pcall(menu.OpenToCategory, menu.KEYBINDINGS_CATEGORY_ID, Copy.title)) then
    ns.Print(Copy.keysWhere)
  end
end, true)

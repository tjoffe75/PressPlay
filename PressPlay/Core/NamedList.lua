local _, ns = ...

-- Things of the player's own that have a name, such as profiles and themes: made, renamed and deleted, never two with the
-- same name. They are saved for the account, each with an id that is never used again, so that nobody who had a deleted
-- one gets another instead.
--   key, last  where in PressPlayDB the list and the last id are
--   most       how many there can be, with the fixed ones
--   fixed()    { name, id } of those that are always there
--   clean(item, account)  mends one that is loaded, and gives nil for one that cannot be used
-- account is given while the saved settings are being checked. After that it is the one in use.
local LETTERS = 20

-- A name as it is saved. A line would be read as a color by the game.
local function tidy(name) return type(name) == "string" and name:gsub("|", ""):match("^%s*(.-)%s*$") or "" end

function ns.NamedList(key, last, most, fixed, clean)
  local list = { MOST = most, LETTERS = LETTERS }

  local function usable(item, account)
    return type(item) == "table" and type(item.id) == "number" and item.id > 0 and tidy(item.name) ~= ""
      and clean(item, account) ~= nil
  end

  -- What is none of them is left out.
  function list.Clean(account)
    local good, highest, seen = {}, 0, {}
    for _, item in ipairs(type(account[key]) == "table" and account[key] or {}) do
      if usable(item, account) and not seen[item.id] then
        seen[item.id], highest, item.name = true, math.max(highest, item.id), tidy(item.name)
        good[#good + 1] = item
      end
    end
    account[key] = good
    account[last] = math.max(highest, type(account[last]) == "number" and account[last] or 0)
  end

  function list.Find(id, account)
    for i, item in ipairs((account or ns.DB.account)[key]) do
      if item.id == id then return item, i end
    end
  end

  -- { name, id } of each, the fixed ones first.
  function list.List()
    local all = fixed()
    for _, item in ipairs(ns.DB.account[key]) do all[#all + 1] = { item.name, item.id } end
    return all
  end

  function list.IsFull() return #list.List() >= most end

  -- Can it have this name? id: the one that is to be given it, nil for a new one.
  function list.IsFree(name, id)
    name = tidy(name):lower()
    for _, one in ipairs(list.List()) do
      if one[2] ~= id and one[1]:lower() == name then return false end
    end
    return true
  end

  function list.IsName(name, id) return tidy(name) ~= "" and list.IsFree(name, id) end

  -- Gives back its id, or nil when there is no room or the name will not do.
  function list.Add(name, item)
    if list.IsFull() or not list.IsName(name) then return end
    local account = ns.DB.account
    item.id, item.name = account[last] + 1, tidy(name)
    account[last] = item.id
    tinsert(account[key], clean(item, account))
    return item.id
  end

  function list.Rename(id, name)
    local item = list.Find(id)
    if item and list.IsName(name, id) then item.name = tidy(name) end
  end

  function list.Delete(id)
    local _, i = list.Find(id)
    if i then table.remove(ns.DB.account[key], i) end
  end

  return list
end

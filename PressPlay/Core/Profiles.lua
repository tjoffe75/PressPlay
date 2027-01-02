local _, ns = ...

-- Profiles: how PressPlay looks, where it is and what it shows, under a name. Each character remembers the one it uses, and
-- several can share one. What to keep ready is no part of it: that goes with the class.
-- "Default" is what is saved in PressPlayDB itself, as it was before there were profiles. The others are in
-- PressPlayDB.profiles, each with an id that is never used again: a character whose profile is gone gets Default.
local Profiles = { DEFAULT = 0, MOST = 10, LETTERS = 20 }
ns.Profiles = Profiles
local DB, Copy = ns.DB, ns.Copy

-- What lies beside the settings of a profile, and is never copied or reset with them.
local BESIDE = { id = true, name = true, classes = true, profiles = true, lastProfile = true, amount = true }

-- A name as it is saved. A line would be read as a color by the game.
local function tidy(name) return type(name) == "string" and name:gsub("|", ""):match("^%s*(.-)%s*$") or "" end

-- Called by DB.Clean. What is no profile is left out.
function Profiles.Clean(s)
  local clean, last, seen = {}, 0, {}
  for _, p in ipairs(type(s.profiles) == "table" and s.profiles or {}) do
    local id = type(p) == "table" and type(p.id) == "number" and p.id > 0 and p.id
    if id and not seen[id] and tidy(p.name) ~= "" then
      seen[id], last, p.name = true, math.max(last, id), tidy(p.name)
      clean[#clean + 1] = DB.CleanLook(p)
    end
  end
  s.profiles = clean
  s.lastProfile = math.max(last, type(s.lastProfile) == "number" and s.lastProfile or 0)
end

local function find(id)
  for i, p in ipairs(DB.account.profiles) do
    if p.id == id then return p, i end
  end
end

-- The id of the one this character uses.
function Profiles.Id() return find(DB.char.profile) and DB.char.profile or Profiles.DEFAULT end

function Profiles.Use(id)
  DB.char.profile = find(id) and id or nil
  DB.ui = find(id) or DB.account
end

-- { name, id } of each, Default first.
function Profiles.List()
  local list = { { Copy.profileDefault, Profiles.DEFAULT } }
  for _, p in ipairs(DB.account.profiles) do list[#list + 1] = { p.name, p.id } end
  return list
end

function Profiles.IsFull() return #DB.account.profiles + 1 >= Profiles.MOST end

-- Can it have this name? id: the one that is to be given it, nil for a new one.
function Profiles.IsFree(name, id)
  name = tidy(name):lower()
  for _, p in ipairs(Profiles.List()) do
    if p[2] ~= id and p[1]:lower() == name then return false end
  end
  return true
end

function Profiles.IsName(name, id) return tidy(name) ~= "" and Profiles.IsFree(name, id) end

-- from: the id of the one to copy. Without it the new one is as for a new player. Gives back its id.
function Profiles.New(name, from)
  if Profiles.IsFull() or not Profiles.IsName(name) then return end
  local p = {}
  for key, value in pairs(from and (find(from) or DB.account) or {}) do
    if not BESIDE[key] then
      p[key] = value
      if type(value) == "table" then
        p[key] = {}
        for k, v in pairs(value) do p[key][k] = v end
      end
    end
  end
  p.id, p.name = DB.account.lastProfile + 1, tidy(name)
  DB.account.lastProfile = p.id
  tinsert(DB.account.profiles, DB.CleanLook(p))
  return p.id
end

function Profiles.Rename(id, name)
  local p = find(id)
  if p and Profiles.IsName(name, id) then p.name = tidy(name) end
end

function Profiles.Delete(id)
  local _, i = find(id)
  if i then table.remove(DB.account.profiles, i) end
  Profiles.Use(DB.char.profile)
end

-- The one in use, as for a new player. It keeps its name.
function Profiles.Reset()
  for key in pairs(DB.ui) do
    if not BESIDE[key] then DB.ui[key] = nil end
  end
  DB.CleanLook(DB.ui)
end

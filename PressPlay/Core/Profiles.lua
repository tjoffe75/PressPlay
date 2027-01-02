local _, ns = ...

-- Profiles: how PressPlay looks, where it is and what it shows, under a name. Each character remembers the one it uses, and
-- several can share one. What to keep ready is no part of it: that goes with the class.
-- "Default" is what is saved in PressPlayDB itself, as it was before there were profiles. The others are in
-- PressPlayDB.profiles (see Core/NamedList.lua). A character whose profile is gone gets Default.
local DB, Copy = ns.DB, ns.Copy
local DEFAULT = 0
local Profiles = ns.NamedList("profiles", "lastProfile", 10, function() return { { Copy.profileDefault, DEFAULT } } end,
  function(p, account) return DB.CleanLook(p, account) end)
Profiles.DEFAULT = DEFAULT
ns.Profiles = Profiles
local find = Profiles.Find

-- What lies beside the settings of a profile, and is never copied or reset with them.
local BESIDE = { id = true, name = true, classes = true, profiles = true, lastProfile = true, amount = true,
  themes = true, lastTheme = true }

-- The id of the one this character uses.
function Profiles.Id() return find(DB.char.profile) and DB.char.profile or DEFAULT end

function Profiles.Use(id)
  DB.char.profile = find(id) and id or nil
  DB.ui = find(id) or DB.account
end

-- from: the id of the one to copy. Without it the new one is as for a new player. Gives back its id.
function Profiles.New(name, from)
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
  return Profiles.Add(name, p)
end

local remove = Profiles.Delete
function Profiles.Delete(id)
  remove(id)
  Profiles.Use(DB.char.profile)
end

-- The one in use, as for a new player. It keeps its name.
function Profiles.Reset()
  for key in pairs(DB.ui) do
    if not BESIDE[key] then DB.ui[key] = nil end
  end
  DB.CleanLook(DB.ui)
end

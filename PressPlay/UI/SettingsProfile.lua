local _, ns = ...

-- The settings, at the top of the page "Look": which profile this character uses, and making and changing one.
local Widgets, Copy, Profiles = ns.Widgets, ns.Copy, ns.Profiles
local Page = ns.Settings.Page
local NOTHING = "nothing" -- to start from
local from -- what a new one starts from

-- From now on this character uses this one.
local function use(id)
  Profiles.Use(id)
  ns.Move.Refresh()
  Page.ShowAll()
end

local function rows(sheet, update)
  local function options()
    local list = Profiles.List()
    list[#list + 1] = { Copy.profileNothing, NOTHING }
    return list
  end
  return { { text = Copy.profileFrom, wanted = function() return from ~= nil end, control = function(parent)
    local picker = Widgets.Picker(parent, Page.WIDE, options, function() return from end, function(value)
      from = value
      update()
    end)
    picker:SetHeight(Page.CHIP)
    return Page.Named(sheet, picker, Copy.profileFrom)
  end } }
end

-- Gives back where the next part of the page begins.
function Page.Profile(f)
  return Page.Chooser(f, 0, {
    label = Copy.profile, list = Profiles, get = Profiles.Id, set = use, rows = rows,
    words = { new = Copy.profileNew, change = Copy.profileChange, taken = Copy.profileTaken, full = Copy.full,
      stays = Copy.profileStays, help = Copy.profileHas },
    -- A new one is called after the character, if there is none with that name.
    suggest = function()
      local name = UnitName("player")
      return Profiles.IsFree(name) and name or ""
    end,
    hint = function(id) return id and Copy.profileShared or Copy.profileHas end,
    open = function(id) from = not id and Profiles.Id() or nil end,
    save = function(id, name)
      if id then
        Profiles.Rename(id, name)
        ns.Settings.Refresh()
      else
        use(Profiles.New(name, from ~= NOTHING and from or nil))
      end
    end,
    delete = function(id)
      Profiles.Delete(id)
      use(Profiles.Id())
    end,
  })
end

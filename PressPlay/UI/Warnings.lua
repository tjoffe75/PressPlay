local _, ns = ...

-- Lights up in a group while the player's pet does something by itself that is only good when alone, such as drawing the
-- enemies to it. A class names it:
--   warnings = { { key, name, icon, spells, talent }, .. }   spells: what the pet casts. talent: what the player must know to
--     have such a pet. No proc or reminder has the same key
-- Where it stands and how it is drawn is in UI/Alerts.lua.
local Warnings = { watch = nil } -- watch: the frame that listens
ns.Warnings = Warnings
local DB, Alerts, api = ns.DB, ns.Alerts, ns.Needs.api

local looks, casts = {}, {} -- looks: of each item, by group. casts: what the game said last

local function warnings() return ns.Class.warnings or {} end

-- Also in combat: none of this is a button.
function Warnings.Update()
  for _, item in ipairs(warnings()) do
    if looks[item.key] then
      local now = api.PetCasts(item.spells)
      if now ~= nil then casts[item.key] = now end
      local shown = casts[item.key] and IsInGroup() and Alerts.IsOn(item) and not ns.Settings.IsOpen()
      for group, f in pairs(looks[item.key]) do f:SetShown(shown and Alerts.Active(item, group)) end
    end
  end
end

local function listen(any)
  if any and not Warnings.watch then
    Warnings.watch = CreateFrame("Frame")
    Warnings.watch:SetScript("OnEvent", Warnings.Update)
  end
  for _, event in ipairs(Warnings.watch and { "PET_BAR_UPDATE", "GROUP_ROSTER_UPDATE" } or {}) do
    if any then Warnings.watch:RegisterEvent(event) else Warnings.watch:UnregisterEvent(event) end
  end
end

-- Called by Alerts.Refresh, outside combat only.
function Warnings.Refresh()
  local any = false
  for _, item in ipairs(warnings()) do
    for group = 1, DB.GROUPS do
      local mine = looks[item.key] or {}
      if Alerts.IsOn(item, group) then
        any, looks[item.key] = true, mine
        local at = Alerts.End(item, group)
        mine[group] = mine[group] or Alerts.Dress(at, at, item, group)
      end
      if mine[group] then Alerts.Fit(mine[group], item, group) end
    end
  end
  listen(any)
  Warnings.Update()
end

function Warnings.Look(item, group) return looks[item.key] and looks[item.key][group] end

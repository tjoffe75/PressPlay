-- A pretend character, a mage unless the test says otherwise. The tests change these tables and call refresh().
ns = PressPlay
known, auras, bags = {}, {}, {}
ns.Needs.api.Known = function(id) return known[id] == true end
ns.Needs.api.HasAura = function(id) return auras[id] == true end
ns.Needs.api.Count = function(id) return bags[id] or 0 end
for _, id in ipairs({ 1459, 1460, 168, 7302, 6117, 5504, 5505, 587, 597, 759, 3561, 3562, 3565, 10059 }) do known[id] = true end
pet, riding, weapons = false, false, { [16] = false, [17] = false } -- a weapon: false or true for what is on it, nil for no weapon
-- A trade: trading is true while the window is open, partner is the level of the other one, locked what is in the trade.
trading, partner, locked, usable = false, 60, {}, {}
ns.Needs.api.Trading = function() return trading end
ns.Needs.api.PartnerLevel = function() return partner end
ns.Needs.api.Usable = function(id) return usable[id] == true end
ns.Needs.api.Stack = function(id) local n = (bags[id] or 0) - (locked[id] or 0) if n > 0 then return "1 " .. id, n end return nil, 0 end
ns.Needs.api.HasPet = function() return pet end
realMounted = ns.Needs.api.Mounted
ns.Needs.api.Mounted = function() return riding end
realWeapon, marks = ns.Needs.api.Weapon, {} -- marks: the number of what is on it
ns.Needs.api.Weapon = function(hand) return weapons[hand] ~= nil, weapons[hand] == true, marks[hand] end
-- The others in the group: { unit, name, class, level, far, has = { [buff name] = true } }. real has the game's own functions.
group, real = {}, {}
local function member(unit) for _, m in ipairs(group) do if m.unit == unit then return m end end end
for _, name in ipairs({ "Members", "Reach", "UnitHas", "Who" }) do real[name] = ns.Needs.api[name] end
ns.Needs.api.Members = function() local units = {} for i, m in ipairs(group) do units[i] = m.unit end return units end
ns.Needs.api.Reach = function(unit) return not member(unit).far end
ns.Needs.api.UnitHas = function(unit, name) return member(unit).has[name] == true end
ns.Needs.api.Who = function(unit) local m = member(unit) if not m then return real.Who(unit) end return m.name, m.class, m.level end
-- Everything in the settings window, also inside its pages and cards.
function settingsParts(from, list)
  list = list or {}
  for _, c in ipairs({ (from or ns.Settings.frame):GetChildren() }) do list[#list + 1] = c settingsParts(c, list) end
  return list
end
function openPage(name) for _, b in ipairs(ns.Settings.frame.Tabs.Buttons) do if b.Label:GetText() == name then b:Click() end end end
function refresh() ns.Button.Refresh() end
function armed() return ns.Button.action:GetAttribute("type1") and ns.Button.action:GetAttribute("spell1") end
passed, failed = 0, {}
function check(what, got, want)
  if got == want then passed = passed + 1 else failed[#failed + 1] = what .. ": got " .. tostring(got) .. ", want " .. tostring(want) end
end
function report()
  local text = "PMRESULT passed=" .. passed .. " failed=" .. #failed .. " " .. table.concat(failed, " ; ") .. (note or "")
  CreateFrame("Frame", "PMResults", UIParent):SetSize(1, 1)
  local fs = PMResults:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  PMResults:SetPoint("TOPLEFT") fs:SetPoint("TOPLEFT") fs:SetText(text) fs:SetAlpha(0)
  print(text)
end
if ns.Class then ns.DB.ui.y = 0 end
if ns.Class then ns.Button.Dress() end

-- A pretend character, a mage unless the test says otherwise. The tests change these tables and call refresh().
ns = PressPlay
known, auras, bags = {}, {}, {}
untouched = {} for name, fn in pairs(ns.Game) do untouched[name] = fn end -- for a test that plays with the game's own answers
ns.Game.Known = function(id) return known[id] == true end
ns.Game.HasAura = function(id) return auras[id] == true end
ns.Game.Count = function(id) return bags[id] or 0 end
for _, id in ipairs({ 1459, 1460, 168, 7302, 6117, 5504, 5505, 587, 597, 759, 3561, 3562, 3565, 10059 }) do known[id] = true end
-- These came to the game after the data of the simulator. Looked up on Wowhead.
newer = { [1328617] = "Lacerate", [1328616] = "Lacerate" }
function nameOf(id) return C_Spell.GetSpellName(id) or newer[id] end
pet, riding, weapons = false, false, { [16] = false, [17] = false } -- a weapon: false or true for what is on it, nil for no weapon
-- A trade: trading is true while the window is open, partner is the level of the other one, locked what is in the trade.
trading, partner, locked, usable = false, 60, {}, {}
ns.Game.Trading = function() return trading end
ns.Game.PartnerLevel = function() return partner end
ns.Game.Usable = function(id) return usable[id] == true end
ns.Game.Stack = function(id) local n = (bags[id] or 0) - (locked[id] or 0) if n > 0 then return "1 " .. id, n end return nil, 0 end
ns.Game.HasPet = function() return pet end
realMounted = ns.Game.Mounted
ns.Game.Mounted = function() return riding end
realWeapon, marks = ns.Game.Weapon, {} -- marks: the number of what is on it
ns.Game.Weapon = function(hand) return weapons[hand] ~= nil, weapons[hand] == true, marks[hand] end
-- The others in the group: { unit, name, class, level, far, has = { [buff name] = true } }. real has the game's own functions.
group, real = {}, {}
local function member(unit) local at = group[tonumber(unit:match("%d+$") or 0)] if at and at.unit == unit then return at end for _, m in ipairs(group) do if m.unit == unit then return m end end end
for _, name in ipairs({ "Others", "FullName", "Members", "Reach", "UnitHas", "Who", "Mine" }) do real[name] = ns.Game[name] end
ns.Game.Members = function() local units = {} for i, m in ipairs(group) do units[i] = m.unit end return units end
ns.Game.Others = ns.Game.Members
ns.Game.FullName = function(unit) local m = member(unit) return m and (m.full or m.name) or unit == "player" and "Me Myself" or nil end
ns.Game.Reach = function(unit) return not member(unit).far end
-- mine: those of them that the player gave, and for each in how many seconds to give it again. The player's own are in auras;
-- theirs has the numbers of those that somebody else gave.
theirs = {}
local function onPlayer(name, own) for id, on in pairs(auras) do if on and not (own and theirs[id]) and C_Spell.GetSpellName(id) == name then return true end end return false end
ns.Game.UnitHas = function(unit, name) if unit == "player" then return onPlayer(name) end return member(unit).has[name] == true end
ns.Game.Mine = function(unit, name) if unit == "player" then return onPlayer(name, true), mineLater end local m = member(unit).mine or {} return m[name] ~= nil, tonumber(m[name]) end
ns.Game.Who = function(unit) local m = member(unit) if not m then return real.Who(unit) end return m.name, m.class, m.level end
-- The totems that stand, by the game's number for the element: { icon, seconds left }. In a fight (hidden) the game keeps them secret.
standing, hidden = {}, false
if ns.Game.Totem then ns.Game.Totem = function(slot)
  local t, d = standing[slot], C_DurationUtil.CreateDuration() if t then d:SetTimeFromStart(GetTime(), t[2]) end
  if not hidden then return d, t and t[1] end
  return { IsZero = function() return secretwrap(d:IsZero()) end, real = d }, secretwrap(t and t[1] or 0)
end end
-- What the game does at a click on a button with a list (UI/Secure.lua). The simulator cannot do it from a test, so it is run here.
function secureClick(b, mouse)
  local snippet = b.isPick and ns.Secure.PICKED or ns.Secure.OPEN
  SecureHandlerSetFrameRef(b.home, "test", b)
  SecureHandlerExecute(b.home, ('local owner, button, down = self, "%s", false local self = owner:GetFrameRef("test") '):format(mouse) .. snippet)
  if b:GetScript("PostClick") then b:GetScript("PostClick")(b, mouse, false) end
end
-- Everything in the settings window, also inside its pages and cards.
function settingsParts(from, list)
  list = list or {}
  for _, c in ipairs({ (from or ns.Settings.frame):GetChildren() }) do list[#list + 1] = c settingsParts(c, list) end
  return list
end
function openPage(name) for _, b in ipairs(ns.Settings.frame.Tabs.Buttons) do if b.Label:GetText() == name then b:Click() end end end
function refresh() ns.BigButton.Refresh() end
function armed() return ns.BigButton.action:GetAttribute("type1") and ns.BigButton.action:GetAttribute("spell1") end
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
if ns.Class then ns.BigButton.Dress() end

-- class: WARLOCK
-- The group is told who is summoned.
local A, DB, api = ns.Announce, ns.DB, ns.Game
local said, grouped = {}, true IsInGroup = function(kind) return grouped and not kind end
local tell = api.TellGroup api.TellGroup = function(text) said[#said + 1] = text end
local function cast(name, spell) ns.CastTarget.Sent(name) A.Cast(spell or 698) end
cast("Anna", 686) check("another spell: nothing", #said, 0) cast("Anna") check("who", said[1], "Summoning Anna. Two more, please click the portal.")
grouped = false cast("Anna") check("alone: nothing", #said, 1) grouped = true cast(UnitName("player")) check("not about the player", #said, 1)
local name = UnitName UnitName = function(u) if u == "target" then return "Bo" end return name(u) end cast("") check("the game gives no name: the target", said[2], "Summoning Bo. Two more, please click the portal.") UnitName = name
DB.ui.hide.announce = true cast("Anna") check("turned off", #said, 2) DB.ui.hide.announce = nil
-- From the game's own events, as they come: unit, target, cast, spell.
local function event(name, ...) for _, f in ipairs({ GetFramesRegisteredForEvent(name) }) do local run = f:GetScript("OnEvent") if run then pcall(run, f, name, ...) end end end
event("UNIT_SPELLCAST_SENT", "player", "Cilla", "Cast-1", 698) check("the name comes from the right place", ns.CastTarget.Name(), "Cilla")
event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-1", 698) check("and the group is told", said[#said], "Summoning Cilla. Two more, please click the portal.")
local chat C_ChatInfo.SendChatMessage = function(_, where) chat = where end tell("x") check("to the party", chat, "PARTY") local raid = IsInRaid IsInRaid = function() return true end tell("x") check("to the raid", chat, "RAID") IsInRaid = raid
IsInGroup = function() return true end tell("x") check("in a group the game made", chat, "INSTANCE_CHAT")
ns.Settings.Toggle() openPage("Controls") local on for _, c in ipairs(settingsParts()) do if c.text == "Tell group: Ritual of Summoning" and c:IsVisible() then on = c end end check("a switch for it", on ~= nil, true) on:Click() check("off", DB.ui.hide.announce, true)
report()

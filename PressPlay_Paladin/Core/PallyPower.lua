local ns = PressPlay

-- Talks with the other paladins in the words of the addon PallyPower, so that it does not matter who has which of the two.
-- Classes, blessings and auras are sent as their number in the lists in Blessings.lua, and 0 is none.
--   REQ                                 tell me everything
--   SELF ranks@classes                  what the sender has learned, two signs for each of six blessings (nn for not learned),
--                                       and a number for each class (n for none)
--   ASELF ranks@aura                    the same for auras
--   ASSIGN name class blessing          MASSIGN name blessing: all classes    PASSIGN name@classes: each class
--   NASSIGN name class player blessing  one player gets another one. Up to five of these with @ between
--   AASSIGN name aura                   CLEAR: nothing for anybody, and CLEAR SKIP when the auras stay
--   FREEASSIGN YES or NO                may everybody change what the sender gives?
-- Names have a space in them. In NASSIGN it is sent as _.
local Talk = { queue = {} }
ns.PallyPower = Talk
local Needs, Blessings = ns.Needs, ns.Blessings
local CLASSES, KEYS, AURAS = Blessings.CLASSES, Blessings.KEYS, Blessings.AURAS

local PREFIX = "PLPWR"
local PAUSE, WAIT = 0.4, 2 -- seconds between two messages, and before an answer: many may ask at once
local SIX = 6 -- PallyPower has room for blessings that are not in this game

-- The game function. The tests replace it.
function Needs.api.TellAddons(text)
  local channel = IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY"
  C_ChatInfo.SendAddonMessage(PREFIX, text, channel)
end

-- Sending ----------------------------------------------------------------------

local sending = false
local function sendNext()
  local first = table.remove(Talk.queue, 1)
  sending = first ~= nil and IsInGroup()
  if not sending then
    wipe(Talk.queue)
    return
  end
  Needs.api.TellAddons(first.text)
  C_Timer.After(PAUSE, sendNext)
end

-- what: a newer message about the same thing takes the place of one that still waits.
local function send(what, text)
  if not IsInGroup() then return end
  for _, waiting in ipairs(Talk.queue) do
    if waiting.what == what then
      waiting.text = text
      return
    end
  end
  Talk.queue[#Talk.queue + 1] = { what = what, text = text }
  if not sending then
    sending = true
    C_Timer.After(0, sendNext)
  end
end

local function wire(name) return (name:gsub(" ", "_")) end
local function number(list, key) return key and tIndexOf(list, key) or 0 end

local function perClass(name)
  local signs = {}
  for i, class in ipairs(CLASSES) do
    local n = number(KEYS, Blessings.Row(name).classes[class])
    signs[i] = n > 0 and n or "n"
  end
  return table.concat(signs)
end

-- The ranks the player knows. The second sign is for a talent that is not in this game.
local function ranks(what, keys, room)
  local signs = {}
  for i = 1, room do
    local _, rank = Needs.Best(keys[i] and Blessings.Choice(what, keys[i]).spells)
    signs[i] = rank and ("%x0"):format(rank) or "nn"
  end
  return table.concat(signs)
end

function Talk.TellPerson(name, class, player, key)
  send("N" .. name .. player, ("NASSIGN %s %d %s %d"):format(wire(name), number(CLASSES, class), wire(player), number(KEYS, key)))
end

function Talk.TellClass(name, class)
  local i = number(CLASSES, class)
  send("A" .. name .. i, ("ASSIGN %s %d %d"):format(name, i, number(KEYS, Blessings.Row(name).classes[class])))
end

function Talk.TellRow(name) send("P" .. name, ("PASSIGN %s@%s"):format(name, perClass(name))) end
function Talk.TellAura(name) send("U" .. name, ("AASSIGN %s %d"):format(name, number(AURAS, Blessings.Aura(name)))) end
function Talk.TellClear() send("C", "CLEAR SKIP") end

-- What the player has learned. With onlyNew only when that is not what was told last.
local last
local function tellLearned(onlyNew)
  local me, blessings, auras = Blessings.Me(), ranks("blessing", KEYS, SIX), ranks("aura", AURAS, #AURAS)
  if onlyNew and last == blessings .. auras then return end
  last = blessings .. auras
  send("SELF", ("SELF %s@%s"):format(blessings, perClass(me)))
  send("ASELF", ("ASELF %s@%d"):format(auras, number(AURAS, Blessings.Aura(me))))
end

-- Everything about the player.
function Talk.TellAll()
  local me = Blessings.Me()
  tellLearned()
  for _, one in ipairs(Blessings.Others()) do
    local key = Blessings.Row(me).people[one.name]
    if key and one.class then Talk.TellPerson(me, one.class, one.name, key) end
  end
  send("FREE", ("FREEASSIGN NO | SYMCOUNT %d | COOLDOWNS:n:n:n:n"):format((Needs.api.Count(21177))))
end

-- Listening --------------------------------------------------------------------

-- The name as in Blessings.lua: the player's own realm is not in it.
local function plain(name)
  local who, realm = strsplit("-", name)
  return realm and realm ~= GetNormalizedRealmName() and name or who
end

local function keysOf(list, signs)
  local known = {}
  for i, key in ipairs(list) do
    local sign = signs:sub(2 * i - 1, 2 * i - 1)
    known[key] = sign ~= "" and sign ~= "n"
  end
  return known
end

local function setClasses(name, signs)
  local classes = Blessings.Row(name).classes
  for i, class in ipairs(CLASSES) do classes[class] = KEYS[tonumber(signs:sub(i, i)) or 0] end
end

-- A paladin decides over its own, the leader and the assistants over all, and everybody over one who said so.
local function may(from, name) return from == name or Blessings.Row(name).free == true or Blessings.Leads(from) end

-- What to do for each first word. from: who sent it, rest: what comes after the word.
local hear = {}

local asked = false
function hear.REQ()
  if asked then return end
  asked = true
  C_Timer.After(WAIT, function()
    asked = false
    Talk.TellAll()
  end)
end

function hear.SELF(from, rest)
  local learned, classes = rest:match("^([%da-fn]*)@([%dn]*)")
  if not learned then return end
  local row = Blessings.Row(from)
  row.told, row.knows = true, keysOf(KEYS, learned)
  setClasses(from, classes)
end

function hear.ASELF(from, rest)
  local learned, aura = rest:match("^([%da-fn]*)@(%d?)")
  if not learned then return end
  Blessings.Row(from).auras = keysOf(AURAS, learned)
  Blessings.SetAura(from, AURAS[tonumber(aura) or 0])
end

function hear.ASSIGN(from, rest)
  local name, class, key = rest:match("^(.+) (%d+) (%d+)$")
  name, class = name and plain(name), CLASSES[tonumber(class)]
  if class and may(from, name) then Blessings.Row(name).classes[class] = KEYS[tonumber(key)] end
end

function hear.MASSIGN(from, rest)
  local name, key = rest:match("^(.+) (%d+)$")
  if name and may(from, plain(name)) then setClasses(plain(name), key:sub(1, 1):rep(#CLASSES)) end
end

function hear.PASSIGN(from, rest)
  local name, classes = rest:match("^(.+)@([%dn]*)$")
  if name and may(from, plain(name)) then setClasses(plain(name), classes) end
end

function hear.NASSIGN(from, rest)
  for name, player, key in rest:gmatch("([^@ ]+) %d+ ([^@ ]+) (%d+)") do
    name, player = plain((name:gsub("_", " "))), plain((player:gsub("_", " ")))
    if may(from, name) then Blessings.Row(name).people[player] = KEYS[tonumber(key)] end
  end
end

function hear.AASSIGN(from, rest)
  local name, aura = rest:match("^(.+) (%d+)$")
  if name and may(from, plain(name)) then Blessings.SetAura(plain(name), AURAS[tonumber(aura)]) end
end

function hear.CLEAR(from, rest)
  for _, name in ipairs(Blessings.Paladins()) do
    if may(from, name) then
      Blessings.Clear(name)
      if rest ~= "SKIP" then Blessings.SetAura(name, nil) end
    end
  end
end

function hear.FREEASSIGN(from, rest) Blessings.Row(from).free = rest:find("^YES") ~= nil end

function Talk.Hear(sender, text)
  if Needs.IsSecret(sender) or Needs.IsSecret(text) then return end
  local from = plain(Ambiguate(sender, "none"))
  local word, rest = text:match("^(%u+) ?(.*)$")
  if from == Blessings.Me() or not hear[word] then return end
  hear[word](from, rest)
  Blessings.changed()
end

local function greet()
  C_Timer.After(WAIT, function()
    Talk.TellAll()
    send("REQ", "REQ")
  end)
end

local frame, on = CreateFrame("Frame"), {}
Talk.frame = frame
function on.CHAT_MSG_ADDON(prefix, text, _, sender)
  if prefix == PREFIX then Talk.Hear(sender, text) end
end
function on.GROUP_JOINED() greet() end
-- Not after every loading screen: then the others still know, and all of them would answer.
function on.PLAYER_ENTERING_WORLD(login, reload) if (login or reload) and IsInGroup() then greet() end end
function on.SPELLS_CHANGED() if last and IsInGroup() then tellLearned(true) end end
function on.GROUP_LEFT() if not IsInGroup() then Blessings.Forget() end end
frame:SetScript("OnEvent", function(_, event, ...) on[event](...) end)
for event in pairs(on) do frame:RegisterEvent(event) end
C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)

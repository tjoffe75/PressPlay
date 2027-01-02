local _, ns = ...

-- What the addon asks the game, and what it tells it: spells, bags, buffs, the pet and the group. All of it is in one table, so
-- that the tests can pretend. In combat the game may hide the answer: "unknown" is not "no". A class can add its own.
local Game = {}
ns.Game = Game

function Game.IsSecret(v)
  return type(issecretvalue) == "function" and issecretvalue(v) == true
end

-- What the game hides becomes nil.
function Game.Open(v) if not Game.IsSecret(v) then return v end end

function Game.Known(id)
  return C_SpellBook.IsSpellKnown(id) == true or (type(IsPlayerSpell) == "function" and IsPlayerSpell(id) == true)
end

-- How many seconds until a buff should be cast again: five minutes before it ends, or less for a short one. Zero or
-- below means now. Nil when the game does not tell, and for one that somebody else cast: that may be a better one.
local EARLY, PART = 300, 6
function Game.Renew(aura)
  if aura == nil or Game.IsSecret(aura) or Game.Open(aura.sourceUnit) ~= "player" then return end
  local ends, long = Game.Open(aura.expirationTime), Game.Open(aura.duration)
  if ends and long and long > 0 then return ends - GetTime() - math.min(EARLY, long / PART) end
end

-- Does the game hide which buffs there are now, as it does in combat?
function Game.AurasHidden()
  local ask = C_Secrets and C_Secrets.ShouldAurasBeSecret
  return ask ~= nil and ask() == true
end

-- When something on the player ends, or nil when it is not there. Only to be asked while the game does not hide it.
function Game.AuraEnds(id)
  local aura = C_UnitAuras.GetPlayerAuraBySpellID(id)
  return aura and Game.Open(aura.expirationTime)
end

-- How many times a buff still works, for one that is used up bit by bit. Nil when the game does not tell, and for others.
function Game.Uses(aura)
  if aura == nil or Game.IsSecret(aura) then return end
  for _, n in ipairs({ Game.Open(aura.charges) or 0, Game.Open(aura.applications) or 0 }) do
    if n > 0 then return n end
  end
end

-- The second value is from Game.Renew, and the third from Game.Uses.
function Game.HasAura(id)
  local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, id)
  if not ok then return false end
  return Game.IsSecret(aura) or aura ~= nil, Game.Renew(aura), Game.Uses(aura)
end

-- The second value is true when the game hides the number, which it may do in combat.
function Game.Count(item)
  local n = C_Item.GetItemCount(item)
  if Game.IsSecret(n) or type(n) ~= "number" then return 0, true end
  return n
end

-- Calls see(item, bag, slot) for everything in the bags.
function Game.EachSlot(see)
  for bag = 0, NUM_BAG_SLOTS do
    for slot = 1, C_Container.GetContainerNumSlots(bag) do
      local item = C_Container.GetContainerItemID(bag, slot)
      if item then see(item, bag, slot) end
    end
  end
end

-- Every stack of it in the bags that is not locked: "bag slot" of the biggest one, and how many in all.
function Game.Stack(item)
  local place, most, all = nil, 0, 0
  Game.EachSlot(function(id, bag, slot)
    local info = id == item and C_Container.GetContainerItemInfo(bag, slot)
    if info and not info.isLocked then
      all = all + info.stackCount
      if info.stackCount > most then place, most = bag .. " " .. slot, info.stackCount end
    end
  end)
  return place, all
end

function Game.Trading() return TradeFrame ~= nil and TradeFrame:IsShown() end
function Game.PartnerLevel() return UnitLevel("npc") end -- the game's own name for the other one in a trade
function Game.Usable(spell) return C_Spell.IsSpellUsable(spell) end
-- Has the player too little of what it costs, such as rage?
function Game.TooPoor(spell) return Game.Open((select(2, Game.Usable(spell)))) == true end

-- Is the player in the form, or the stance, of this spell? Nil when the game does not tell.
function Game.InForm(spell)
  local form = Game.Open(GetShapeshiftForm())
  local id = form and form > 0 and Game.Open((select(4, GetShapeshiftFormInfo(form))))
  if form == 0 or id then return id == spell end
end

-- Can the player fight it? Dead ones do not count. What the game hides counts as yes.
function Game.IsFoe(unit)
  return UnitExists(unit) and Game.Open(UnitCanAttack("player", unit)) ~= false and Game.Open(UnitIsDead(unit)) ~= true
end
-- Somebody who plays and can be helped, or the pet of one. What the game hides counts as no.
function Game.IsFriend(unit)
  return UnitExists(unit) and Game.Open(UnitPlayerControlled(unit)) == true
    and Game.Open(UnitCanAssist("player", unit)) == true and Game.Open(UnitIsDead(unit)) ~= true
end
function Game.HasPet() return UnitExists("pet") end
function Game.PetDead() return UnitExists("pet") and Game.Open(UnitIsDead("pet")) == true end
-- Does the pet cast this by itself? Nil when the game hides it.
function Game.PetCasts(spells)
  local name = C_Spell.GetSpellName(spells[1]) -- of every rank
  for i = 1, NUM_PET_ACTION_SLOTS do
    local this, _, _, _, _, auto = GetPetActionInfo(i)
    if Game.IsSecret(this) or Game.IsSecret(auto) then return end
    if this and this == name then return auto == true end
  end
  return false
end
function Game.Mounted() return IsMounted() or UnitOnTaxi("player") end -- pets are away on a flight too
-- How long until the spell can be cast, or nil when it can. Whether it waits is told in combat too, how long is not:
-- then it is the time the spell always has.
function Game.Cooling(spell)
  local c = C_Spell.GetSpellCooldown(spell)
  if not c or not Game.Open(c.isActive) or Game.Open(c.isOnGCD) then return end
  local start, long = Game.Open(c.startTime), Game.Open(c.duration)
  if start and long then return math.max(0, start + long - GetTime()) end
  return (GetSpellBaseCooldown(spell) or 0) / 1000
end
-- How long it takes to cast now, in milliseconds, also in combat. 0 is at once, nil when the game does not tell.
function Game.CastTime(spell)
  local info = C_Spell.GetSpellInfo(spell)
  return info and Game.Open(info.castTime)
end
-- What stands of one element: the time it has left, as a thing the game can count down by itself also when it hides the numbers,
-- and its picture. Both may be secret: hand them on and do not look.
function Game.Totem(slot) return GetTotemDuration(slot), (select(5, GetTotemInfo(slot))) end
function Game.Shield() return UnitGetTotalAbsorbs("player") end -- hidden in combat
-- A sound the game plays by itself when a buff comes (see UI/AuraWatch.lua).
function Game.AddSound(trigger, sound) return C_UnitAuras.AddAuraSound(trigger, sound) end
function Game.RemoveSound(handle) C_UnitAuras.RemoveAuraSound(handle) end

-- What the player has on in one place, such as 0 for what is shot.
function Game.Worn(slot) return GetInventoryItemID("player", slot) end

-- Is there a weapon in this hand (16 or 17), and is there something on it? The third value is the game's number for that.
-- A shield is not a weapon.
local WEAPON = 2 -- the game's number for that class of items
function Game.Weapon(hand)
  local item = GetInventoryItemID("player", hand)
  local class = item and select(6, C_Item.GetItemInfoInstant(item))
  local treated, _, _, mark = select(hand == 16 and 1 or 5, GetWeaponEnchantInfo())
  return class == WEAPON, treated == true, mark
end

-- The others in the group --------------------------------------------------------

-- The others in the party or raid.
function Game.Others()
  local units = {}
  if not IsInGroup() then return units end
  local raid = IsInRaid()
  for i = 1, raid and GetNumGroupMembers() or GetNumSubgroupMembers() do
    local unit = (raid and "raid" or "party") .. i
    if not UnitIsUnit(unit, "player") then units[#units + 1] = unit end
  end
  return units
end

-- The same, but nobody while the game hides their buffs.
function Game.Members() return Game.AurasHidden() and {} or Game.Others() end

-- Alive, online and close enough for the spell.
function Game.Reach(unit, spell)
  return UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) and UnitCanAssist("player", unit)
    and C_Spell.IsSpellInRange(spell, unit) == true
end

-- A buff the game does not tell about counts as there, so that nobody is pointed out by mistake. The second value
-- is from Game.Renew.
function Game.UnitHas(unit, name)
  local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, "HELPFUL")
  return not ok or Game.IsSecret(aura) or aura ~= nil, ok and Game.Renew(aura) or nil
end

-- The same, but only when the player gave it.
function Game.Mine(unit, name)
  local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, "HELPFUL|PLAYER")
  return not ok or Game.IsSecret(aura) or aura ~= nil, ok and Game.Renew(aura) or nil
end

-- When a buff that the player gave this one ends. Nil when there is none, and when the game does not tell.
function Game.Gave(unit, name)
  local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, "HELPFUL")
  if not ok or aura == nil or Game.IsSecret(aura) or Game.Open(aura.sourceUnit) ~= "player" then return end
  return Game.Open(aura.expirationTime)
end

-- Is this one so close that the game tells about all the buffs?
function Game.Sees(unit) return UnitIsVisible(unit) == true end

-- With the surname, and with the realm when it is another one: nobody else has this name.
function Game.FullName(unit) return Game.Open((GetUnitName(unit, true))) end

-- Name, class and level. What the game hides is nil.
function Game.Who(unit)
  local _, class = UnitClass(unit)
  return Game.Open((UnitName(unit))), Game.Open(class), Game.Open(UnitLevel(unit))
end

-- Writes to the player's own group, in the chat that group has.
function Game.TellGroup(text)
  local chat = IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY"
  C_ChatInfo.SendChatMessage(text, chat)
end

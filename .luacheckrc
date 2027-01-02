std = "lua51"
self = false
max_line_length = 130
max_cyclomatic_complexity = 12
exclude_files = { "tests/**", "tools/gallery/**" }
globals = { "PressPlay", "PressPlayDB", "PressPlayCharDB", "PressPlay_OnCompartmentClick", "PressPlay_ToggleTravel",
  "SLASH_PRESSPLAY1", "SLASH_PRESSPLAY2", "SlashCmdList", "BINDING_NAME_PRESSPLAY_TRAVEL", "UISpecialFrames" }
read_globals = { "C_AddOns", "LOCALIZED_CLASS_NAMES_MALE", "RAID_CLASS_COLORS", "C_Item", "C_Spell", "C_SpellBook", "C_Timer", "C_UnitAuras", "CreateFrame", "GameFontNormal", "GetLocale", "GetBindingText", "GetBindingKey", "GetCursorPosition", "GetMinimapShape", "IsShiftKeyDown", "EditModeManagerFrame", "EventUtil", "NineSliceUtil", "AnchorUtil", "Minimap",
  "GameTooltip", "ColorPickerFrame", "HideUIPanel", "SettingsPanel", "InCombatLockdown", "InCinematic", "IsPlayerSpell", "issecretvalue", "tAppendAll", "tContains", "tIndexOf", "tinsert",
  "UIParent", "UnitClass", "UnitExists", "UnitGetTotalAbsorbs", "GetShapeshiftForm", "GetTotemInfo", "CopyTable", "GetTotemDuration", "C_DurationUtil", "SecureHandlerWrapScript", "SecureHandlerSetFrameRef", "GetShapeshiftFormInfo", "GetSpellBaseCooldown", "IsMounted", "GetWeaponEnchantInfo", "GetInventoryItemID", "C_Container", "C_PetInfo", "C_StringUtil", "PlaySoundFile", "NUM_BAG_SLOTS",
  "TradeFrame", "UnitLevel", "C_Secrets", "IsInGroup", "IsInRaid", "GetNumGroupMembers", "GetNumSubgroupMembers", "GetTime",
  "UnitIsUnit", "UnitOnTaxi", "UnitIsConnected", "UnitIsGroupLeader", "UnitIsGroupAssistant", "GetUnitName", "GetNormalizedRealmName", "Ambiguate", "strsplit", "UnitIsVisible", "GetPetActionInfo", "NUM_PET_ACTION_SLOTS", "LE_PARTY_CATEGORY_INSTANCE", "C_ChatInfo", "UnitIsDeadOrGhost", "UnitCanAssist", "UnitPlayerControlled", "UnitCanAttack", "UnitName", "wipe", "UnitIsDead", "Enum", "geterrorhandler" }

local _, ns = ...

-- Every text the player sees, apart from the names in the class files.
local Copy = {
  title = "PressPlay",
  ready = "Ready",
  next = "Next",
  press = "Press to cast",
  combat = "Back after combat",
  cast = "cast it",
  castTarget = "cast on your target, or on you",
  castSelf = "cast on you",
  leftClick = "Left-click: %s",
  rightClick = "Right-click: %s",
  give = "put a stack in the trade",
  makeFor = "%s for level %d",
  groupLeft = "%s  ·  %d left", -- a player's name, and how many miss the buff
  allLeft = "%d left",
  allUses = "%d left  ·  %d %s", -- and how many of what the spell uses up, such as powder
  someone = "Your group",
  holdOne = "%s timer", -- a spell, such as Polymorph
  holdMany = "Crowd control timers",
  onlyMe = "Only me",
  group = "Group",
  notInCombat = "Not possible in combat.",
  soonTitle = "%s is coming",
  soonText = "PressPlay does not have a profile for your class yet, so nothing is shown on "
    .. "your screen. It starts by itself when the profile is ready.",
  soonReady = "Ready now: %s",
  offTitle = "%s is turned off",
  offText = "The profile for your class is turned off. Turn on %s in the AddOns list and log in again.",
  menuText = "You can also type /pp.",
  menuOpen = "Open settings",
  gotIt = "Got it",
  tabReady = "Ready",
  tabLook = "Look",
  tabControls = "Controls",
  pickHelp = "Keeps one of these ready. Pick one or several. Your strongest one moves up when you learn a better one.",
  auto = "Auto",
  autoHelp = "The first one you have learned: %s.",
  choiceHelp = "Always casts this one, in the highest rank you have.",
  useFirst = "Use first",
  strongest = "Strongest",
  weakest = "Weakest",
  notYet = "You have not learned this yet.",
  own = "Your own number",
  ownHelp = "Click and type how many you want.",
  theme = "Theme",
  show = "Show on screen",
  right = "Right-click",
  showQuick = "Small buttons",
  look = "Look",
  size = "Size",
  small = "Small",
  normal = "Normal",
  large = "Large",
  moveAny = "Hold Shift and drag to move it.",
  moveLocked = "Locked. Turn off Lock position to move it.",
  lockTile = "Lock position",
  lock = "lock it here",
  unlock = "unlock it",
  titleLocked = "PressPlay (locked)",
  nowLocked = "Locked. Type /pp lock to unlock it.",
  nowUnlocked = "Unlocked. Hold Shift and drag to move it.",
  moveHelp = "Drag to move.",
  settings = "settings",
  gameMenu = "the game's options",
  showMinimap = "Minimap icon",
  keys = "Key bindings",
  change = "Change",
  reset = "Reset all",
  resetSure = "Are you sure?",
  resetHelp = "Puts every setting back to how it was from the start, also where it is on the screen. Your key bindings stay.",
  resetDone = "All settings are back to how they were from the start.",
  placeAndKeys = "Position and keys",
  keysWhere = "Open the game menu, then Options and Keybindings, and look for PressPlay",
  keyNext = "Next thing to cast",
  keySettings = "Open or close the settings",
  keyItem = "%s %s", -- such as "Drink Water"
}
ns.Copy = Copy

-- "drink" to "Drink".
function Copy.Capital(text) return text:sub(1, 1):upper() .. text:sub(2) end

function ns.Print(text) print("|cffffd100" .. Copy.title .. "|r: " .. text) end

-- The game finds these by name. The names are also in Bindings.xml.
_G["BINDING_NAME_CLICK PressPlayButton:LeftButton"] = Copy.keyNext
_G.BINDING_HEADER_PRESSPLAY = Copy.title
_G.BINDING_NAME_PRESSPLAY_SETTINGS = Copy.keySettings

local _, ns = ...

-- The one button that casts. All looks dress the same button, so a key binding works with any of them.
-- The game only lets an addon choose what a button casts outside combat.
local Button = { looks = {} }
ns.Button = Button
local Copy, Combat = ns.Copy, ns.Combat

-- A look: { label, Build(holder, action), Layout(holder, action, side), Paint(states, following, label, note),
-- PaintSmall(), and optional Beside(), the frame a window of the class opens beside }
function Button.RegisterLook(name, look) Button.looks[name] = look end

-- In combat the buttons are dimmed and wait, all but those with something to use then.
function Button.Free() return not Button.fighting end

local function build()
  local holder = CreateFrame("Frame", "PressPlayHolder", UIParent)
  holder:SetFrameStrata("MEDIUM")
  Button.holder = holder

  local b = ns.Secure.Create("PressPlayButton", holder)
  b:SetScript("PostClick", function(_, mouse, down)
    if mouse == "RightButton" and not down then ns.Settings.Toggle() end
  end)
  ns.Widgets.Tooltip(b, function() return Button.tip or Button.label or Copy.title, Copy.rightClick:format(Copy.settings) end)
  ns.Feedback.Add(b, Button.Free)
  Button.action = b

  -- For the part of the class that has a button of its own, such as Travel.
  local side = CreateFrame("Button", nil, holder)
  side:SetScript("OnClick", function() ns.Classes.side.Toggle() end)
  ns.Feedback.Add(side, Button.Free)
  Button.side = side
  ns.SmallButtons.Build(holder)
  ns.Keys.Build(holder)
  ns.Move.Build(holder)
end

function Button.Place()
  Button.holder:SetScale(ns.DB.ui.scale)
  ns.Holds.Scale()
  ns.Move.Place()
end

function Button.Beside()
  local look = Button.look
  return look.Beside and look.Beside() or Button.holder
end

function Button.SideShown()
  local side = ns.Classes.side
  return side ~= nil and not ns.DB.ui.hide[side.button.key]
end

-- Puts on the look the player chose.
Button.Dress = Combat.Guard(function()
  ns.Style.UseTheme(ns.DB.ui.theme)
  if not Button.holder then build() end
  for name, look in pairs(Button.looks) do
    if name ~= ns.DB.ui.look and look.frame then look.frame:Hide() end
  end
  local look = Button.looks[ns.DB.ui.look]
  if not look.frame then look.frame = look.Build(Button.holder, Button.action) end
  Button.side:SetShown(Button.SideShown())
  ns.SmallButtons.Hide()
  look.Layout(Button.holder, Button.action, Button.side)
  look.frame:Show()
  Button.look = look
  Button.Place()
  ns.Holds.Refresh()
  ns.Dots.Refresh()
  ns.Alerts.Refresh()
  Button.Refresh()
end)

local function arm(state)
  ns.Secure.Set(Button.action, ns.Secure.LEFT, ns.Needs.Action(state))
end

-- The game does not say when a buff is about to end, so one timer waits for the first of them.
local timer, rings
local function wake(states)
  local first
  for _, state in ipairs(states) do
    if state.later and (not first or state.later < first) then first = state.later end
  end
  local at = first and GetTime() + first
  if timer and at and math.abs(at - rings) < 1 then return end
  if timer then timer:Cancel() end
  timer, rings = at and C_Timer.NewTimer(first + 0.5, function()
    timer = nil
    Button.Refresh()
  end), at
end

function Button.Refresh()
  if not Button.look then return end
  if Combat.Locked() or Button.fighting then -- the looks of the small buttons are free, what they do is not
    ns.SmallButtons.Read()
    Button.look.PaintSmall()
    return
  end
  local states, following = ns.Needs.Read(ns.Class.needs)
  local label, note = Copy.ready, ""
  if following then
    label, note = following.name, following.progress or Copy.press
  end
  arm(following)
  wake(states)
  ns.Group.Follow(following)
  ns.SmallButtons.Refresh()
  ns.Keys.Refresh()
  Button.label = label
  Button.tip = following and following.brief and label .. "\n" .. note or nil -- the bar has no room for all of it
  Button.holder:SetAlpha(1)
  Button.look.Paint(states, following, label, note)
end

-- The event comes just before the game locks the button, so it can still be made harmless.
function Button.EnterCombat()
  Button.fighting = true
  if not Button.look then return end
  if not Combat.Locked() then
    ns.Move.Stop()
    arm(nil)
    ns.Group.Follow(nil)
    ns.SmallButtons.Refresh() -- an open trade does not count in combat
    ns.Keys.Refresh()
  end
  ns.Move.Refresh()
  Button.label, Button.tip = Copy.combat, nil
  Button.holder:SetAlpha(0.35)
  ns.Reminders.Update()
end

function Button.LeaveCombat()
  Button.fighting = false
  if not Button.look then Button.Dress() else Button.Refresh() end
  ns.Reminders.Update()
end

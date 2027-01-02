local _, ns = ...

-- The one button that casts. All looks dress the same button, so a key binding works with any of them.
-- The game only lets an addon choose what a button casts outside combat.
local BigButton = { looks = {} }
ns.BigButton = BigButton
local Copy, Combat = ns.Copy, ns.Combat

-- A look: { label, Build(holder, action), Layout(holder, action, side), Paint(states, following, label, note),
-- PaintSmall(), PaintFight(state, label, note) for the big button alone in a fight, and optional
-- Beside(), the frame a window of the class opens beside, and BELOW, how far down its words under the big button go }
function BigButton.RegisterLook(name, look) BigButton.looks[name] = look end

-- In combat the buttons are dimmed and wait, all but those with something to use then.
function BigButton.Free() return not Combat.fighting end

-- stays: the big one has something to cast in this fight.
local function canPress() return BigButton.Free() or BigButton.stays end

local function build()
  local holder = CreateFrame("Frame", "PressPlayHolder", UIParent)
  holder:SetFrameStrata("MEDIUM")
  BigButton.holder = holder

  local b = ns.Secure.Create("PressPlayButton", holder)
  b:SetScript("PostClick", function(_, mouse, down)
    if mouse == "RightButton" and not down then ns.Settings.Toggle() end
  end)
  ns.Widgets.Tooltip(b, function()
    return BigButton.tip or BigButton.label or Copy.title, Copy.rightClick:format(Copy.settings)
  end)
  ns.Feedback.Add(b, canPress)
  BigButton.action = b

  -- For the part of the class that has a button of its own, such as Travel.
  local side = CreateFrame("Button", nil, holder)
  side:SetScript("OnClick", function() ns.Classes.side.Toggle() end)
  ns.Feedback.Add(side, BigButton.Free)
  BigButton.side = side
  ns.SmallButtons.Build(holder)
  ns.Keys.Build(holder)
  ns.Move.Build(holder)
  ns.TotemRow.Build(holder)
end

function BigButton.Place()
  BigButton.holder:SetScale(ns.DB.ui.scale)
  ns.Holds.Scale()
  ns.Move.Place()
  ns.TotemRow.PlaceLists()
end

function BigButton.Beside()
  local look = BigButton.look
  return look.Beside and look.Beside() or BigButton.holder
end

-- Is a window to be to the left of h? On the side where its button is, when that is shown, and otherwise where there is
-- more room, also when it does not fit beside its button.
local GAP = 10
local function toLeft(f, h)
  local scale, side = h:GetEffectiveScale() / UIParent:GetEffectiveScale(), BigButton.side
  local left, right, need = h:GetLeft() * scale, UIParent:GetWidth() - h:GetRight() * scale, f:GetWidth() + GAP
  local more = left > right - 2
  if not side:IsShown() then return more end
  local want = side:GetCenter() < BigButton.action:GetCenter()
  if (want and left or right) < need then return more end
  return want
end

-- Puts a window of the class there, and not over the counter.
function BigButton.PutBeside(f)
  local h, c = BigButton.Beside(), BigButton.look.frame.Counter
  if BigButton.look.Beside or not (c and c:IsShown()) then c = h end
  f:ClearAllPoints()
  if toLeft(f, h) then
    f:SetPoint("RIGHT", c:GetLeft() < h:GetLeft() and c or h, "LEFT", -GAP, 0)
  else
    f:SetPoint("LEFT", c:GetRight() > h:GetRight() and c or h, "RIGHT", GAP, 0)
  end
end

function BigButton.SideShown()
  local side = ns.Classes.side
  return side ~= nil and not ns.DB.ui.hide[side.button.key]
end

-- Puts on the look the player chose.
BigButton.Dress = Combat.Guard(function()
  ns.Style.UseTheme(ns.DB.ui.theme)
  if not BigButton.holder then build() end
  for name, look in pairs(BigButton.looks) do
    if name ~= ns.DB.ui.look and look.frame then look.frame:Hide() end
  end
  local look = BigButton.looks[ns.DB.ui.look]
  if not look.frame then look.frame = look.Build(BigButton.holder, BigButton.action) end
  BigButton.side:SetShown(BigButton.SideShown())
  ns.SmallButtons.Hide()
  look.Layout(BigButton.holder, BigButton.action, BigButton.side)
  look.frame:Show()
  BigButton.look = look
  BigButton.Place()
  ns.Holds.Refresh()
  ns.Dots.Refresh()
  ns.Alerts.Refresh()
  ns.TotemRow.Refresh()
  BigButton.Refresh()
end)

local function arm(state)
  ns.Secure.Set(BigButton.action, ns.Secure.LEFT, ns.Needs.Action(state))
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
    BigButton.Refresh()
  end), at
end

-- What the big button shows in a fight, when it has something to cast there. What it casts was chosen before.
local function paintFight()
  local state = BigButton.stays and ns.FightBuff.State()
  if not state then return end
  wake({ state })
  BigButton.label, BigButton.tip = state.name, nil
  BigButton.look.PaintFight(state, state.name, state.progress or Copy.press)
end

function BigButton.Refresh()
  if not BigButton.look then return end
  if Combat.Locked() or Combat.fighting then -- the looks of the small buttons are free, what they do is not
    ns.SmallButtons.Read()
    ns.SpellRow.Refresh()
    BigButton.look.PaintSmall()
    paintFight()
    return
  end
  local states, following = ns.Needs.Read(ns.Class.needs)
  local label, note = Copy.ready, ""
  if following then
    label, note = following.name, following.progress or Copy.press
  end
  arm(following)
  wake(states)
  ns.GroupBuffs.Follow(following)
  ns.SmallButtons.Refresh()
  ns.SpellRow.Refresh()
  ns.Keys.Refresh()
  BigButton.label = label
  BigButton.tip = following and following.brief and label .. "\n" .. note or nil -- the bar has no room for all of it
  BigButton.holder:SetAlpha(1)
  BigButton.look.Paint(states, following, label, note)
end

-- The event comes just before the game locks the button, so it can still be made harmless.
function BigButton.EnterCombat()
  Combat.fighting = true
  if not BigButton.look then return end
  BigButton.stays = false
  if not Combat.Locked() then
    ns.Move.Stop()
    ns.FightBuff.Enter()
    local state = ns.FightBuff.State()
    arm(state)
    BigButton.stays = state ~= nil
    ns.GroupBuffs.Follow(nil)
    ns.SmallButtons.Refresh() -- an open trade does not count in combat
    ns.Keys.Refresh()
  end
  ns.Move.Refresh()
  ns.SpellRow.Refresh()
  BigButton.label, BigButton.tip = Copy.combat, nil
  BigButton.holder:SetAlpha(BigButton.stays and 1 or 0.35)
  paintFight()
  ns.Reminders.Update()
  ns.Signals.Update()
end

function BigButton.LeaveCombat()
  Combat.fighting = false
  if not BigButton.look then BigButton.Dress() else BigButton.Refresh() end
  ns.Reminders.Update()
  ns.Signals.Update()
end

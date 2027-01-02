local _, ns = ...

-- A list to pick one from, for when there can be too many for a switch. Closed it is one line with the chosen one. It opens
-- over what is below, and a click anywhere closes it.
-- options() gives { { text, value }, .. }, so that they can change. Call Update after a change.
-- colors(value), optional: the colors of a theme, to show three of them before its name.
local Style, Widgets = ns.Style, ns.Widgets

local HIGH, ROW, EDGE = 30, 28, 3

-- Three discs at x, and the words after them.
local function showColors(owner, x, colors)
  if not owner.Discs then
    owner.Discs = {}
    for i, part in ipairs({ "panel", "text", "accent" }) do
      owner.Discs[part] = Style.Picture(owner, 14, "disc")
      owner.Discs[part]:SetPoint("LEFT", x + (i - 1) * 10, 0)
    end
    owner.Label:SetPoint("LEFT", x + 42, 0)
  end
  for part, disc in pairs(owner.Discs) do Style.Paint(disc, colors[part]) end
end

local function newRow(list, i)
  local b = Widgets.Part(list)
  b:SetHeight(ROW)
  b:SetPoint("TOPLEFT", EDGE, -EDGE - (i - 1) * ROW)
  b:SetPoint("TOPRIGHT", -EDGE, -EDGE - (i - 1) * ROW)
  b.Label:SetPoint("LEFT", 9, 0)
  b.Check = Style.Picture(b, 11, "check", "accent")
  b.Check:SetPoint("RIGHT", -10, 0)
  return b
end

local function newList(picker)
  local list = CreateFrame("Frame", nil, picker)
  list:SetFrameStrata("FULLSCREEN_DIALOG")
  list:SetPoint("TOPLEFT", picker, "BOTTOMLEFT", 0, -4)
  list:SetPoint("TOPRIGHT", picker, "BOTTOMRIGHT", 0, -4)
  list:EnableMouse(true)
  list:Hide()
  Style.Shadow(list)
  Style.Box(list, "round10", "tile")
  Style.Box(list, "edge10", "empty", "BORDER")
  list.Rows = {}
  list:SetScript("OnShow", function()
    picker.Edge:Show()
    list:RegisterEvent("GLOBAL_MOUSE_DOWN")
  end)
  list:SetScript("OnHide", function()
    picker.Edge:Hide()
    list:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    list:Hide() -- also when the window was closed, so that it is not open the next time
  end)
  list:SetScript("OnEvent", function()
    if not list:IsMouseOver() and not picker:IsMouseOver() then list:Hide() end
  end)
  return list
end

function Widgets.Picker(parent, width, options, get, set, colors)
  local picker = CreateFrame("Button", nil, parent)
  picker:SetSize(width, HIGH)
  Style.Box(picker, "round10", "well")
  Style.Hover(picker, "round10")
  picker.Edge = Style.Box(picker, "edge10", "accent", "BORDER")
  picker.Edge:Hide()
  picker.Label = Style.Text(picker, 11)
  picker.Label:SetPoint("LEFT", 12, 0)
  picker.Label:SetPoint("RIGHT", -28, 0)
  picker.Label:SetJustifyH("LEFT")
  picker.Label:SetWordWrap(false)
  Style.Picture(picker, 10, "down", "muted"):SetPoint("RIGHT", -12, 0)

  local function fill(list)
    for _, b in ipairs(list.Rows) do b:Hide() end
    local all = options()
    for i, option in ipairs(all) do
      local b = list.Rows[i] or newRow(list, i)
      list.Rows[i] = b
      b.Label:SetText(option[1])
      if colors then showColors(b, 9, colors(option[2])) end
      b:SetOn(option[2] == get())
      b.Check:SetShown(option[2] == get())
      b:SetScript("OnClick", ns.Combat.Guard(function()
        list:Hide()
        set(option[2])
      end))
      b:Show()
    end
    list:SetHeight(#all * ROW + 2 * EDGE)
  end

  picker:SetScript("OnClick", function()
    picker.List = picker.List or newList(picker)
    fill(picker.List)
    picker.List:SetShown(not picker.List:IsShown())
  end)
  function picker:Update()
    for _, option in ipairs(options()) do
      if option[2] == get() then self.Label:SetText(option[1]) end
    end
    if colors then showColors(self, 12, colors(get())) end
  end
  return picker
end

-- The theme in the settings: the list with colors, and making, changing and deleting one of your own.
local T, own, DB, S, Copy = ns.Themes, ns.Themes.own, ns.DB, ns.Settings, ns.Copy
S.Toggle() openPage("Look")
local function all(text, kind) local found = {} for _, c in ipairs(settingsParts()) do if c:IsVisible() and (c.text == text or c.Label and c.Label:GetText() == text) and (not kind or c:GetObjectType() == kind) then found[#found + 1] = c end end return found end
local function find(text, kind) local f = all(text, kind) return f[#f] end -- the last New and Edit are those of the theme
local function words(text) for _, c in ipairs(settingsParts()) do for _, t in ipairs({ c:GetRegions() }) do if t.GetText and t:GetText() == text and t:IsVisible() then return true end end end return false end
local function title() local r, g, b = S.frame.Title:GetTextColor() return ("%.2f %.2f %.2f"):format(r, g, b) end
local function hex(t) local r, g, b = t:GetVertexColor() return ("%.2f %.2f %.2f"):format(r, g, b) end
-- The game's own window for colors, pretended.
local asked, shown = nil, false
ColorPickerFrame = { SetupColorPickerAndShow = function(self, info) asked, shown, self.swatchFunc = info, true, info.swatchFunc end, GetColorRGB = function(self) return self.r, self.g, self.b end, Raise = function() end, Hide = function() shown = false end }
local function pick(r, g, b) ColorPickerFrame.r, ColorPickerFrame.g, ColorPickerFrame.b = r, g, b asked.swatchFunc() end
local picker = find("Theme") check("Midnight from the start", picker.Label:GetText(), "Midnight") check("a ready-made one cannot be changed", find("Edit"):IsEnabled(), false)
picker:Click() local list = picker.List check("four of them, with colors", list.Rows[4]:IsVisible() and list.Rows[4].Discs.accent:IsVisible(), true)
list.Rows[3]:Click() check("Arcane", DB.ui.theme .. picker.Label:GetText(), "arcaneArcane") check("its colors on the line", hex(picker.Discs.accent), "0.72 0.61 1.00") local arcane = title()
-- Make one.
find("New"):Click() local name = find("Name", "EditBox") check("its name", name:GetText(), "My theme") local back, accent = find("Background"), find("Accent")
check("from the one in use", hex(accent.Fill), "0.72 0.61 1.00")
accent:Click() check("the game's window has the color", math.floor(asked.b * 100), 100) pick(1, 0.5, 0.25) check("the button has it", hex(accent.Fill), "1.00 0.50 0.25") check("and the line behind", T.Colors(T.Id()).accent[1] < 1, true)
asked.cancelFunc() check("cancelled there", hex(accent.Fill), "0.72 0.61 1.00") pick(1, 0.5, 0.25)
back:Click() pick(1, 1, 1) check("white is made dark", hex(back.Fill), "0.16 0.16 0.16") check("the window follows", title() ~= arcane, true) check("nothing is saved yet", #own.List() .. DB.ui.theme, "4arcane")
find("Cancel"):Click() check("cancel: as before", title() .. #own.List(), arcane .. 4) check("the game's window is gone", shown, false) pick(0, 1, 0) check("and changes nothing more", title(), arcane)
find("New"):Click() back:Click() pick(0.06, 0.14, 0.11) accent:Click() pick(1, 0.6, 0.3) name:SetText("Smirre") name:GetScript("OnTextChanged")(name, true) find("Create"):Click()
check("made and used", picker.Label:GetText() .. tostring(DB.ui.theme), "Smirre1") check("on the screen", hex(picker.Discs.accent), "1.00 0.60 0.30") check("the sheet is gone", words("New theme"), false) check("it can be changed", find("Edit"):IsEnabled(), true)
check("the next name", (function() find("New"):Click() local text = name:GetText() find("Cancel"):Click() return text end)(), "My theme")
-- Change and delete.
find("Edit"):Click() check("its own name", name:GetText(), "Smirre") accent:Click() pick(0.3, 0.9, 0.5) openPage("Ready") openPage("Look") check("another page: not changed", hex(picker.Discs.accent) .. own.Find(1).accent[1], "1.00 0.60 0.301")
find("Edit"):Click() accent:Click() pick(0.3, 0.9, 0.5) find("Save"):Click() check("saved", hex(picker.Discs.accent), "0.30 0.90 0.50") check("still one", #own.List(), 5)
find("Edit"):Click() local delete = find("Delete") delete:Click() check("it asks first", delete.Label:GetText() .. #own.List(), "Are you sure?5") delete:Click() check("deleted: the first", picker.Label:GetText() .. #own.List(), "Midnight4")
local fight = InCombatLockdown InCombatLockdown = function() return true end picker:Click() list.Rows[2]:Click() InCombatLockdown = fight check("not in a fight", DB.ui.theme, "midnight") list:Hide()
for i = 1, 6 do own.Add("Number " .. i, { panel = { 0.3 * i / 6, 0.1, 0.05 }, accent = { 1, i / 7, 0.4 } }) end S.Refresh() check("full: New is grey", find("New"):IsEnabled(), false)
DB.ui.theme = 4 ns.BigButton.Dress() S.Refresh() picker:Click() check("ten fit on the screen", list:GetBottom() > 0, true)
report()

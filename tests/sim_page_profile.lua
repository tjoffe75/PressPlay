-- The profile in the settings: a list to pick from, and what lies over the page to make, rename and delete one.
local P, DB, B, S, Copy = ns.Profiles, ns.DB, ns.BigButton, ns.Settings, ns.Copy
S.Toggle() openPage("Look")
local function find(text, kind) for _, c in ipairs(settingsParts()) do if c:IsVisible() and (c.text == text or c.Label and c.Label:GetText() == text) and (not kind or c:GetObjectType() == kind) then return c end end end
local function words(text) for _, c in ipairs(settingsParts()) do for _, t in ipairs({ c:GetRegions() }) do if t.GetText and t:GetText() == text and t:IsVisible() then return true end end end return false end
local picker = find("Profile") check("Default from the start", picker.Label:GetText(), "Default") check("Default cannot be changed", find("Edit"):IsEnabled(), false)
local look = DB.ui.look
-- Make one.
find("New"):Click() local name, from = find("Name", "EditBox"), find("Start from a copy of") check("it lies over the page", words("New profile") and not find("Edit"):IsMouseOver(), true)
check("called after the character", name:GetText(), (UnitName("player"))) check("from the one in use", from.Label:GetText(), "Default") check("no Delete for a new one", find("Delete"), nil)
local function type_(text) name:SetText(text) name:GetScript("OnTextChanged")(name, true) end
type_("") check("no name: cannot", find("Create"):IsEnabled(), false) type_("default") check("taken: cannot", find("Create"):IsEnabled(), false) check("and it says so", words(Copy.profileTaken), true)
name:GetScript("OnEscapePressed")(name) check("Esc takes it back", name:GetText(), (UnitName("player")))
find("Cancel"):Click() check("cancel: nothing is made", #P.List() .. tostring(words("New profile")), "1false")
DB.ui.look = "bar" B.Dress() find("New"):Click() type_("Raid") find("Create"):Click()
check("made and used", picker.Label:GetText() .. DB.ui.look, "Raidbar") check("the sheet is gone", words("New profile"), false) check("now it can be changed", find("Edit"):IsEnabled(), true)
find("New"):Click() type_("Solo") from:Click() local rows = from.List.Rows check("what to copy", rows[1].Label:GetText() .. rows[2].Label:GetText() .. rows[3].Label:GetText(), "DefaultRaidNothing") check("the one in use is marked", rows[2].Check:IsShown() and not rows[1].Check:IsShown(), true)
rows[3]:Click() check("the list closes", from.List:IsShown(), false) check("nothing", from.Label:GetText(), "Nothing") find("Create"):Click() check("as for a new player", DB.ui.look, "circle") check("it is on the screen", B.looks.circle.frame:IsVisible() and not B.looks.bar.frame:IsVisible(), true)
-- Change between them.
picker:Click() local list = picker.List check("the list is open", list:IsVisible(), true) check("three of them", list.Rows[3]:IsVisible() and not (list.Rows[4] and list.Rows[4]:IsVisible()), true) check("it has the width of the line", math.floor(list:GetWidth() + 0.5), math.floor(picker:GetWidth() + 0.5))
list.Rows[2]:Click() check("the other look at once", DB.ui.name .. tostring(B.looks.bar.frame:IsVisible()), "Raidtrue")
picker:Click() picker:Click() check("a second click closes it", list:IsShown(), false) picker:Click() list:GetScript("OnEvent")(list, "GLOBAL_MOUSE_DOWN") check("a click elsewhere too", list:IsShown(), false)
picker:Click() S.Toggle() S.Toggle() check("closed with the window", list:IsShown(), false)
-- Rename and delete.
find("Edit"):Click() check("its name", name:GetText(), "Raid") check("nothing to copy from", find("Start from a copy of"), nil) type_("Group") find("Save"):Click() check("another name", picker.Label:GetText(), "Group")
find("Edit"):Click() openPage("Ready") openPage("Look") check("another page: the sheet is gone", words("Change this profile"), false)
find("Edit"):Click() local delete = find("Delete") delete:Click() check("it asks first", delete.Label:GetText() .. #P.List(), "Are you sure?3") delete:Click() check("deleted: Default", picker.Label:GetText() .. #P.List(), "Default2")
local fight = InCombatLockdown InCombatLockdown = function() return true end picker:Click() list.Rows[2]:Click() InCombatLockdown = fight check("not in a fight", P.Id(), 0) list:Hide()
for i = 1, 12 do P.New("Group number " .. i) end S.Refresh() check("full: New is grey", find("New"):IsEnabled(), false)
P.Use(P.List()[4][2]) ns.BigButton.Dress() S.Refresh() picker:Click() check("ten fit on the screen", list:GetBottom() > 0, true)
report()

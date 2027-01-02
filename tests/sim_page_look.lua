-- A picture of this page of the settings.
known[3552] = true refresh() ns.Settings.Toggle()
openPage("Look")
check("the page is shown", ns.Settings.frame.Pages[4]:IsShown(), true)
local function words(text) for _, c in ipairs(settingsParts()) do for _, t in ipairs({ c:GetRegions() }) do if t.GetText and t:GetText() == text and t:IsVisible() then return true end end end return false end
check("where it is, here", words("Position") and words("Lock position") and words("Travel on the right"), true) check("the keys are not", words("Key bindings"), false)
local lock for _, c in ipairs(settingsParts()) do if c.text == "Lock position" then lock = c end end
check("how to move it", words("Hold Shift and drag to move it."), true) lock:Click() check("locked", ns.DB.ui.locked and words("Locked. Turn off Lock position to move it."), true) lock:Click() check("and not", ns.DB.ui.locked, false)
local size for _, c in ipairs(settingsParts()) do if c.text == "Size" and c.Slider and c:IsVisible() then size = c end end
local DB, B, slider = ns.DB, ns.BigButton, size.Slider
local wheel, drag = size:GetScript("OnMouseWheel"), slider:GetScript("OnValueChanged")
check("from the start", size.Label:GetText() .. " " .. slider:GetValue(), "100% 100")
drag(slider, 135, true) check("dragged", size.Label:GetText() .. " " .. DB.ui.scale, "135% 1.35") check("the button follows at once", math.floor(B.holder:GetScale() * 100 + 0.5), 135)
drag(slider, 82.3, true) check("in steps of five", DB.ui.scale, 0.8)
wheel(size, 1) check("the wheel: larger", size.Label:GetText(), "85%") wheel(size, -1) wheel(size, -1) check("and smaller", size.Label:GetText(), "75%")
drag(slider, 50, true) wheel(size, -1) check("not less than the least", DB.ui.scale, 0.5) drag(slider, 200, true) wheel(size, 1) check("not more than the most", DB.ui.scale, 2)
drag(slider, 100, false) check("only the player changes it", DB.ui.scale, 2) size:Update()
local locked = InCombatLockdown InCombatLockdown = function() return true end drag(slider, 100, true) InCombatLockdown = locked
check("not in a fight", DB.ui.scale .. " " .. slider:GetValue(), "2 200")
for _, old in ipairs({ 0.8, 1, 1.25, 1.35 }) do check("what was saved stays", DB.Clean({ scale = old }).scale, old) end
for _, odd in ipairs({ 0, 0.1, 7, "x" }) do check("odd sizes are mended", DB.Clean({ scale = odd }).scale, 1) end
drag(slider, 135, true) -- for the picture
report()

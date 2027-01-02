-- A picture of this page of the settings.
known[3552] = true refresh() ns.Settings.Toggle()
openPage("Controls")
check("the page is shown", ns.Settings.frame.Pages[2]:IsShown(), true)
local function words(text) for _, c in ipairs(settingsParts()) do for _, t in ipairs({ c:GetRegions() }) do if t.GetText and t:GetText() == text and t:IsVisible() then return true end end end return false end
check("the keys are here", words("Key bindings"), true)
check("where it is stands on the page Look", words("Lock position") or words("Travel on the right"), false)
report()

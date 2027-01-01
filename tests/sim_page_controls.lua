-- A picture of this page of the settings.
known[3552] = true refresh() ns.Settings.Toggle()
ns.Settings.frame.Tabs.Buttons[3]:Click()
check("the page is shown", ns.Settings.frame.Pages[3]:IsShown(), true)
report()

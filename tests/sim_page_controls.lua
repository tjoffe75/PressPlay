-- A picture of this page of the settings.
known[3552] = true refresh() ns.Settings.Toggle()
openPage("Controls")
check("the page is shown", ns.Settings.frame.Pages[2]:IsShown(), true)
report()

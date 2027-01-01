-- A picture of this page of the settings.
known[3552] = true refresh() ns.Settings.Toggle()
openPage("Look")
check("the page is shown", ns.Settings.frame.Pages[4]:IsShown(), true)
report()

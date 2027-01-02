-- Themes of the player's own: saved for the account, chosen for each profile.
local T, own, P, DB = ns.Themes, ns.Themes.own, ns.Profiles, ns.DB
check("the ready-made ones from the start", #own.List(), 4) check("none of them can be changed", own.Find("midnight"), nil)
local function new(name) return own.Add(name, { panel = { 0.1, 0.05, 0.2 }, accent = { 1, 0.5, 0.3 } }) end
local a = new(" Smirre ") check("made", a, 1) check("its name is tidy", own.Find(a).name, "Smirre") check("not used by itself", DB.ui.theme, "midnight")
check("the same name", new("smirre"), nil) check("nor a ready-made one", new("Slate"), nil) check("no name", new(" "), nil)
DB.ui.theme = a ns.BigButton.Dress() check("used", T.Colors(T.Id()).accent[2], 0.5)
-- Each profile has its own, and all see the same list.
local p = P.New("Raid", P.DEFAULT) P.Use(p) check("a copy has the same theme", DB.ui.theme, a) check("the themes are not in the profile", DB.ui.themes, nil)
DB.ui.theme = "slate" P.Use(0) check("the other one keeps its own", DB.ui.theme, a) P.Use(p) DB.ui.theme = a P.Use(0)
-- Saved and loaded.
DB.Load() check("remembered", DB.ui.theme .. own.Find(a).name .. PressPlayDB.profiles[1].theme, "1Smirre1")
DB.Reset() check("reset: another theme, but it is still there", DB.ui.theme .. #own.List(), "midnight5")
DB.ui.theme = a own.Rename(a, "Fox") check("another name", own.Find(a).name, "Fox")
own.Delete(a) check("deleted: the first", T.Id(), "midnight") check("it can be shown", pcall(ns.BigButton.Dress), true) P.Use(p) check("in the other profile too", T.Id(), "midnight")
check("an id is never used again", new("Next"), 2) DB.Load() check("and the profile is mended", DB.ui.theme, "midnight") P.Use(0)
for i = 1, 12 do new("No " .. i) end check("at most", #own.List(), own.MOST) check("full", own.IsFull(), true)
-- Odd saved data.
local good = { 0.1, 0.1, 0.1 }
local odd = DB.Clean({ theme = 3, themes = { "x", { id = 1, name = "A" }, { id = 2, name = "B", panel = good, accent = { 1, 2, 3 } }, { id = 3, name = "C", panel = good, accent = good },
  { id = 4, name = "D", panel = good, accent = { 0, 0 / 0, 0 } } }, profiles = { { id = 1, name = "P", theme = 3 }, { id = 2, name = "Q", theme = 4 } } })
check("mended", #odd.themes .. odd.theme .. odd.profiles[1].theme .. odd.profiles[2].theme, "133midnight") check("no list", #DB.Clean({ themes = 7 }).themes, 0)
report()

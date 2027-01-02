-- Profiles: a look, a place and what is shown, under a name. What a player had before is Default, and is not touched.
local P, DB, B = ns.Profiles, ns.DB, ns.BigButton
-- A player from before there were profiles.
PressPlayDB = { look = "bar", theme = "light", scale = 1.2, x = 50, hide = { minimap = true }, classes = { MAGE = { off = { food = true } } } } PressPlayCharDB = { choice = { armor = "ice" } }
DB.Load() check("nothing is moved, and Light is now Arcane", DB.ui == PressPlayDB and DB.ui.look .. DB.ui.theme .. DB.ui.scale .. DB.ui.x, "bararcane1.250") check("it is Default", P.Id(), P.DEFAULT) check("the class is as it was", DB.class.off.food, true)
check("one in the list", #P.List(), 1)
-- A copy.
local a = P.New("  Raid ", P.DEFAULT) check("made, not used", P.Id(), 0) P.Use(a)
check("a copy", DB.ui.look .. DB.ui.theme .. DB.ui.scale .. tostring(DB.ui.hide.minimap), "bararcane1.2true") check("its name is tidy", DB.ui.name, "Raid") check("without the classes", DB.ui.classes, nil)
DB.ui.look, DB.ui.hide.minimap, DB.ui.hide.hold = "free", nil, true check("the first one is not changed", PressPlayDB.look .. tostring(PressPlayDB.hide.minimap) .. tostring(PressPlayDB.hide.hold), "bartruenil")
check("what is kept ready goes with the class", DB.class.off.food, true) check("how many too", DB.Amount("water"), 20)
local b = P.New("Solo") P.Use(b) check("from nothing", DB.ui.look .. DB.ui.theme .. DB.ui.scale, "circlemidnight1")
local c = P.New("Copy", a) P.Use(c) check("a copy of a copy", DB.ui.look .. tostring(DB.ui.hide.hold), "freetrue")
-- Names.
check("no name", P.New("   "), nil) check("the same name", P.New("rAID"), nil) check("nor Default", P.New("default"), nil) check("no colors", DB.Clean({ profiles = { { id = 1, name = "|cffff0000Red" } } }).profiles[1].name, "cffff0000Red")
P.Rename(c, "Raid") check("not the name of another", DB.ui.name, "Copy") P.Rename(c, "COPY") check("its own in capitals", DB.ui.name, "COPY")
-- Saved and loaded again.
DB.Load() check("this character remembers", P.Id() .. DB.ui.name, c .. "COPY") PressPlayCharDB = {} DB.Load() check("another has Default", P.Id(), 0) PressPlayCharDB = { profile = c } DB.Load()
P.Delete(a) check("another one deleted: still here", P.Id(), c) P.Delete(c) check("its own deleted: Default", P.Id() .. DB.ui.look, "0bar")
local d = P.New("Next") check("an id is never used again", d > c, true) PressPlayCharDB = { profile = c } DB.Load() check("who had the deleted one gets Default", P.Id(), 0)
P.Delete(0) check("Default cannot be deleted", #P.List(), 3) P.Rename(0, "X") check("nor renamed", P.List()[1][1], "Default")
-- Reset all.
P.Use(d) DB.ui.look, DB.ui.x = "bar", 99 DB.Reset() check("reset: this one", DB.ui.look .. DB.ui.x .. DB.ui.name, "circle0Next") check("still in use", P.Id(), d) check("Default is not touched", PressPlayDB.look, "bar") check("nor the others", #P.List(), 3)
P.Use(0) DB.Reset() check("Default reset: the others stay", DB.ui.look .. #P.List(), "circle3") check("and the saved table is in use", DB.ui == PressPlayDB and DB.account == PressPlayDB, true)
-- No more than there is room for.
for i = 1, 20 do P.New("No " .. i) end check("at most", #P.List(), P.MOST) check("full", P.IsFull(), true)
-- Odd saved data.
local odd = DB.Clean({ lastProfile = "x", profiles = { "x", { id = 2 }, { id = "3", name = "A" }, { id = 4, name = "B", look = "odd", hide = 5 }, { id = 4, name = "C" } } })
check("mended", #odd.profiles .. odd.profiles[1].look .. type(odd.profiles[1].hide) .. odd.lastProfile, "1circletable4") check("no list", #DB.Clean({ profiles = 7 }).profiles, 0)
B.Dress() report()

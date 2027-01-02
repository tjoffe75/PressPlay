-- class: SHAMAN
-- The row of totems: what is there, what a click puts down, the list at a right-click, and what stands, also when the game hides it.
local R, T, DB, B, class = ns.TotemRow, ns.Totems, ns.DB, ns.BigButton, ns.Class
local row = R.row
local by = {} for _, b in ipairs(row.Buttons) do by[b.element.key] = b end
local function learn(...) for _, id in ipairs({ ... }) do known[id] = true end R.Refresh() end
local function shown() local list = {} for _, b in ipairs(row.Buttons) do if b:IsVisible() then list[#list + 1] = b.element.key end end if row.Call:IsVisible() then list[#list + 1] = "call" end return table.concat(list, " ") end
local function casts(b) return b:GetAttribute("type1") == "spell" and b:GetAttribute("spell1") or nil end
local function inList(b) local list = {} for _, t in ipairs(b.Menu.Tiles) do if t:IsShown() then list[#list + 1] = t.choice.key end end return table.concat(list, " ") end
local function tile(b, key) for _, t in ipairs(b.Menu.Tiles) do if t.choice.key == key then return t end end end
-- What is learned.
known = {} R.Refresh() check("nothing before level 4", row:IsShown(), false)
learn(8071) check("level 4", shown(), "earth") check("Stoneskin", casts(by.earth), 8071) local narrow = row:GetWidth()
learn(3599, 8075) check("level 10", shown(), "earth fire") check("Strength of Earth first", casts(by.earth), 8075) check("the row grows", row:GetWidth() > narrow, true)
learn(5394, 8160, 66842) check("level 24", shown(), "earth fire water call") check("the highest rank", casts(by.earth), 8160) check("Call of the Elements", casts(row.Call), 66842)
learn(8177, 2484, 8143) check("level 30", shown(), "earth fire water air call") check("the list: only what is learned", inList(by.earth), "strength stoneskin tremor earthbind")
-- The list opens at a right-click. A click in it puts that one down, and then the button does too.
check("closed from the start", by.earth.Menu:IsShown(), false) secureClick(by.earth, "RightButton") check("open", by.earth.Menu:IsVisible(), true)
secureClick(by.fire, "RightButton") check("one at a time", by.earth.Menu:IsShown(), false) secureClick(by.fire, "RightButton") check("again: closed", by.fire.Menu:IsShown(), false)
secureClick(by.earth, "LeftButton") check("a left-click opens nothing", by.earth.Menu:IsShown(), false)
secureClick(by.earth, "RightButton") local tremor = tile(by.earth, "tremor") check("what a click there does", casts(tremor), 8143)
check("the chosen one is marked", tile(by.earth, "strength").Fill:IsShown() and not tremor.Fill:IsShown(), true)
secureClick(tremor, "LeftButton") check("it closes", by.earth.Menu:IsShown(), false) check("the button has it", casts(by.earth), 8143) check("it is saved", DB.char.choice.earth, "tremor")
R.Refresh() check("and it stays", casts(by.earth), 8143) secureClick(by.earth, "RightButton") check("now this one is marked", tremor.Fill:IsShown(), true) secureClick(by.earth, "RightButton")
-- Changed in a fight, when the addon itself may not touch the button: nothing of ours does, and afterwards all agree.
local Locked, touched = InCombatLockdown, 0 InCombatLockdown = function() return true end B.EnterCombat()
local set = by.earth.SetAttribute by.earth.SetAttribute = function(...) touched = touched + 1 return set(...) end
secureClick(by.earth, "RightButton") secureClick(tile(by.earth, "stoneskin"), "LeftButton") check("a fight: picked", casts(by.earth), 8071)
known[8154] = true R.Refresh() by.earth.SetAttribute = nil check("a fight: a new rank waits", casts(by.earth), 8071) check("a fight: saved", DB.char.choice.earth, "stoneskin") check("a fight: nothing of ours touched it", touched, 0) check("not dimmed", row:GetEffectiveAlpha(), 1)
InCombatLockdown = Locked B.LeaveCombat() R.Refresh() check("after it", casts(by.earth), 8154)
secureClick(by.earth, "RightButton") secureClick(tile(by.earth, "tremor"), "LeftButton") R.Refresh() check("back to the one before", casts(by.earth), 8143)
DB.char.choice = {} R.Refresh() local first = casts(by.earth) secureClick(by.earth, "RightButton") secureClick(tile(by.earth, "stoneskin"), "LeftButton") DB.char.choice = {} R.Refresh() check("picked, and then all reset", casts(by.earth), first)
DB.char.choice.earth = "tremor" R.Refresh()
-- What stands.
local function looks(b) return b.Standing:GetAlpha() .. b.Empty:GetAlpha() end
local function now(b) b.Timer:UpdateFontString() return b.Time:GetText() or "" end
check("none stands", looks(by.earth), "01") check("its name is there", by.earth.Name:GetText(), "Earth")
standing[2] = { 136098, 255 } R.Paint() check("it stands", looks(by.earth), "10") check("the time left", now(by.earth), "4:15") check("its own picture", by.earth.Now:GetTexture(), 136098) check("only that one", looks(by.fire), "01")
standing[1] = { 135825, 42 } R.Paint() check("seconds", now(by.fire), "42") standing = {} R.Paint() check("gone", looks(by.earth) .. looks(by.fire), "0101") check("no time", now(by.earth), "")
-- The same when the game hides it. SetDuration takes the real one: only the game can look in it.
for _, b in ipairs(row.Buttons) do local real = b.Timer.SetDuration b.Timer = { SetDuration = function(_, d) b.given = d end } end
hidden, standing[2] = true, { 136098, 255 } local ok, err = pcall(R.Paint) check("hidden: no error", ok or err, true) check("hidden: handed on", by.earth.given and by.earth.given.real ~= nil, true) hidden, standing = false, {}
-- Key bindings, settings, and where it is.
local listed = {} for i = 1, GetNumBindings() do listed[GetBinding(i) or 0] = true end
for _, b in ipairs({ by.earth, by.fire, by.water, by.air, row.Call }) do local c = "CLICK " .. tostring(b:GetName()) .. ":LeftButton" check(c .. " is in the menu", listed[c], true) check(c .. " has a name", type(_G["BINDING_NAME_" .. c]), "string") end
DB.ui.hide.totems = true B.Dress() check("turned off", row:IsShown(), false) check("the key binding still works", casts(by.earth), 8143) DB.ui.hide = {} B.Dress() check("and on", row:IsShown(), true)
for _, look in ipairs({ "circle", "bar", "free" }) do
  DB.ui.look = look B.Dress() local words = B.look.frame.Note
  check(look .. ": under the button", row:GetTop() < (words and words:GetBottom() or B.holder:GetBottom()), true) check(look .. ": in the middle", math.abs(row:GetCenter() - (words and B.action or B.holder):GetCenter()) < 1, true)
  DB.ui.totemX, DB.ui.totemY = 300, 50 B.Dress() check(look .. ": moved by hand only in Free", math.abs(row:GetCenter() - UIParent:GetCenter() - 300) < 1, look == "free") DB.ui.totemX, DB.ui.totemY = nil, nil
end
check("mended", DB.Clean({ totemX = "x" }).totemX, nil)
DB.ui.y = -270 DB.ui.look = "circle" B.Dress() for _, e in ipairs(class.totems) do for _, c in ipairs(e.choices) do known[c.spells[1]] = true end end R.Refresh()
secureClick(by.water, "RightButton") check("no room below: it opens upwards", by.water.Menu:GetBottom() > by.water:GetTop(), true) secureClick(by.water, "RightButton")
DB.ui.y = 200 B.Dress() secureClick(by.water, "RightButton") check("room: downwards", by.water.Menu:GetTop() < by.water:GetBottom(), true)
-- The lists are true: every rank has the name, and the order of ranks is that of the levels.
for _, e in ipairs(class.totems) do for _, c in ipairs(e.choices) do for _, id in ipairs(c.spells) do check("totem " .. id, C_Spell.GetSpellName(id), c.name .. " Totem") end end end
check("call", C_Spell.GetSpellName(class.totems.call.spells[1]), class.totems.call.name)
DB.ui.look = "free" B.Dress() secureClick(by.water, "RightButton") DB.ui.totemX, DB.ui.totemY = 300, -340 B.Place() check("moved to the bottom: upwards", by.water.Menu:GetBottom() > by.water:GetTop(), true) DB.ui.totemX, DB.ui.totemY = nil, nil
DB.ui.look, DB.ui.y = "circle", 100 B.Dress() for _, b in ipairs(row.Buttons) do b.Timer = { SetDuration = function() end } end
standing = { [1] = { 135825, 42 }, [2] = { 136098, 255 } } R.Paint() report()

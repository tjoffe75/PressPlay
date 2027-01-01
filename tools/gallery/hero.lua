-- The first picture: everything at once, where it is in a fight. A proc, the shield round the mage and the button.
known[11426], known[400647], known[400624], auras[1460], auras[6117] = true, true, true, true, true
bags[2288], bags[5514] = 20, 1
for _, need in ipairs(ns.Class.needs) do for i, item in ipairs(need.items or {}) do bags[item] = need.kind == "set" and (i == 1 and 1 or 0) or 20 end end
bags[22895] = nil
local alerts = ns.Class.reminders[1]
ns.DB.Proc(alerts.key).gauge = "arcs"
ns.DB.class.hidden.meal = true -- room for the number of the shield
look("circle") ns.Settings.Toggle() openPage("Alerts") ns.Alerts.Preview() ns.Holds.Preview()
local fingers
for _, proc in ipairs(ns.Class.procs) do if proc.key == "fingers" then fingers = ns.Alerts.Spot(proc, 1).Example end end
local arcs = ns.ShieldGauge.Example(alerts, "arcs")
PressPlaySettings:Hide()
world("far")
caption("Less to remember, more time to play", "PressPlay for WoW: Forever. Ready for mages, more classes will follow.")
place(fingers, -20, 215, 1.9)
place(arcs, -20, -90, 1.5)
place(ns.Button.holder, 485, -340, 1.7) -- to the right, so that it is calm under the mage
local function point(x, y, title, line, side)
  text(38, x, y, title, BLUE, side) text(27, x, y - 48, line, SOFT, side)
end
point(330, 225, "See your procs", "The spell to press, and the time left", "LEFT")
point(330, -60, "See your shield", "How much it can still take", "LEFT")
point(-20, -315, "Stay prepared", "One button for the next thing to do")

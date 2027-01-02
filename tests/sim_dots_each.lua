-- class: WARRIOR
-- What is on the target and who cast it, how many there are of it, and taking one of them away.
local D, DB, B, W = ns.Dots, ns.DB, ns.BigButton, ns.AuraWatch
local asked, Add = {}, W.Add W.Add = function(c, key, filter, what, fill) asked[key] = filter Add(c, key, filter, what, fill) end
D.place, D.containers, D.mine, D.looks, D.lacks, D.examples, D.spots = nil, {}, {}, {}, {}, {}, {}
for _, dot in ipairs(ns.Class.dots) do known[dot.spells[1]] = true end
ns.Game.IsFoe = function() return true end B.Dress()
check("only my own Rend", asked.rend, "HARMFUL|PLAYER") check("anybody's Sunder Armor", asked.sunder, "HARMFUL") check("anybody's shout on me", asked.shout, "HELPFUL")
for _, way in ipairs({ "icons", "bars" }) do DB.ui.dots = way B.Dress()
  check(way .. ": a number for Sunder", D.looks[way].sunder.Count ~= nil, true) check(way .. ": none for Rend", D.looks[way].rend.Count, nil)
  check(way .. ": the number is over the time left", D.looks[way].sunder.Count:GetParent():GetFrameLevel() > D.looks[way].sunder.Bar:GetFrameLevel(), true)
  check(way .. ": no number while it is missing", D.lacks[way].sunder.Count:IsShown(), false)
end
DB.ui.dots = "icons" B.Dress() ns.Settings.Toggle() openPage("Controls")
local function icon(key) for _, c in ipairs(settingsParts()) do if c.dot and c.dot.key == key then return c end end end
check("an icon for each", icon("clap"):IsVisible(), true) local wide = D.place:GetWidth()
icon("clap"):Click() check("taken away", D.Hidden(icon("clap").dot), true) check("gone from the screen", D.examples.icons.clap:IsVisible(), false) check("no gap after it", D.place:GetWidth() < wide, true)
check("dim on the page", icon("clap").Icon:GetAlpha() < 0.5, true) ns.Settings.Toggle() check("gone while playing", D.lacks.icons.clap:IsVisible(), false) check("the rest is there", D.lacks.icons.rend:IsVisible(), true)
ns.Settings.Toggle() openPage("Controls") icon("clap"):Click() check("and back", D.examples.icons.clap:IsVisible(), true)
known[6343] = nil B.Dress() ns.Settings.Refresh() check("not learned: not on the page", icon("clap"):IsVisible(), false) known[6343] = true B.Dress() ns.Settings.Refresh()
icon("demoralizing"):Click() report()

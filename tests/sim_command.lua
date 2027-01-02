-- The short command, also when another addon already has it.
local Command, Copy = ns.Command, ns.Copy
local said = {} local print_ = ns.Print ns.Print = function(text) said[#said + 1] = text end
check("nobody else has it: /pp", Command.short, "/pp") check("the game knows both", SLASH_PRESSPLAY1 .. SLASH_PRESSPLAY2, "/pressplay/pp")
check("looking again changes nothing", Command.Choose() or Command.short, "/pp")
-- Another addon.
SLASH_SOMEBODY1, SLASH_SOMEBODY2, SlashCmdList.SOMEBODY = "/somebody", "/PP", function() end
Command.Choose() check("taken, also in capitals: another one", Command.short, "/ppl") check("the game knows it", SLASH_PRESSPLAY2, "/ppl") check("the long one stays", SLASH_PRESSPLAY1, "/pressplay")
ns.Settings.Hide() SlashCmdList.PRESSPLAY("lock") check("the help says the one that works", said[#said], "Locked. Type /ppl lock to unlock it.") SlashCmdList.PRESSPLAY("unlock")
ns.OptionsPage.Toggle() local found = false
local function look(f) for _, r in ipairs({ f:GetRegions() }) do if r.GetText and r:GetText() == "You can also type /ppl." then found = true end end for _, c in ipairs({ f:GetChildren() }) do look(c) end end
look(ns.OptionsPage.page) check("and so does the page in the game's menu", found, true) ns.OptionsPage.Toggle()
-- One that the game has already read, and then left out of the list.
local known_ = hash_SlashCmdList hash_SlashCmdList = { ["/PPL"] = function() end } Command.Choose() check("known to the game only: the next", Command.short, "/prp")
-- All of them.
SLASH_SOMEBODY3 = "/prp" Command.Choose() check("all taken: the long one", Command.short, "/pressplay") check("nothing is taken from the others", SLASH_PRESSPLAY2, nil)
check("the others keep theirs", SLASH_SOMEBODY2, "/PP")
SLASH_SOMEBODY1, SLASH_SOMEBODY2, SLASH_SOMEBODY3, SlashCmdList.SOMEBODY, hash_SlashCmdList = nil, nil, nil, nil, known_
Command.Choose() check("free again", Command.short, "/pp") ns.Print = print_
report()

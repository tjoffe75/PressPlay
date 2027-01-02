# PressPlay

PressPlay makes your class easier to play in WoW: Forever. It keeps you prepared, and puts what you use often in one place. It picks the class by itself. It also lights up when you get a proc, and shows how much is left of your shield. **Mage**, **Priest**, **Warlock**, **Paladin**, **Hunter**, **Warrior**, **Druid** and **Shaman** are there; more classes are planned.

- `/pressplay` (or `/pp`; when another addon has that one it is `/ppl` or `/prp`) or a right-click on the button opens the settings. They are also in the game's menu under Options, AddOns. `/pressplay travel` opens Travel.
- The button and Travel can be bound under Key Bindings, AddOns.

## Install by hand

Put the folder `PressPlay` and those that begin with `PressPlay_` in `World of Warcraft\_forever_\Interface\AddOns`, and start the game again. A `/reload` is not enough for new files.

## Clicks

| Where | Left-click | Right-click |
|---|---|---|
| The big button | casts what is missing, on you and then on your group | opens the settings |
| Water, food and mana gem | drinks, eats or uses it | conjures more |
| Intellect in the bar | casts it on your target, or on you | casts it on you |
| Armor in the bar | casts it on you | casts it on you |
| A blessing in the window Blessings | another one for that class | one player gets another |
| Anything, with Shift held | drag to move it | locks it where it is (`/pp lock` too) |
| Water and food, with a trade window open | puts a stack of the best the other player can use in the trade | conjures for their level |
| A hunter's pet | calls it, or revives it | revives it |
| A warrior's stance, a druid's form | changes to it | |
| Food for the pet | feeds it | opens the list of what it may eat |
| A city in Travel | teleport | portal |
| A blessing in the row of blessings | your target, or you | their whole class |

The small buttons can be turned off in the settings, and Travel can change sides with them (in the bar it moves to the other end). Keys for everything, also each teleport and portal, are in the game's own menu for key bindings under **PressPlay**. A class with new water, food or cities adds its keys to its own `Bindings.xml`; the tests say so if one is missing.

## The logo

Drawn in `tools/icon/*.svg`. `python tools/icon/render.py` makes `PressPlay/Media/icon.tga` (minimap and AddOns list) and `tools/icon/curseforge.png` (512 px, uploaded by hand to the project page). The text of that page is in `tools/curseforge.md`.

## How the code is built

`PressPlay` is the shared part. Each class is a folder of its own beside it, and the game loads it only when a character of that class logs in. A download holds all the folders.

Files below are in `PressPlay`.

| Part | Job |
|---|---|
| `Core/Command.lua` | What the player can type: /pressplay, and the first short one that is free. |
| `Core/Main.lua` | The events of the game, and the start. |
| `Core/Game.lua` | What the addon asks the game: spells, bags, buffs, the pet and the group. The tests put their own answers there. |
| `Core/Needs.lua` | The engine: what is missing, and what comes next. No frames, no class names. |
| `Core/Forms.lua` | Which form or stance the player is in. A need says with `noForm` that it waits there. |
| `Core/DotSets.lua` | Which of the `dots` it is time for: those of the form the player is in, or those for a friend. |
| `Core/ProcCount.lua` | How many there are of a proc in a fight, where the game hides the number, and when the number the player has picked is reached. |
| `Core/Combos.lua` | One button for two things at once, such as food and water. A class lists them in `combos`. |
| `Core/Trade.lua` | What the small buttons do while a trade window is open. |
| `Core/CastTarget.lua` | Who the last cast of the player is for. |
| `Core/Given.lua` | Who has what the player gave away, and for how long, such as a soul stored. A need says it in `leaves`. |
| `Core/Announce.lua` | Tells the group about a spell that others must help with. A class names it in `announce`. |
| `Core/Later.lua` | Looks at something again when some time has passed. |
| `Core/Reagents.lua` | What a spell uses up, such as runes or a shard: how many are left, and if there are none. |
| `Core/Choices.lua` | Which one it is when there are several, such as armors, pets or stones. |
| `Core/Totems.lua` | Which totem the player has chosen of each element, and what is learned. |
| `Core/Kinds.lua` | The kinds of needs: buff, item, set and pet. |
| `Core/FightBuff.lua` | A buff that is cast in a fight too, such as one that costs rage: the big button stays with it there. A need says it with `lasts`. |
| `Core/Weapon.lua` | The kind weapon: what is put on a weapon, also when it is made first and there are two to change between. |
| `Core/OnePerGiver.lua` | Buffs of which each giver can have only one on each player, such as blessings: which one to give, after class or after what is agreed in the group. |
| `Core/GroupBuffs.lua` | Who in the party or raid misses a buff. |
| `Core/DB.lua` | Saved settings: for the account, for each class, for each character. |
| `Core/NamedList.lua` | A list of the player's own things with names: make, rename, delete. Profiles and themes use it. |
| `Core/Themes.lua` | The themes: only colours, each named by what it is for. Also the player's own, where all is worked out from two colours so that the words can be read. |
| `Core/Profiles.lua` | The look, the places and what is shown, under a name: make, copy, change between, rename, delete. |
| `Core/Classes.lua` | Loads the part for the player's class, and checks it. |
| `Core/Combat.lua` | The only place that asks if the game has locked the buttons, and knows if a fight goes on. |
| `UI/Style.lua`, `UI/Widgets.lua` | Small parts (text, boxes, icons) and bigger ones (window, tile, switch). |
| `UI/Feedback.lua` | The light under the mouse on everything that casts. |
| `UI/Secure.lua` | Buttons that cast. |
| `UI/BigButton.lua` | The big button: what it does now, and the look it wears. |
| `UI/SmallButtons.lua` | The small ones, such as food and gems, and single spells: a class lists those in `extras`. One with `choices` has two spells, one for each click, and one with `form` is a stance, with a ring while the player is in it. |
| `UI/SpellRow.lua` | A row of buttons with a spell for each click, such as cities or blessings: in a window of the class, or always there in the look Free. A class gives the list in `Spells`. |
| `UI/Counter.lua` | How many the player has of one thing, always shown. A class names it in `counter`. |
| `UI/TotemRow.lua` | The row of totems: a button and a list for each element, what stands and for how long, and one for all at once. A class gives the list in `totems`. |
| `UI/Keys.lua` | The key bindings. |
| `UI/MinimapIcon.lua`, `UI/OptionsPage.lua` | The icon at the minimap, and our page in the game's options. |
| `UI/Holds.lua` | The bar for spells that hold an enemy, such as Polymorph. A class lists them in `holds`. |
| `UI/Dots.lua` | The player's own spells on the target, or on the player, with the time left and how many there are, as icons or bars. Each can be taken away. Which of them it is time for is in `Core/DotSets.lua`. A class lists them in `dots`. |
| `UI/Alerts.lua` | The icons that light up: how they look, which of them go with the talents, and the groups: their size, their direction, and no gaps. |
| `UI/Procs.lua` | Those for a proc, such as a free spell. A class lists them in `procs`. |
| `UI/ShieldGauge.lua` | How much is left of a shield: a ring round the icon, or two arcs round the character. |
| `UI/Reminders.lua` | Those for a shield that is missing. A class lists them in `reminders`. |
| `UI/Signals.lua` | Those we light ourselves: what should not be on, such as what a pet does by itself in a group (a class lists them in `warnings`), and spells that can only be cast for a moment (`openings`). |
| `UI/AuraWatch.lua` | The game's own frame that shows a buff in combat, and its row without gaps. Holds, Dots and Procs use it. |
| `UI/Move.lua` | Moving and locking it. |
| `UI/Look*.lua` | One file for each look. What the round ones share is in `UI/RoundLooks.lua`. |
| `UI/Picker.lua` | A list to pick one from, for every page that has more to choose from than a switch has room for. |
| `UI/ColorButton.lua` | A button that shows a colour, and opens the game's own window to pick another. |
| `UI/Settings.lua`, `UI/Settings*.lua` | The settings window, and one file for each of its pages. `SettingsChooser.lua` is the line with a list, New and Edit that `SettingsProfile.lua` and `SettingsTheme.lua` use. |
| `../PressPlay_Druid` | Everything only druids have: one list, and the keys. |
| `../PressPlay_Hunter` | Everything only hunters have: `Hunter.lua` is the list, `Core/PetFood.lua` what the pet can eat of what is in the bags and which to give, `UI/FoodButton.lua` the button that feeds it, and `UI/FoodList.lua` the window where food is saved. |
| `../PressPlay_Mage` | Everything only mages have: `Mage.lua` is the list, `UI/Travel.lua` the cities and their window, and the keys. |
| `../PressPlay_Paladin` | Everything only paladins have: `Paladin.lua` is the list, `Core/Blessings.lua` who in the group gives which blessing and who may change it, `Core/PallyPower.lua` the talk with other paladins, also those with the addon PallyPower, `UI/BlessingsWindow.lua` the window for it, and `UI/BlessingsRow.lua` what is in the row of blessings. |
| `../PressPlay_Priest` | Everything only priests have: one list. |
| `../PressPlay_Shaman` | Everything only shamans have: one list. |
| `../PressPlay_Warlock` | Everything only warlocks have: one list, and the keys. |
| `../PressPlay_Warrior` | Everything only warriors have: one list, and the keys. |

**A new class:** make a folder `PressPlay_<Name>` like `PressPlay_Mage`, with one `ns.Classes.Register({ ... })`. For most classes that is only a list, as for the priest; `tests/classes` has a first draft for the one that is left. A window or button only that class has is added with `ns.Classes.AddPart`, like Travel, and a small button that does something of its own with `ns.SmallButtons.AddSort`, like the one that feeds a pet. Nothing in `PressPlay` changes.
A class without such a folder gets a small window that says so, once (`UI/ComingSoon.lua`).
**A new look:** add `UI/Look<Name>.lua` with `ns.Button.RegisterLook`, a line in the `.toc` and its name in `DB.LOOKS`.
**A new page in the settings:** add `UI/Settings<Name>.lua` with `ns.Settings.AddPage`, and a line in the `.toc` where it should stand.
**A new ready-made theme:** add one `add(...)` in `Core/Themes.lua`. The tests check that its words can be read with every class colour they try.
**A new kind of need:** one more in `Core/Kinds.lua`, or in the folder of the class if only that class has it.

Rules: texts live in `Core/Copy.lua` or the class file, shared files never name a class, colours are asked for by name through `Style.Paint`, and code that is needed twice becomes a function.

## Tests

`python tools/check.py` runs every check. What they guard, and the rules for the code, is in `CLAUDE.md`.

`python tests/run_sim.py` runs the addon in WoW UI Simulator (`../wow-ui-sim-0.1.45/wow-ui-sim-v0.1.45-forever-windows-x86_64`, or `--sim DIR`) and saves pictures in `tests/shots`.
`tests/sim_class.lua` and `tests/sim_stress.lua` run once for each class in the game.
`luacheck .` checks the code. `python tools/make_media.py` draws the pictures in `PressPlay/Media` again. `python tools/make_sounds.py` makes the two sounds there (Windows only).

## A new version

Every upload to GitHub is checked there: luacheck, how it is built (`tools/check_rules.py`), and a zip that is built and looked through (`tools/check_package.py`). The simulator only runs on your own computer, so run `python tools/check.py` first. Write what is new in `CHANGELOG.md`, then make a tag such as `v0.1.0`. GitHub builds the zip and puts it under Releases. A new class also needs a line in `.pkgmeta`.

## Licences

Copyright (c) 2026 Hukos. All rights reserved, see `LICENSE`.
The font Inter is under the SIL Open Font License, see `PressPlay/Media/Fonts/OFL-Inter.txt`.

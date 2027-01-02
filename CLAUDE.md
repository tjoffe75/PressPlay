# Working on PressPlay

An addon for WoW: Forever. What each file does, and how to add a class, a look or a theme, is in `README.md`: read it first.

## Checks

`python tools/check.py` runs every one of them, in about a minute. `--quick` leaves out the simulator, for while you work.

| Check | What it guards | Also on GitHub |
|---|---|---|
| `tools/check_rules.py` | how it is built: the rules marked * below | yes |
| `tests/test_rules.py` | that each of those rules really finds a fault | yes |
| luacheck | mistakes, unknown globals, functions that do too much | yes |
| `tests/run_sim.py` | what it does, for all nine classes: clicks, settings, random play, speed, memory | no |
| `tools/check_package.py` | that the zip holds every file and nothing else | yes |

**Before a commit:** all green. **Before a release:** all green on exactly the code that is released, and GitHub green on `main` before the tag.
A check is never turned off or made milder to get something through. If a rule is wrong, change it on purpose and say why.

## Done means

1. It works in every look, in and out of combat, and for a class that does not have it.
2. A test fails without it. A bug gets its test first.
3. `tools/check.py` is green, and the pictures in `tests/shots` have been looked at: they show what tests miss.
4. Settings of players who already use it still work (`Core/DB.lua` mends old ones).
5. `CHANGELOG.md` says what the player gets. `README.md` and this file still tell the truth.
6. It has been tried in the real game before it is called finished. The simulator cannot show real combat, other players or the feel of a click; say what was not tried.

## How it is built

- *The shared part never names a class or its spells. Could another class have something like it? Then the function is shared, and the class only gives the data.
- *A class is a folder of its own, loaded only for that class. Adding one changes nothing in `PressPlay`. If it has to, the shared part is missing something general: build that first, as a commit of its own.
- *Combat is asked about in `Core/Combat.lua` only, and buttons that cast are made and changed in `UI/Secure.lua` only. The game forbids changing them in combat.
- *Colors are asked for by name with `Style.Paint`, so that every theme works.
- *The game's answers about spells, bags and buffs go through `Core/Game.lua`, so that tests can pretend. In combat the game may hide them: "unknown" is not "no".
- *Nothing runs on every frame. Use events; a ticker only while something is shown that needs it.
- A file is named after what it does, in the words the player and the rest of the code use: `LookCircle.lua` is the look
  Circle, `Reminders.lua` what a class lists in `reminders`. The table in it has the same name. When a name on the screen or
  the job of a file changes, the file is renamed in the same change, and so is its test.
- *A file has one job. Past 300 lines of code (comments do not count) the check asks for a look: if it is still one job, leave it; if not, split it. Past 500 it stops.
- *`Core` decides, `UI` shows. Nothing in `Core` draws.
- Words for the player are in `Core/Copy.lua` or the class folder.
- What is needed twice becomes a function. What is not needed yet is not built.
- **As light as it can be.** Every new thing must be worth what it costs; the best change is often one that takes something away. No libraries.
  - A refresh takes under 1 ms (tested; it was about 0.2) and does nothing when nothing has changed.
  - The check asks for a look when the download grows past 150 KB (it was about 205: profiles, the player's own themes, six functions for priests and warlocks, the paladin with its blessings, the hunter with the food for its pet, the warrior, the druid, and the shaman with its totems).
  - What only some players need is not made until they need it.
- Spell and item numbers are looked up, never guessed, and the class exists in WoW: Forever.

## Looking it over

Before a new class, and after every larger function, read through the shared part with fresh eyes: what is there twice, what is no longer used, which file is getting a second job, what does the player have to think about that the addon could know? Fix that before building more.

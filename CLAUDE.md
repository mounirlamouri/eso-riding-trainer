# Riding Trainer — working notes

ESO addon to help with mount training (Riding Skills: Speed, Stamina, Carrying Capacity),
the third member of the Trainer family (Alchemy Trainer, Provisioning Trainer; shared code in
`eso-trainer-core`). Name chosen by
the user on 2026-12-10: Riding Trainer, folder `RidingTrainer`, repo `eso-riding-trainer` (public on
GitHub since 2026-12-22, on ESOUI since 2026-12-23), slash command `/ridetrain`.

## Commands
```bash
py -3 tests/run.py                   # logic tests + the whole addon on a fake client
py -3 tests/check_api.py             # every game global exists; the core's check, minus two names expected to be missing
py -3 core/tools/build.py --install  # into the live AddOns folder (--zip for a release)
```
GitHub Actions runs the tests, the API check and the zip build on every push (`.github/workflows/tests.yml`).

## Conventions (from the other Trainers)
Author `mawneer` in manifests; GPL-3.0; `py -3`, not `python3`. The `core` submodule must point to a
commit that is on GitHub.

## Behaviour (user, 2026-12-21)
- Training at the stablemaster is automatic, no button.
- A banner at the top of the screen, shown until the character has trained.
- Skill order is a setting, one for all characters (two dropdowns since the French version, mine: a list of whole
  orders does not fit in the 20 characters a dropdown shows); default Carry Capacity, Speed, Stamina (the user
  trains Carry Capacity first).
- Leaving the bank, the character carries enough gold for: every lesson left (default) | one lesson |
  "do not carry gold". A setting.
- An alert at login (user, 2026-12-28), different for the character being played and for others, handling several,
  with a setting to turn it off. Texts in `Logic.Alert`: this character ("Also ready: ..." for the others) | one
  other | N others, three names then "and N more". Silent when no lesson is ready. Mine: 3 s after the loading
  screen, shown 6 s, also after a /reloadui, logged as "Login alert: ...".
- Banner options (agreed 2026-12-28): turn off, hide in combat (off by default), move. The place is two percentages
  of the free space: sliders in LibAddonMenu, dropdowns in steps of 10 in the gamepad dialog, which has no slider
  row. While the settings are open the banner joins their scene as a preview.
Choices that are mine, not the user's: the stable window closes after training; the banner stays in
combat by default; "do not carry gold" means the addon moves none, it never deposits.

## Code
Texts are in `Localization/en.lua` (`NS.Text`, read with `NS.Say(key, ...)`); a translation replaces them when the client is in
its language. Each file is listed in the manifest, because the core's build, tests and API check do not know
`$(language)`. `tests/check_localization.py` (part of `tests/run.py`) finds missing texts and dropdown choices that are too long.
Of the core only `core/Core.lua` (chat, log, gold format) and the tools are used: its Settings, Panel
and Commands are built around crafting. `Logic.lua` is pure; `Characters.lua` saves and lists riding
data; `Game.lua` holds the banner text, stablemaster and bank; `Panel.lua` defines the settings for LibAddonMenu, and `Gamepad.lua` shows the same
controls in gamepad mode.
Gamepad settings: LibAddonMenu draws in the keyboard menu only, and on PC neither its LibHarvensAddonSettings
conversion nor that library's own gamepad menu is loaded (console only). So `Gamepad.lua` adds an entry to the
gamepad Options menu with `GAMEPAD_OPTIONS:RegisterCustomCategory`, which the game uses for Controls and Add-Ons,
and opens a parametric dialog. No other installed addon does this on PC. Key bindings after opening the entry:
never explicitly confirmed; the first thing to try if a player reports a blocked action there (taint).
The bank transfer runs on the bank scene's SCENE_HIDING: the interaction ends at SCENE_HIDDEN
(interactscene.lua). If the game itself ends the interaction (combat), nothing can be taken.
LibDebugLogger is not declared in the manifest or on the ESOUI page, on purpose: `core/Core.lua` looks it up
at the first chat line, after every addon has loaded, so the log still works when it is installed.

## Facts found (C:/src/esoui 12.1.7, UESP)
- `GetRidingStats`, `GetTimeUntilCanBeTrained` and `TrainRiding` act on the logged-in character only.
  `GetCharacterInfo(i)` lists the others (name, level, class, id) without riding data: save each
  character's stats at login.
- CraftStore saves them too: `CraftStore_Account`, per server, `player[name].mount` = { speed, stamina,
  space ("44/60"), complete, time (when the next lesson is ready, epoch seconds, 0 if ready) }. Usable
  once to fill in characters not logged in yet; keyed by name, not id.
- One lesson a day, fixed reset (10:00 UTC on NA, seen in CraftStore's data; 03:00 UTC on EU per UESP).
  3 points a lesson since Update 49, and 500g (the game's own value, seen 2026-12-21; UESP and older
  addons still say 250g, and so does the fake client in tests); read `GetNumUpgradesPerStablemasterTraining()` and
  `GetTrainingCost()`, do not hard-code.
- `TrainRiding` and `SelectChatterOption` are not marked private or protected in the documentation;
  other addons call `SelectChatterOption`. Not tried by us in game.
- Top of the screen: the compass / boss bar starts 40 units down (58 in gamepad mode), the target's
  frame at 88, so a banner fits above the compass.

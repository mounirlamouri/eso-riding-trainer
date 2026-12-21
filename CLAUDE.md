# Riding Trainer — working notes

ESO addon to help with mount training (Riding Skills: Speed, Stamina, Carrying Capacity), planned as
the third member of the Trainer family (Alchemy Trainer, Provisioning Trainer; shared code in
`eso-trainer-core`). Name chosen by the user on 2026-12-10: Riding Trainer, folder `RidingTrainer`,
repo `eso-riding-trainer`, slash command `/ridetrain` (proposed). Nothing is built yet; whether it
uses the core is open (the core is built around crafting stations; its tools, log, window and settings
panel could be reused).

## Existing ESOUI addons (searched 2026-12-10)
- Lazy Horse Trainer (Dolgubon, ~36k downloads): trains automatically at the stablemaster.
- Aenathel's Lazy Riding Skill Trainer, AutoRidingTraining: older automatic trainers.
- Riding School (Shadowfen, updated 2026-09), MadHoek's Mount Training Overview: training across
  characters.
No addon is named "Riding Trainer" or "Mount Trainer". This one needs its own angle beyond
automatic training.

## Conventions (from the other Trainers)
Author `mawneer` in manifests; GPL-3.0; `py -3`, not `python3`; commit messages short, ending with
the Co-Authored-By line; push only when the user says so.

## Direction (user, 2026-12-21)
Account plan, with two changes to the first proposal:
- Training at the stablemaster is automatic, no button (the game's own window already has one per skill).
- A banner at the top of the screen, shown until the character has trained. Mocked in chat, not built.
Open: skill order (proposed: Speed, Carry Capacity, Stamina, one order for the account), what the
banner does in combat, whether the stable window closes after training.

## Facts found (C:/src/esoui 12.1.7, UESP)
- `GetRidingStats`, `GetTimeUntilCanBeTrained` and `TrainRiding` act on the logged-in character only.
  `GetCharacterInfo(i)` lists the others (name, level, class, id) without riding data: save each
  character's stats at login.
- CraftStore saves them too: `CraftStore_Account`, per server, `player[name].mount` = { speed, stamina,
  space ("44/60"), complete, time (when the next lesson is ready, epoch seconds, 0 if ready) }. Usable
  once to fill in characters not logged in yet; keyed by name, not id.
- One lesson a day, fixed reset (10:00 UTC on NA, seen in CraftStore's data; 03:00 UTC on EU per UESP).
  3 points a lesson since Update 49; read `GetNumUpgradesPerStablemasterTraining()` and
  `GetTrainingCost()`, do not hard-code.
- `TrainRiding` and `SelectChatterOption` are not marked private or protected in the documentation;
  other addons call `SelectChatterOption`. Not tried by us in game.
- Top of the screen: the compass / boss bar starts 40 units down (58 in gamepad mode), the target's
  frame at 88, so a banner fits above the compass.

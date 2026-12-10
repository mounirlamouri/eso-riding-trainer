# Riding Trainer — working notes

ESO addon to help with mount training (Riding Skills: Speed, Stamina, Carrying Capacity), planned as
the third member of the Trainer family (Alchemy Trainer, Provisioning Trainer; shared code in
`eso-trainer-core`). Name chosen by the user on 2026-12-10: Riding Trainer, folder `RidingTrainer`,
repo `eso-riding-trainer`, slash command `/ridetrain` (proposed). Nothing is built yet; whether it
uses the core is open (the core is built around crafting stations).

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

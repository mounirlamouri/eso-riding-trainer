# Riding Trainer

An Elder Scrolls Online (PC) addon that takes care of the daily riding lesson.

- **Trains for you:** talk to a stablemaster and, when a lesson is due, it opens the stable, trains
  the next skill of your order (Carry Capacity, Speed, Stamina by default) and closes the window.
- **Reminds you:** a banner at the top of the screen stays until the character has trained. When you
  log in, an alert says whether this character or others have a lesson ready. Both can be turned off,
  and the banner can be moved or hidden in combat.
- **Brings the gold:** when you leave the bank, it takes what the character is missing for every
  lesson left, for one lesson, or nothing (a setting).
- **Knows your other characters:** `/ridetrain` lists those still training, with the lessons and gold
  left and whether a lesson is ready. A character appears once you have played it with the addon, or
  at once if CraftStore already knows it.

Settings: Settings > Addons > Riding Trainer; in gamepad mode, Options > Riding Trainer. Needs
[LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html). In all the game's
languages: English, Chinese, French, German, Japanese, Russian and Spanish.

Part of the Trainer family with [Alchemy Trainer](https://github.com/mounirlamouri/eso-alchemy-trainer)
and [Provisioning Trainer](https://github.com/mounirlamouri/eso-provisioning-trainer).

## Install
With [Grimoire](https://github.com/mounirlamouri/grimoire#installation), an open-source addon manager
for ESO that also installs the libraries it needs, or by hand from
[ESOUI](https://www.esoui.com/downloads/info5285-RidingTrainer.html). To run the latest code from
GitHub instead, clone it with its submodule straight into your AddOns folder, under the addon's name:
```
cd "Documents/Elder Scrolls Online/live/AddOns"
git clone --recurse-submodules https://github.com/mounirlamouri/eso-riding-trainer RidingTrainer
```
GitHub's "Download ZIP" leaves out the `core/` folder, so the addon would not load. To update:
`git pull --recurse-submodules`.

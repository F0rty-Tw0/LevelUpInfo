<p align="center"><img src=".github/assets/logo.png" alt="Level Up Info logo" width="128"></p>

[![BuyMeACoffee](https://raw.githubusercontent.com/pachadotdev/buymeacoffee-badges/main/bmc-donate-yellow.svg)](https://buymeacoffee.com/f0rty_tw0)

<h1 align="center">Level Up Info</h1>

<p align="center"><b>When you level up, a small window in Blizzard's own trainer style shows what you gained and which class skills you can now buy, with their price.</b></p>

<p align="center"><img src=".github/assets/window-preview-congrats.png" alt="The Level Up Info window congratulating you on reaching level 12: health, mana and stamina gains under Stats, a new skill with its price, and new ranks with what changed" width="360"></p>

<p align="center"><img src=".github/assets/window-preview.png" alt="The Level Up Info window at level 14: health, mana and stamina gains, new skills with prices, and missed ranks with what changed" width="360">
<img src=".github/assets/window-preview-classic.png" alt="The Level Up Info window at level 5 with the Classic look: gains, skills not yet learned, and weapon skills with their weapon master and city" width="360"></p>

## Why players install it

- **See your gains at a glance.** Health, mana, talent points and stats you got from the new level.
- **Know what to train.** New class skills for your level, with icon, rank and price.
- **Blizzard look, no libraries.** Zero cost when idle, tiny cost when it works.

## What you see

A small window in Blizzard's own trainer style opens when you level up:

- **Gains.** One line per stat that changed, each stat name in its own color, shown as old value, a green up arrow, then the new value (for example `Stamina 25 ▲ 26`). Talent points show as `▲ +1 Talent points`.
- **Skills.** New class skills for your level under **New skills**, new ranks of skills you already have under **New ranks**. Each row shows the icon, name, rank and price. The price turns red when you cannot afford it. Hover a row for the spell tooltip. Each group's heading shows the total price of the group when it lists two or more priced skills.
- **What changed.** A new rank lists what changed from the rank before it, like patch notes: for example `Healing: 47-58 → 76-91` or `Mana cost: 30 → 45`. Missed ranks under **Not yet learned** show it too.
- **Long lists.** **Not yet learned** and **Weapon skills** show their first 4 rows; click `+N more` to scroll through the rest right in the window, and `Show less` to shrink it back. Click the **Not yet learned**, **Weapon skills** or **Hidden** heading to fold the whole group, and it stays folded on your next level-up.
- **Hide skills you don't want.** Hover a skill row and click the crossed eye to hide it, all its ranks, for that character. Hidden skills wait in a folded **Hidden** group at the bottom, with their total price; a faint eye always shows there, click it to bring one back, or press **Show hidden skills** in the options to bring them all back.
- **Learning from trainers.** The addon learns skills and prices from class trainers you visit. Until your race has visited its trainer for the new level, the window adds a line telling you to visit your class trainer. Priests come with the class trainer's list built in, so the line asking for a trainer visit shows for other classes only.
- **Next level.** The window ends with a folded **Next at N** group, for example `Next at 14 (2)` with its total price. Click it to see what the trainer will teach you at the next level that has something new, with prices, like the other groups. It folds again each time the window opens. The skills come from the class trainers you have visited (for priests, also from the built-in list).

The window closes by itself after a few seconds. Hover it to keep it open, drag it to move it, or press the X to close it. If you level up in combat, it waits until combat ends.

## Settings

Open them with `/lui` or under Options, AddOns, Level Up Info.

| Setting | What it does | Default |
| --- | --- | --- |
| Enabled | Show the window on level-up | On |
| Duration | Seconds before the window closes (3 to 30) | 10 |
| Wait for combat to end | Hold the window until you leave combat | On |
| Scale | Window size (0.5 to 1.5) | 1.0 |
| Reduced motion | Close the window at once instead of fading | Off |
| Show minimap button | Show the minimap button (left-click: preview, right-click: options; hover: skills at your next new level; drag it around the minimap) | On |
| Reset position | Put the window back at its default spot | |
| Clear skill data | Forget the skills learned from trainers | |
| Test | Close the options and show a preview of the window | |
| Show last level-up | Bring back the window from your last level-up | |
| Show hidden skills | Bring back every skill you hid | |

## Commands

- `/lui` opens the settings.
- `/lui test` shows a preview of the window right now.
- `/lui last` brings back the window from your last level-up.

## Game versions

- WoW: Forever
- Classic Era
- TBC Anniversary

## License

MIT

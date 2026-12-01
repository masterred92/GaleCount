# Gale Count (WoW: Forever) v1.3.0

**Feel the storm: track visible Windfury procs, extra swings and streaks.**

New: `/gale historyui` opens a separate graphical view of the newest ten stored fights. Unknown values are marked `?`. Damage bars represent the tracked spell's share of observed total damage. Session averages use matched observations recorded after the update; previous totals, settings and fight history are retained. Visible counts can be incomplete under Forever's combat-data restrictions.

- Storm-blue Windfury alerts, weapon and totem proc counts, and a streak countdown.
- Configurable thunder, compact mode, fade, lock, and click-through.

`/gale history` shows recent observed proc and damage history. Debug diagnostics inspect supported Cooldown Manager metadata.

[![MasterRed](https://img.shields.io/badge/MasterRed-Play%20smarter%20%7C%20Know%20more-DB353A?labelColor=141416)](https://github.com/masterred92) ![Independent developer](https://img.shields.io/badge/Independent-Developer-E7E7EA?labelColor=141416)

**Track Windfury procs when visible and review damage contribution after combat.**

[Explore the MasterRed addon collection](https://github.com/masterred92)


[![Tests](https://github.com/masterred92/GaleCount/actions/workflows/tests.yml/badge.svg)](https://github.com/masterred92/GaleCount/actions/workflows/tests.yml) [![WoW: Forever](https://img.shields.io/badge/WoW%3A%20Forever-Interface%2016001-c8a165)](https://github.com/masterred92/GaleCount/blob/main/GaleCount.toc) [![License: MIT](https://img.shields.io/github/license/masterred92/GaleCount)](https://github.com/masterred92/GaleCount/blob/main/LICENSE)

A Windfury tracker for Shamans. A small storm-blue box counts Windfury procs when the game lets addons see them, and after each fight it shows how much damage Windfury did, its share of your damage and the average per proc, taken from the game's own damage meter. It counts from a never-secret Windfury aura when the game keeps that buff visible, otherwise from your own UNIT_SPELLCAST_SUCCEEDED events, and if neither is available it says so plainly.

## What it shows
- **Live procs, when they can be counted:** the box lights up with `WINDFURY! +2` (Windfury Weapon) or `TOTEM WINDFURY! +1` (Windfury Totem, yours or another Shaman's). If neither the aura nor your own cast events are available, the box says procs can't be counted instead of flashing.
- **This fight:** procs and extra swings; after combat, Windfury damage, Windfury's share of your damage and average damage per proc.
- **This session:** procs, Windfury damage and share, average per proc and your best fight average. The **Reset session** button starts a new session.
- **Share bar:** Windfury's share of your damage. When a proc lands (and procs can be counted), it turns into a bright countdown over your streak window: `WINDFURY! 3.2s`, or `WINDFURY! x3 3.2s` when procs chain. Then the share bar comes back.

## Quality of life
- **Idle fade:** out of combat the box rests at 35% and comes back to full in combat, under the mouse, during a proc window and during `/gale test`. `/gale fade` toggles it (on by default).
- **Right-click the box** (out of combat) for a quick menu: sound mode, sound file, idle fade, compact mode, locked, click-through when locked, test preview, reset session, reset position. `/gale menu` opens it too. It never opens in combat.
- **Compact mode:** `/gale compact` shrinks the box to a 60-pixel strip (headline, proc count, padlock, bar). Turning it off brings back your size.
- **Click-through when locked:** `/gale clickthrough` lets clicks pass through the box while it is locked. The padlock can't be clicked then, so type `/gale unlock` or `/gale clickthrough` to click it again.

## Where the numbers come from
WoW: Forever runs on the modern client, which gives addons **no combat log**, and every single hit's damage reaches addons as a hidden ("secret") value. Gale Count never guesses a number:
- **Procs** are counted only when the game lets addons see them. In combat this client hides buff details from addons unless a spell is marked always visible, so Gale Count picks its method at the start of each fight: the Windfury buff if the game keeps it visible, otherwise your own Windfury cast events if the game sends them. If neither is available, the box says procs can't be counted and shows Windfury damage from the game's meter after each fight. `/gale debug` shows which method is active.
- **Damage** comes from **Blizzard's built-in damage meter**. During combat its numbers are hidden from addon maths, so the box shows them exactly as the game hands them over. Once combat ends they are normal numbers, and Gale Count works out the fight and session totals, share and average.
- **Biggest single proc is not shown.** The game does not let addons read single hits on this client, so no addon can measure one proc's damage. Per-proc averages use observed counts and readable, matched damage; hidden events may make them incomplete.
- If the game's meter counts Windfury's extra swings as ordinary Auto Attack (it then has no Windfury line of its own), the box says **"counting procs only"** and shows proc counts without damage. `/gale meter` lists the meter's lines for your last fight so you can see what the game reports.

Turn on the game's meter if the box shows no damage: **Options > Gameplay > Advanced > Damage Meter > Enable Damage Meter**.

## Theme
The box takes your **class** colours, then the accent colour and sound of the **talent tree with the most points**:

| Class | Tree | Accent | Sound |
| --- | --- | --- | --- |
| Shaman | Elemental | pale lightning blue | lightning bolt impact |
| Shaman | Enhancement | Shaman blue | shaman thunder (storm) |
| Shaman | Restoration | water teal | water shield |
| Mage | Arcane / Fire / Frost | violet / orange / ice | arcane explosion / fireball / frost nova |
| Warlock | Affliction / Demonology / Destruction | shadow purple / fel violet / fel green | shadow / fel armor / chaos bolt |

Every class has its own entry (Warrior, Paladin, Hunter, Rogue, Priest, Druid too). With no talent points spent or a tie, you get the class theme. All of it is one small table in `Themes.lua`: change a colour (hex `RRGGBB`) or a sound (a game FileDataID) and `/reload`. Every sound and texture is built into the game; nothing is bundled.

## Thunder
`/gale sound streak` (default): thunder when Windfury procs **2 times within 4 seconds** (`/gale streak 3 6` makes it 3 procs within 6 seconds).
`/gale sound every`: every proc. `/gale sound record`: when a fight beats your best average per proc. `/gale sound off`.
`/gale soundfile theme|thunder|crack|bolt` picks the sound (and plays it once). `theme` uses your talent tree's sound.

## Download
- **CurseForge:** https://www.curseforge.com/wow/addons/gale-count. Author: [MasterRed92](https://www.curseforge.com/members/masterred92/projects).
- **Wago Addons:** https://addons.wago.io/addons/galecount.
- **GitHub:** [Releases](https://github.com/masterred92/GaleCount/releases) · [Issues](https://github.com/masterred92/GaleCount/issues)
- **More by Kenny:** [GoldPerSpot](https://github.com/masterred92/GoldPerSpot) · [MatTooltip](https://github.com/masterred92/MatTooltip) · [PriceLog](https://github.com/masterred92/PriceLog) · [NeutralFlip](https://github.com/masterred92/NeutralFlip) · [Dwarf Explorer's Bible](https://www.curseforge.com/wow/addons/dwarf-explorers-bible)

## Commands
Type `/gale` (backup: `/galecount`). `/gc` is the game's own guild chat command, so Gale Count does not use it.
`/gale show` / `hide` · `lock` / `unlock` · `resetpos` · `scale 0.5-2` · `size <width> <height>` · `reset` (session) · `test` (preview one proc window out of combat) · `fade` · `compact` · `clickthrough` · `menu` · `sound …` · `soundfile …` · `streak <procs> <seconds>` · `theme` (re-check your talents) · `meter` · `debug` · `report`

Move the box by dragging it; resize it with the corner grip. Both stop working while it is locked.

## Install
1. Download the zip, or clone this repo into a folder named `GaleCount`.
2. Put the `GaleCount` folder in `World of Warcraft\_forever_\Interface\AddOns\` (the folder next to `_retail_`; the exact name may differ).
3. Restart the game or type `/reload`, and check Gale Count is ticked in the AddOns list.

## In-game test checklist
1. The box appears below the middle of the screen, can be dragged and resized, and keeps its place and size after `/reload`. `/gale lock` stops both.
2. `/gale debug` names the detection method (`aura`, `cast` or `none`). With Windfury Weapon on, fight a mob: when the method is `aura` or `cast`, the box flashes `WINDFURY! +2` on each proc and the fight count goes up; when it is `none`, the box says procs can't be counted and the live count does not go up.
3. In a group with another Shaman's Windfury Totem, and when procs can be counted: `TOTEM WINDFURY! +1` appears on totem procs.
4. When procs can be counted, two procs within 4 seconds play one thunder.
5. After the fight: Windfury damage, share and average per proc appear, or "counting procs only". `/gale meter` lists the meter lines.
6. Spend talent points mostly in Elemental, Enhancement or Restoration: `/gale theme` names that tree and the box's accent changes.
7. **Reset session** sets the session line back to 0.
8. Out of combat the box fades to 35% and comes back under the mouse, in combat and during `/gale test` (the bar counts down the streak window). When procs can be counted, each proc turns the bar into the `WINDFURY!` countdown and the share bar returns after it. `/gale fade` turns the fade off.
9. Right-click the box out of combat: the quick menu opens and each entry works. In combat it does not open.
10. `/gale compact` gives a slim strip; switching it off brings back your size. With `/gale clickthrough` on and the box locked, clicks go through it; `/gale unlock` makes it clickable again.
11. No Lua errors and no "action blocked" messages during combat.

## Licence
MIT. Written from scratch; no code copied from other addons.

## More from MasterRed

- [Overload Bearing](https://github.com/masterred92/OverloadBearing)
- [Shadow Count](https://github.com/masterred92/ShadowCount)

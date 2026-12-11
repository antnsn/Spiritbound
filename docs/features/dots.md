---
title: DoT timers
parent: Features
nav_order: 11
description: Your DoTs on your target with the time left, as bars or a timeline, drawn by the game.
---

# DoT timers
{: .no_toc }

{: .note }
The game draws these timers, so they keep running in dungeon fights, where Forever hides the target's debuffs from addons. The pulse near the end is the one guess: it counts from your own cast, so it can be a moment early or late after you switch targets.

In combat, with an enemy targeted, Spiritbound shows Shadow Word: Pain, Vampiric Touch, Devouring Plague, Void Plague and Hex of Weakness (only those you know) on that target with the time left. Vampiric Touch and Void Plague are Forever's own spells: Spiritbound finds them in your spellbook and uses their own icon.

## What it shows

- **Bars**: one bar per debuff, in a fixed order, with its icon, name and seconds. A debuff you haven't put on the target is a dim, empty slot: that is the reminder.
- **Timeline across**: one strip from now (left) to 30 seconds (right). Each icon sits at its time left and slides toward now. A debuff that lasts longer than 30 seconds shows as a small icon just past the right end until it comes within range. A debuff you haven't put on sits dim just before now.
- **Timeline up**: the same strip standing up, now at the bottom.
- In the last seconds (3 by default) a debuff pulses, so you can refresh it in time.
- Out of combat it stays hidden. `/spirit unlock` shows it with sample bars so you can move it; right-click it to minimize it into the dock.

## Settings

On the **DoTs** page in `/spirit`:

| Setting | Default | What it does |
|---|---|---|
| Show DoT timers | On | The whole feature. |
| Look | Bars | Bars, Timeline across or Timeline up. |
| Pulse in the last | 3 s | When the pulse starts; 0 turns it off. |
| One switch per debuff | On | Leave out the ones you don't use. |

## If something looks wrong

`/spirit dots` prints what the timers set up, for a bug report: for each debuff whether the game's slot was added, the filter, whether the game shows it on your target right now, and your last cast. The spell IDs are still being checked in game, so a debuff that never shows is worth reporting.

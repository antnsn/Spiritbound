---
title: DoT timers
parent: Features
nav_order: 11
description: Your DoTs on your target with the time left, as bars drawn by the game; and your other mobs with a timer per DoT.
---

# DoT timers
{: .no_toc }

{: .note }
The game draws these timers, so they keep running in dungeon fights, where Forever hides the target's debuffs from addons. The pulse near the end is the one guess: it counts from your own cast, so it can be a moment early or late after you switch targets.

In combat, with an enemy targeted, Spiritbound shows Shadow Word: Pain, Vampiric Touch, Devouring Plague, Vampiric Embrace, Void Plague and Hex of Weakness (only those you know; Hex of Weakness is a Troll priest's) on that target with the time left. Vampiric Touch and Void Plague are Forever's own spells: Spiritbound finds them in your spellbook and uses their own icon.

## What it shows

- One bar per debuff, in a fixed order, with its icon, name and seconds. A debuff you haven't put on the target is a dim, empty slot: that is the reminder.
- In the last seconds (3 by default) a debuff pulses, so you can refresh it in time.
- Out of combat it stays hidden. `/spirit unlock` shows it with sample bars so you can move it.

## Your mobs

A second frame lists every mob you have put a DoT on, your current target included: its name, its raid mark and "focus" when it has them, and a bar per DoT counting down from your cast. Your target's block has a thin gold frame and its name lit. A mob leaves the list when it dies, when its last timer runs out, and when the fight ends. It shows six mobs at most, the ones you DoTted first; your target is always among them.

In dungeons Forever hides which mob is which. Spiritbound then follows each mob by its nameplate, so turn on enemy nameplates (V). A mob whose nameplate leaves the screen can't be followed any more: its bars run out on their own. Without nameplates, Spiritbound tells you once, and the frame lists only the mobs it can tell apart.

## Settings

On the **DoTs** page in `/spirit`:

| Setting | Default | What it does |
|---|---|---|
| Show DoT timers | On | The whole feature. |
| Pulse in the last | 3 s | When the pulse starts; 0 turns it off. |
| Show every mob you DoT | On | The frame with your mobs. |
| Can be minimized | Off | On: a right-click puts the DoT frame or the mobs frame in the dock. Off: a right-click does nothing, and a frame in the dock comes back. |
| One switch per debuff | On | Leave out the ones you don't use. Only debuffs you know have a switch. |

## If something looks wrong

`/spirit dots` prints what the timers set up, for a bug report: for each debuff whether the game's slot was added, the filter, whether the game shows it on your target right now, and your last cast. Then a line on the mobs frame: whether the game lets Spiritbound read your target's ID and name right now and which nameplate is its, and your last DoT casts with whether each was listed, and why not. The spell IDs are still being checked in game, so a debuff that never shows is worth reporting.

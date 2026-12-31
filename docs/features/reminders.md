---
title: Reminders
parent: Features
nav_order: 13
description: Per buff, when its reminder may show (always, only in a group, not in a raid) and how early it warns.
---

# Reminders

Some buffs you only care about in a group, others not in a raid, where someone else gives them. The page **Reminders** in `/spirit` has one row per reminder that says when it may show.

## Show when

| Choice | Alone | In a party | In a raid |
| --- | --- | --- | --- |
| Always (default) | Yes | Yes | Yes |
| Only in a group | No | Yes | Yes |
| Hide in raid | Yes | Yes | No |

The rows: **Power Word: Fortitude**, **Inner Fire**, **Divine Spirit**, **Shadow Protection**, **Shadowform**, **Well-Rested**, **Well Fed**, **Camp Benefits**.

While a reminder may not show, it is quiet: no card, no warning, and the [buff key](buff-key.html) doesn't cast it, in a fight neither. It comes back the moment you join or leave a group, or the party becomes a raid.

A buff on **Hide in raid** also stays out of the buff key's casts on the raid and the **Group needs buffs** card. A buff you took on the **Group** page is still yours to give.

## Warn with time left

On the page **Warning time**: a slider for each priest buff: how long before it runs out the warning and the countdown card come. 0.5 (30 seconds) to 5 minutes, in half minutes; the default is 2 min. Click the number to type one. For no warning at all, turn off **Show** for that buff.

## Good to know

**I joined a raid in the middle of a fight and the buff key still casts the buff.**
The game locks the key's button in a fight. The new choice counts from the next one.

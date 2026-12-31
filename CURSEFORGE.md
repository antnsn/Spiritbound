<!-- summary (CurseForge "Summary" field, at most 256 characters):
Priest helper for WoW: Forever: one-click cards when Power Word: Fortitude, Inner Fire, Divine Spirit or Shadow Protection is missing or running out, warnings before candles or feathers run out, and Levitate and your Hearthstone beside the Escape menu.
-->

# Spiritbound

**The priest helper for World of Warcraft: Forever: your buffs and reagents, explained.**

Spiritbound keeps your priest buffs up and your reagents stocked: a card when Fortitude, Inner Fire, Divine Spirit or Shadow Protection is missing or running out, and a warning before candles or feathers run out.

**Full guide with screenshots:** https://antnsn.github.io/Spiritbound/

Spell IDs come from Classic. If something doesn't work on Forever, tell us on CurseForge or GitHub.

## Buffs
- **Power Word: Fortitude, Inner Fire, Divine Spirit** (level 30) and **Shadow Protection** (when you turn it on): a card when one is missing or about to run out. Click it to cast.
- **Shadowform**: a card when you have the talent and are not in the form. Click it out of combat to go in.
- A **Prayer** from another priest counts, so you don't overwrite it.
- Per buff: show it **always, only in a group, or not in a raid**, and **how early the warning comes**, from 30 seconds to 5 minutes.

![The buff cards, the reagents card and the group card](https://antnsn.github.io/Spiritbound/screenshots/cards.png)

## Reagents
- Says when your **Holy or Sacred Candles** (for Prayer of Fortitude) or **Light Feathers** (for Levitate) run low.

## Dispel
- A **grid of your group** that lights up when someone has Magic or a Disease you can remove: click for Dispel Magic, right-click for Cure Disease (Abolish Disease once you know it). Works in combat.
- A **key for each** that casts on whoever is under your mouse, in any raid frame too.

## Travel
- **Press Escape**: beside the game menu you get Levitate and your Hearthstone.

![The travel panel beside the game menu](https://antnsn.github.io/Spiritbound/screenshots/travel.png)

## Also in it
- **DoT timers** (DoTs page): your DoTs on the target as bars, drawn by the game so they keep running in dungeons, and every mob you DoT in a frame of its own with a timer per DoT, your target framed.
- **Dismiss a card**: right-click it, and it stays away until the problem is fixed.
- **Riding or in town**: buff cards can wait while you're mounted or in a city or inn (Skin page, off by default).
- **Show when** (Reminders page): the same choice for Well-Rested, Well Fed and Camp Benefits.
- **Buff key** (Extras page): out of combat, each press casts the next thing a card asks for, then Fortitude, Divine Spirit and Shadow Protection (when on) on the next group member in range who is missing them. In combat it casts your own buffs on you, one per press. When 3 or more in a party or raid group need a buff and you have the candle, it casts the Prayer version on the whole group.
- **Who buffs the group** (Group page): take or release each Prayer, shared with the other priests in your group, whether they run Spiritbound, Buffy or Priestly. A buff someone else has is left to them.
- **Well Rested and Well Fed**: a countdown before they run out, with a sound if you like.
- **Camp Benefits**: a countdown before the campfire buff runs out, and which ticked camp features it lacks.
- **Stats** (Stats page): the stats your spec gears for in a panel beside the character sheet, hit shown as `5.0% / 8%` against the cap. Tick the rows you want, or turn it off.
- **Carrot on a Stick** (Extras page, off by default): worn while you ride, in the trinket slot you pick; your own trinket goes back on when you get off. Not in instances, and never in combat.
- **Explained**: hover over a card or button for a plain-word explanation of what it does and why (can be turned off).
- **Your layout**: every frame can be moved, snapped to a grid and scaled (`/spirit unlock`).
- **Three skins**: the priest look, Blizzard and Flat.
- Loads on priests only.

![Who buffs the group: the Group page](https://antnsn.github.io/Spiritbound/screenshots/options-group.png)

![The Buffs page in the options](https://antnsn.github.io/Spiritbound/screenshots/options-buffs.png)

## Commands
- `/spirit`: open the options
- `/spirit help`: list every command
- `/spirit unlock`: show every frame so you can drag it into place
- `/spirit lock`: lock the frames again
- `/spirit reset`: put every frame back where it started
- `/spirit grid [size]`: snap to a grid while moving, or set its size
- `/spirit minimap`: show or hide the minimap button
- `/spirit explain`: turn the plain-word explanations in tooltips on or off

## Ideas and contributions
- **Missing something?** New features are added on request: leave a comment here.
- **Feel free to contribute**: the code is on GitHub, https://github.com/antnsn/Spiritbound (issues and pull requests welcome).
- **Want a Bound addon for another class?** The shared core, LibBound, has a guide and API reference: https://antnsn.github.io/LibBound/

## The Bound family
Spiritbound is one of the Bound addons, one per class, built on the same core: Lightbound (paladin), Chronobound (mage), Stormbound (shaman), Packbound (hunter), Spiritbound (priest), Felbound (warlock), Dreambound (druid), Ragebound (warrior) and Shadowbound (rogue). They look like their class but work the same way, so if you know one, you know them all.

## Changelog
<!-- changelog:start -->
### 0.5.0

- **Shadowform reminder.** A card when you have the Shadowform talent and are not in the form, in combat too. Out of combat, click it to go into the form. The buff key leaves Shadowform alone. **Show** on the **Buffs** page turns it off; the **Reminders** page has its **Show when** choice. The Buffs page is a little tighter to make room for it.
- **Buff key in combat.** In a fight the key did nothing. Now each press casts one of your own buffs on you: Inner Fire, Power Word: Fortitude, Divine Spirit and Shadow Protection (the ones with **Show** on). The buffs that were missing before the fight come first. A buff's card goes away when the cast lands. It works in Shadowform too. From LibBound 97.
- **Show when, per reminder** (new **Reminders** page): **Always** (default), **Only in a group** (party or raid) or **Hide in raid**. While it says no there is no card, no warning, and the buff key skips it. For Power Word: Fortitude, Inner Fire, Divine Spirit, Shadow Protection, Shadowform, Well-Rested, Well Fed and Camp Benefits. From LibBound 98.
- **Warn with time left** (new **Warning time** page): a slider for each priest buff, 0.5 (30 seconds) to 5 minutes. It was fixed at 2 min, which is still the default. From LibBound 98.
- **Fix: the Dispel frame as a list, in a fight.** Its rows tried to change their clicks in a fight, which Forever blocks. They now leave that alone until the fight is over. From LibBound 100.

### 0.4.0

- **Stats beside the character sheet** (new **Stats** page): a panel on the right of the character sheet with the stats your spec gears for (healing, Intellect, mana per 5 s, Spirit and spell crit for Discipline and Holy; spell hit, Shadow spell power, spell crit and Intellect for Shadow). It picks the spec from your talent points; on the page you can pick another, and tick any row on or off. Hit reads `5.0% / 8%`: what you have and the cap, green once you reach it (the caps are settings). The first switch on the page, or `/spirit stats`, turns the whole panel off. From LibBound 94.
- **Your DoTs on the target, with timers** (**DoTs** page): a bar per debuff. The game draws the timers, so they keep running in dungeon fights where addons can't read the target's debuffs. A debuff you haven't put on shows dim; the last 3 seconds pulse. From LibBound 81-82.
- **Vampiric Embrace has a DoT timer too** (60 s), next to Shadow Word: Pain and Devouring Plague.
- **Neater DoT bars.** Each DoT has its own colour on a flat bar, the seconds are a short number ("12"), and a long name stops before them instead of running into them. From LibBound 85.
- **A small dispel box when you're alone.** With one or two players the box hugs the cells and drops its title, as Decursive's. From LibBound 90.
- **Your other mobs.** A new frame lists every other mob you have put a DoT on, with a timer per DoT, like DoTimer. Outdoors for now (in dungeons the game hides which mob is which). Move it with the other frames; turn it off on the **DoTs** page. From LibBound 92.
- **Every mob you DoT in one frame, your target framed.** The mobs frame now lists your current target too, with a frame round its block, and shows a mob's raid mark and "focus" next to its name. Where Forever hides which mob is which (dungeons), it follows mobs by their nameplates: turn on enemy nameplates (V). Before, a hidden ID left the frame empty. `/spirit dots` says for each DoT cast whether it was listed and why. From LibBound 93.
- **A right-click no longer minimizes the DoT frames.** Turn on **Can be minimized** on the **DoTs** page if you want it; with it off, one already minimized comes back. From LibBound 93.
- **A tidier DoTs page.** The switch per debuff sits two to a row, only for debuffs you know, and the page no longer runs past its bottom. From LibBound 93.
- **Hex of Weakness only for Troll priests.** It showed for every priest. It now shows only when you know it.
- **Options pages fit.** The Camp page's Enchanted Lute switch fits on one line. From LibBound 93.

### 0.3.0

- **The dispel frame's background and border can be turned off** (option **Background and border**). The class outlines are thicker and the cells sit further apart. From LibBound 76.
- **Class colours in the grid.** Each cell has an outline in the player's class colour, as in Decursive; yours is thicker. From LibBound 75.
- **A click removes the debuff from the player you click.** It used to land on you. From LibBound 74.
- **Players out of range are clearer.** Their cell is nearly gone, and out of combat a click on it does nothing (in combat the game doesn't let addons change that). From LibBound 74.
- **Grid rows line up.** The rows no longer step down like a staircase. From LibBound 73.
- **Grid ordered like Decursive.** In a raid your own group comes first, then the next groups; cells sit a little further apart. From LibBound 72.
- **The grid's box grows with it.** When people join in combat, the new rows stay inside the box. From LibBound 71.
- **Debuffs show in battlegrounds.** There the game hides debuffs from addons even out of combat; the frame used to see nobody and hide itself. Now the grid stays up and shows them. From LibBound 70.
- **The grid fits a raid.** Cells per row widens in a big group so the grid stays at most five rows high: a 40-player battleground is four rows of ten, not fourteen rows of three. From LibBound 69.
- `/spirit cleanse` prints what the frame sees (spells, each cell's unit and click, every debuff in the group) and saves it, for bug reports. From LibBound 68.
- **No reminders while you're dead.** Cards stay hidden while you're dead or running back as a spirit, and come back once you're alive. From LibBound 67.

### 0.2.5

- **Options look clearer.** A choice with a few short values shows them side by side, a longer list opens as a dropdown. Sliders show their range, and a click on the number lets you type one. **Reset positions** asks for a second click. From LibBound 63-64.
- **Cards that need a click stand out; timers are quieter.** From LibBound 63.
- The minimap button no longer takes the place of EllesmereUI's minimap button collector. From LibBound 65.

### 0.2.4

- **Right-click a card to dismiss it** until it is fixed: it stays away through a fight or a ride, and comes back the next time it is needed. A right-click never casts. From LibBound 62.

### 0.2.3

- **Divine Spirit is trained at level 30 on Forever**, not a talent: the texts say so.
- **/spirit procs** prints what the proc watches set up, for bug reports. From LibBound.

### 0.2.2

- Option descriptions that wrap to a third line no longer run into the switch below. From LibBound.
- **Inner Fire**'s explanation is right now: armor for 10 minutes or 20 hits (no attack power).

### 0.2.1

- **Hide buff cards while mounted** and **in cities and inns** (Skin page, General; both off by default): the buff cards and their warnings wait until you get off or leave town. From LibBound.
- Also from 0.2.1 beta 1 below: **Unlock frames** in the options window steps the window aside while you drag.

### 0.2.1 beta 1

- **Unlock frames** in the options window steps the window aside so you can drag the frames; locking them brings it back. From LibBound.

### 0.2.0

- **The Dispel frame stays out of the way**: it only shows in combat, or when someone has a debuff you can remove (not in town while nobody needs it). Untick **Only in combat or when someone needs it** on the Dispel page to keep it up.
- **Camp Benefits** (Forever's campfire buff, new **Camp** page): a warning before it runs out, and a chat line naming the camp features you ticked that the campfire lacks (Camp Chair, First Aid Kit, Mana Well, ...). From LibBound, the same in every Bound addon.

### 0.1.0

- The first full release: everything in the betas below, and Dispel.
- **Dispel**: a grid of your group (or a list) that shows who has Magic or a Disease you can remove. Click a cell for Dispel Magic, right-click for Cure Disease (Abolish Disease once you know it). Each has a key that casts on whoever is under your mouse, in combat too. Set it up on the new Dispel page; `/spirit ignore <debuff>` hides one you don't want to see. The same frame as Lightbound's Cleanse.

### 0.1.0 beta 9

- **Who buffs the group has its own page, Group**: on the Extras page it pushed Carrot on a Stick off the bottom of the window. **Take** is grey until you know the Prayer, because a priest who can't cast it can't have it.

### 0.1.0 beta 8

- **Who buffs the group, shared with Buffy and Priestly**: in a party or raid, the Extras page has a **Who buffs the group** section where you take or release Prayer of Fortitude, Prayer of Spirit or Prayer of Shadow Protection. Other priests see the same assignments, whether they run Spiritbound, Buffy or Priestly. While another priest has a buff, your buff key and the group card leave it to them. When they go offline it's yours to cast again. `/spirit assign` lists who has what.

### 0.1.0 beta 7

- **Buff key: the right rank for lower-level players**: someone more than 10 levels below a rank gets the best rank they can take (a level 22 gets Fortitude rank 3), and a Prayer skips a group with someone too low for it.
- **Who lacks a buff**: in a party or raid, out of combat, a card shows how many lack Fortitude, Divine Spirit or Shadow Protection (`Fortitude 2 · Spirit 1`); hover it for their names. Movable like the other cards; turn it off on the Buffs page, under Group buffs.

### 0.1.0 beta 6

- **Buff key uses the Prayers on groups and raids**: when 3 or more in a party or raid group need Fortitude, Divine Spirit or Shadow Protection and you have the candle, one press casts the Prayer version on that group. Set how many on the Buffs page (0 turns it off). Without a candle it casts the single buffs as before.
- **Carrot on a Stick** (Extras page, off by default): put it on when you mount, in the trinket slot you pick, and your own trinket back when you get off. Not in instances; in combat it waits until the fight is over. From LibBound, the same as in Lightbound.
- The Extras page is tidier: the Well-Rested and Well Fed switches sit in one row each.

### 0.1.0 beta 5

- **Buff key** (set it under Extras): out of combat, each press casts the next thing a card asks for, then Fortitude, Divine Spirit and Shadow Protection (when on) on the next party member in range who is missing it.
- Built on the latest LibBound, the shared core of the Bound addons, with its small fixes. Published on CurseForge straight from GitHub now.

### 0.1.0 beta 4

- **The emblem follows your spec**: the white hood for holy and discipline, the purple hood once you know a shadow talent spell (Shadowform, Vampiric Embrace, Mind Flay or Silence). It changes by itself when you respec.
- **Minimap button** works with minimap addons (EllesmereUI, SexyMap, ElvUI, MinimapButtonBag, broker bars): it is a LibDBIcon button now. Its place on the minimap is kept.

### 0.1.0 beta 3

- **New icon**: hand-painted class art for the icon, the emblem and the faint crest behind the cards.

### 0.1.0 beta 2

- **New look**: a painted icon and emblem, and a faint class crest behind every card and in the corner of the options window and the travel panel (the Blizzard and Flat skins stay plain).

### 0.1.0 beta 1

- First test build: Fortitude, Inner Fire, Divine Spirit and Shadow Protection cards (click to cast), candle and feather warnings, Levitate beside the Escape menu, Well-Rested and Well Fed, explanations, movable frames, Spirit, Blizzard and Flat skins. Built on LibBound-1.0.
<!-- changelog:end -->

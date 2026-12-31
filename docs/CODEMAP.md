# Spiritbound: code map

Made by LibBound's `tools/codemap.py`; don't edit. Refresh: `python3 ../LibBound/tools/codemap.py`. Functions other files can call, with their line; names built at run time are not in it.

## Files (load order)

### Core.lua (80 lines)

Spiritbound: the Priest addon of the Bound family, built on LibBound-1.0 (the shared core)

- Core.lua:63 `ns.EmblemVariant()`

### Skin.lua (87 lines)

Spiritbound's look, "Spirit": deep twilight-violet panels with a soft silver-white edge, holy and shadow in one: a misty light layer, feather...

### Help.lua (15 lines)

Every plain-word explanation in one place (tooltips show them while "Explain things" is on)

### Buffs.lua (76 lines)

Self-buff cards (LibBound buff timers)

### Shadowform.lua (72 lines)

Shadowform card: shows while you know Shadowform (the talent) and are not in it, in and out of combat

- Shadowform.lua:12 `ns.ShadowformMissing()`
- Events: PLAYER_ENTERING_WORLD, PLAYER_MOUNT_DISPLAY_CHANGED, PLAYER_REGEN_DISABLED, PLAYER_REGEN_ENABLED, PLAYER_TALENT_UPDATE, PLAYER_UPDATE_RESTING, SPELLS_CHANGED, UNIT_AURA, UPDATE_SHAPESHIFT_FORM, UPDATE_SHAPESHIFT_FORMS

### Reagents.lua (64 lines)

One reagent card: candles for Prayer of Fortitude (once it is known) and Light Feathers for Levitate (once it is known), each below its threshold

- Reagents.lua:17 `ns.LowReagents()`
- Events: BAG_UPDATE_DELAYED, PLAYER_ENTERING_WORLD, PLAYER_REGEN_DISABLED, PLAYER_REGEN_ENABLED, SPELLS_CHANGED

### Dispel.lua (16 lines)

Dispel (LibBound Cleanse.lua): group members carrying Magic or a Disease you can remove, one click each (left

### Dots.lua (21 lines)

Your DoTs on your target, with the time left drawn by the game (LibBound DotWatch)

### Travel.lua (17 lines)

The travel panel (LibBound) beside the game menu

- Travel.lua:11 `ns.TravelRows()`

### Stats.lua (12 lines)

The stats a priest gears for, per spec, for the panel beside the character sheet (LibBound Stats). tree: the talent tree in the game's order; the...

### Options.lua (43 lines)

Spiritbound's option pages; LibBound adds Extras and Skin, and builds the window

- Options pages: Buffs (:7), Reagents (:26), Travel (:35)

## Slash commands

- `/spirit`, `/spiritbound`, with LibBound's sub-commands (its own code map).

## Saved settings (SpiritboundDB)

Defaults: candleLow, candles, featherLow, feathers, groupCard, prayerMin, rgPoint, shadowProtection, shadowform, shadowformPoint, skin, travel, wfPoint, wrPoint.

More are made in a loop: Core.lua:47.

## LibBound parts used

- Core.lua: `LibBound.NewAddon`, `ns.ApplyPoint`, `ns.BestRank`, `ns.CastOverlay`, `ns.InCombat`, `ns.IsSecret`, `ns.MakeMovable`, `ns.SpellName`, `ns.db`, `ns.disabled`, `ns.modules`, `ns.optionPages`, `ns.overlays`, `ns.unlocked`
- Skin.lua: `LibBound.FONTS`, `LibBound.InstallSkin`, `LibBound.STOCK_TEX`
- Card.lua: `ns.MakeCard`
- Options.lua: `LibBound.InstallOptions`
- Reminders.lua: `ns.AddReminder`, `ns.ShowWhen`
- Minimap.lua: `LibBound.InstallMinimap`
- Travel.lua: `LibBound.InstallTravel`
- BuffKey.lua: `ns.groupBuffs`
- Cleanse.lua: `LibBound.InstallCleanse`, `ns.CleansePage`
- DotWatch.lua: `LibBound.InstallDotWatch`
- Stats.lua: `ns.StatPresets`
- BuffTimer.lua: `LibBound.InstallBuffTimers`, `ns.BuffsAway`, `ns.MakeBuffTimer`, `ns.UpdateBuffTimers`

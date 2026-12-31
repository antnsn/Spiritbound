--@moods: fresh missing buffed prayer talent shadow foreign combatcast
local T = dofile(wb.dir .. "/tests/_priest.lua")
local m = wb.mood
local known = ({ fresh = {}, missing = { 1243, 588 }, buffed = { 1243, 588 }, prayer = { 1243, 588 },
	combatcast = { 1243, 588 }, talent = { 1243, 588, 14752 }, shadow = { 1243, 588, 976 }, foreign = {} })[m]
T.priest(known)
local s = wb.state
if m == "buffed" then s.auras.player = { wb.aura("Power Word: Fortitude", 1243, 1800), wb.aura("Inner Fire", 588, 600) } end
if m == "prayer" then s.auras.player = { wb.aura("Prayer of Fortitude", 21562, 3600), wb.aura("Inner Fire", 588, 600) } end
if m == "foreign" then s.auras.player = { wb.aura("Power Word: Fortitude", 1243, 30) } end -- from another priest
local db = {}
if m == "shadow" then db.shadowProtection = true end
wb.login({ saved = { SpiritboundDB = db } })
wb.advance(7)
local fort, inner = wb.shown("SpiritboundFortitudeFrame"), wb.shown("SpiritboundInnerFireFrame")
local ds, sp = wb.shown("SpiritboundDivineSpiritFrame"), wb.shown("SpiritboundShadowProtectionFrame")
if m == "fresh" or m == "foreign" then
	wb.expect("nothing before it's learned", fort or inner or ds or sp, false)
elseif m == "buffed" or m == "prayer" then
	wb.expect("fortitude up (prayer counts too): no card", fort, false)
	wb.expect("inner fire up: no card", inner, false)
elseif m == "combatcast" then
	-- buffs can't be read in combat: the cast itself tells the card that Inner Fire is up
	wb.expect("inner fire missing: its card", inner, true)
	wb.combat(true); wb.advance(1)
	wb.expect("still there in the fight", wb.shown("SpiritboundInnerFireFrame"), true)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "cast-0", 588)
	wb.advance(1)
	wb.expect("someone else's cast does not count", wb.shown("SpiritboundInnerFireFrame"), true)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", wb.SECRET)
	wb.expect("a cast it can't read: no error", #wb.takeErrors(), 0)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-2", 588)
	wb.advance(1)
	wb.expect("Inner Fire cast in combat: the card goes", wb.shown("SpiritboundInnerFireFrame"), false)
	-- Fortitude can go on someone else, so a cast of it says nothing about you: its card stays
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-3", 1243)
	wb.advance(1)
	wb.expect("a Fortitude cast leaves the Fortitude card", wb.shown("SpiritboundFortitudeFrame"), true)
	-- but the buff key casts it on you: a cast right after a press in combat counts
	local key = wb.frame("SpiritboundBuffKey")
	-- a press the game refuses (global cooldown) sends no cast: a Fortitude cast by hand after it doesn't count
	key:GetScript("PreClick")(key, "LeftButton", false)
	wb.advance(0.5)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Friend", "cast-hand", 1243)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-hand", 1243)
	wb.advance(1)
	wb.expect("a refused press, then Fortitude by hand: the card stays", wb.shown("SpiritboundFortitudeFrame"), true)
	key:GetScript("PreClick")(key, "LeftButton", false)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Me", "cast-key", 1243)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-4", 1243)
	wb.advance(1)
	wb.expect("Fortitude cast by the buff key in combat: its card goes", wb.shown("SpiritboundFortitudeFrame"), false)
	wb.advance(30)
	wb.expect("and it stays away for the fight", wb.shown("SpiritboundInnerFireFrame"), false)
	-- after the fight the real buffs are read again: here Inner Fire is not on you (its charges ran out)
	wb.combat(false); wb.advance(1)
	wb.expect("fight over and Inner Fire is not there: the card again", wb.shown("SpiritboundInnerFireFrame"), true)
	wb.expect("and Fortitude is not there either: its card again", wb.shown("SpiritboundFortitudeFrame"), true)
	-- out of combat a press of the key may buff someone else: a Fortitude cast then says nothing about you
	key:GetScript("PreClick")(key, "LeftButton", false)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Me", "cast-key", 1243)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-5", 1243)
	wb.advance(1)
	wb.expect("a Fortitude cast out of combat leaves the card", wb.shown("SpiritboundFortitudeFrame"), true)
	s.auras.player = { wb.aura("Inner Fire", 588, 600) }
	wb.fire("UNIT_AURA", "player"); wb.advance(1)
	wb.expect("there: no card", wb.shown("SpiritboundInnerFireFrame"), false)
else
	wb.expect("fortitude card", fort, true)
	wb.check(T.macroFor("Power Word: Fortitude"), "a click casts Fortitude")
	wb.expect("inner fire card", inner, true)
	wb.expect("divine spirit only with the talent", ds, m == "talent")
	wb.expect("shadow protection only when turned on", sp, m == "shadow")
end

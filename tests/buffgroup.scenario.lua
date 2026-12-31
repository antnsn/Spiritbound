--@moods: default solo joins leaves raid perbuff rested secret options
-- "Only in a group" per buff card (<key>Group, Buffs page): the card, its warning and the buff
-- key's cast for it wait until you're in a party or raid. Off by default. Well-Rested (Extras) and
-- the cards without the switch are untouched.
local T = dofile(wb.dir .. "/tests/_priest.lua")
local m = wb.mood
T.priest({ 1243, 588, 14752 }) -- Fortitude, Inner Fire, Divine Spirit
local s = wb.state
local db = {}
if m ~= "default" and m ~= "options" then
	db.fortitudeGroup, db.innerFireGroup = true, true
	if m ~= "perbuff" then db.divineSpiritGroup = true end
end
if m == "rested" then db.wellRestedKeep = true end
wb.login({ saved = { SpiritboundDB = db } })
local ns = wb.ns
wb.advance(7)
local FORT, INNER, SPIRIT = "SpiritboundFortitudeFrame", "SpiritboundInnerFireFrame", "SpiritboundDivineSpiritFrame"
local function Cards() return wb.shown(FORT), wb.shown(INNER), wb.shown(SPIRIT) end
local function Any() local a, b, c = Cards() return a or b or c end
local function All() local a, b, c = Cards() return a and b and c end
local PARTY = { { name = "Garrosh" }, { name = "Thrall" } }

if m == "default" then
	wb.expect("off by default", (ns.db.fortitudeGroup or ns.db.innerFireGroup or ns.db.divineSpiritGroup or ns.db.shadowProtectionGroup) and true or false, false)
	wb.expect("alone, the setting off: the cards as before", All(), true)
elseif m == "solo" then
	wb.expect("alone: no cards", Any(), false)
	wb.check(not T.macroFor("Power Word: Fortitude"), "and nothing to click or press for Fortitude")
	-- running out alone: no warning either
	wb.setAuras({ wb.aura("Inner Fire", 588, 60) }, "player"); wb.advance(6)
	wb.check(not wb.printed("Inner Fire: "), "no warning alone")
	wb.expect("no countdown card alone", wb.shown(INNER), false)
elseif m == "joins" then
	wb.expect("alone: no cards", Any(), false)
	wb.join(PARTY); wb.advance(0.5)
	wb.expect("in a party: the cards", All(), true)
	wb.check(T.macroFor("Power Word: Fortitude"), "a click casts Fortitude")
elseif m == "leaves" then
	wb.join(PARTY); wb.advance(0.5)
	wb.expect("in a party: the cards", All(), true)
	wb.leave(); wb.advance(0.5)
	wb.expect("alone again: gone", Any(), false)
elseif m == "raid" then
	wb.join(PARTY, true); wb.advance(0.5)
	wb.expect("in a raid: the cards", All(), true)
elseif m == "perbuff" then
	local fort, inner, spirit = Cards()
	wb.expect("Fortitude waits for a group", fort, false)
	wb.expect("Inner Fire waits for a group", inner, false)
	wb.expect("Divine Spirit, its switch off, shows alone", spirit, true)
elseif m == "rested" then
	-- Well-Rested is not one of these cards: it warns alone as before
	wb.expect("alone: no priest cards", Any(), false)
	wb.expect("Well-Rested missing (Rebuff warning on): its card, alone", wb.shown("SpiritboundWellRestedFrame"), true)
	wb.setAuras({ wb.aura("Well-Rested", 429959, 120) }, "player"); wb.advance(6)
	wb.check(wb.printed("Well%-Rested: 2 min left"), "and its warning before it runs out, alone")
elseif m == "secret" then
	-- an answer that can't be read counts as in a group: the cards show
	rawset(wb.G, "IsInGroup", function() return wb.SECRET end)
	wb.fire("GROUP_ROSTER_UPDATE"); wb.advance(0.5)
	wb.expect("group state hidden: the cards", All(), true)
elseif m == "options" then
	wb.slash("/spirit")
	for i, p in ipairs(ns.optionsState.pages) do if p.title == "Buffs" then ns.optionsState.Select(i) end end
	local n = 0
	for _, f in ipairs(wb.frames()) do
		for _, r in ipairs(f.__regions or {}) do
			if r.__text == "Only in a group" and r:IsVisible() then n = n + 1 end
		end
	end
	wb.expect("an Only in a group switch per buff card", n, #ns.BUFFS)
end

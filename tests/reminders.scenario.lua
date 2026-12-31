--@moods: fortitude innerFire warning rested fed migrate assigned page
-- "Show when" per reminder (LibBound 98): Always, Only in a group, Hide in raid. It gates the card, its
-- warning and what the buff key casts; the Reminders page has a row per reminder.
local T = dofile(wb.dir .. "/tests/_priest.lua")
local R = dofile(wb.dir .. "/Libs/LibBound/tests/reminders.lua")
local m = wb.mood
T.priest(m == "fortitude" and { 1243 } or m == "assigned" and { 1243 } or { 1243, 588, 14752 })
local s = wb.state
local db = {}
if m == "innerFire" then s.auras.player = { wb.aura("Power Word: Fortitude", 1243, 1800), wb.aura("Divine Spirit", 14752, 1800) } end
if m == "warning" then
	db.innerFireWhen = "group"
	s.auras.player = { wb.aura("Inner Fire", 588, 60) }
elseif m == "rested" then db.wellRestedKeep = true
elseif m == "fed" then
	db.wellFedWhen = "group"
	s.auras.player = { wb.aura("Well Fed", 19705, 1800) }
elseif m == "migrate" then db.fortitudeGroup, db.innerFireGroup, db.divineSpiritGroup = true, false, true
end
wb.login({ saved = { SpiritboundDB = db } })
local ns = wb.ns
wb.advance(7)
local KEY = "SpiritboundBuffKey"
if m == "fortitude" then
	-- in a group the key also casts it on the others: Hide in raid keeps it off the raid too
	wb.G.UnitCanAssist = function(_, unit) return wb.unit(unit) ~= nil end
	R.Card(ns, "fortitude", "SpiritboundFortitudeFrame", { spell = "Power Word: Fortitude", key = KEY })
elseif m == "innerFire" then
	R.Card(ns, "innerFire", "SpiritboundInnerFireFrame", { spell = "Inner Fire", key = KEY })
elseif m == "warning" then
	wb.check(not wb.printed("Inner Fire: "), "Only in a group, alone: no warning before it runs out")
	wb.expect("and no countdown card", wb.shown("SpiritboundInnerFireFrame"), false)
	R.Go("party")
	wb.check(wb.printed("Inner Fire: "), "in a party: the warning that was due")
	wb.expect("and the card", wb.shown("SpiritboundInnerFireFrame"), true)
elseif m == "rested" then
	R.Card(ns, "wellRested", "SpiritboundWellRestedFrame")
elseif m == "fed" then
	wb.setAuras({}, "player"); wb.advance(1)
	wb.check(not wb.printed("Well Fed is gone"), "Only in a group, alone: not a word when it goes")
	wb.setAuras({ wb.aura("Well Fed", 19705, 1800) }, "player"); wb.advance(1)
	R.Go("party")
	wb.setAuras({}, "player"); wb.advance(1)
	wb.check(wb.printed("Well Fed is gone"), "in a party: chat says it")
elseif m == "migrate" then
	-- the test build's switch "Only in a group" (<key>Group)
	wb.expect("Fortitude, on", ns.db.fortitudeWhen, "group")
	wb.expect("Inner Fire, off", ns.db.innerFireWhen, "always")
	wb.expect("Divine Spirit, on", ns.db.divineSpiritWhen, "group")
	local saved = wb.saved("SpiritboundDB")
	wb.expect("the old setting is gone", saved.fortitudeGroup == nil and saved.innerFireGroup == nil and saved.divineSpiritGroup == nil, true)
	wb.expect("alone: no Fortitude card", wb.shown("SpiritboundFortitudeFrame"), false)
	wb.expect("Inner Fire still shows", wb.shown("SpiritboundInnerFireFrame"), true)
	ns.db.fortitudeWhen = "noraid"
	wb.reload(); wb.advance(1)
	wb.expect("a later choice stays after /reload", wb.ns.db.fortitudeWhen, "noraid")
elseif m == "assigned" then
	-- a group buff you took on the Group page is yours to give, as with its Show switch off
	wb.G.UnitCanAssist = function(_, unit) return wb.unit(unit) ~= nil end
	ns.db.fortitudeWhen = "noraid"
	R.Go("raid")
	local btn = wb.frame(KEY)
	wb.expect("Hide in raid: the key gives nobody Fortitude", btn:GetAttribute("macrotext"), "")
	ns.lib.AssignOwner = function() return "Me", true end
	wb.advance(1)
	wb.check((btn:GetAttribute("macrotext") or ""):find("Power Word: Fortitude", 1, true), "assigned to you: it does")
elseif m == "page" then
	R.Rows(ns, { "Power Word: Fortitude", "Inner Fire", "Divine Spirit", "Shadow Protection", "Shadowform", "Well-Rested", "Well Fed", "Camp Benefits" })
	R.Sliders(ns, { "Power Word: Fortitude", "Inner Fire", "Divine Spirit", "Shadow Protection" }, "Warning time")
end

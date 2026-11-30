--@moods: mounted mountedoff resting restingoff options gonelater
-- buff cards wait while mounted or in a city or inn (LibBound 55: quietMounted, quietResting)
local T = dofile(wb.dir .. "/tests/_priest.lua")
local m = wb.mood
T.priest({ 1243, 588 })
local db = {}
if m == "mounted" then db.quietMounted = true end
if m == "resting" then db.quietResting = true end
wb.login({ saved = { SpiritboundDB = db } })
wb.advance(7)
local name = "SpiritboundFortitudeFrame"
wb.expect("Fortitude missing: the card", wb.shown(name), true)
if m == "mounted" or m == "mountedoff" then
	wb.mount(true); wb.advance(1)
	wb.expect(m == "mounted" and "Hide while mounted: gone while riding" or "the setting off: still there while riding",
		wb.shown(name), m ~= "mounted")
	wb.mount(false); wb.advance(1)
	wb.expect("off the mount: back", wb.shown(name), true)
elseif m == "resting" or m == "restingoff" then
	wb.state.resting = true; wb.fire("PLAYER_UPDATE_RESTING"); wb.advance(0.5)
	wb.expect(m == "resting" and "Hide in cities and inns: gone in town" or "the setting off: still there in town",
		wb.shown(name), m ~= "resting")
	wb.state.resting = false; wb.fire("PLAYER_UPDATE_RESTING"); wb.advance(0.5)
	wb.expect("out of town: back", wb.shown(name), true)
elseif m == "gonelater" then
	-- Well Fed runs out while riding: "Well Fed is gone" comes when you get off
	local ns = wb.ns
	ns.db.quietMounted = true
	wb.state.auras.player = { wb.aura("Well Fed", 19705, 900) }
	wb.fire("UNIT_AURA", "player"); wb.advance(1)
	wb.mount(true); wb.advance(1)
	wb.state.auras.player = {}
	wb.fire("UNIT_AURA", "player"); wb.advance(1)
	wb.check(not wb.printed("Well Fed is gone"), "riding: not yet")
	wb.mount(false); wb.advance(1)
	wb.check(wb.printed("Well Fed is gone"), "off the mount: now")
elseif m == "options" then
	local ns = wb.ns
	wb.expect("both off by default", (ns.db.quietMounted or ns.db.quietResting) and true or false, false)
	wb.slash("/spirit")
	for i, p in ipairs(ns.optionsState.pages) do if p.title == "Skin" then ns.optionsState.Select(i) end end
	local found = {}
	for _, f in ipairs(wb.frames()) do
		for _, r in ipairs(f.__regions or {}) do
			if r.__text and r:IsVisible() then found[r.__text] = true end
		end
	end
	wb.check(found["Hide buff cards while mounted"] and found["Hide them in cities and inns"], "the Skin page (General) has both switches")
end

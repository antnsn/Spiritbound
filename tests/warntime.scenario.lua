--@moods: default short long saved clamp slider
-- "Warn with time left" per buff card (<key>Minutes, Warning time page): 30 s to 5 min, 2 min by default.
-- A saved value stays; one outside the range moves to the nearest end.
local T = dofile(wb.dir .. "/tests/_priest.lua")
local m = wb.mood
T.priest({ 1243, 588 }) -- Fortitude, Inner Fire
local db = ({
	short = { innerFireMinutes = 0.5 }, long = { innerFireMinutes = 5 }, saved = { innerFireMinutes = 1 },
	clamp = { innerFireMinutes = 30, fortitudeMinutes = 0, divineSpiritMinutes = "x", shadowProtectionMinutes = 1.2 },
})[m] or {}
wb.state.auras.player = { wb.aura("Power Word: Fortitude", 1243, 1800), wb.aura("Inner Fire", 588, 240) }
wb.login({ saved = { SpiritboundDB = db } })
local ns = wb.ns
wb.advance(7) -- Inner Fire: 233 s left
local INNER = "SpiritboundInnerFireFrame"
local function Warned() return wb.printed("Inner Fire: ") and true or false end

if m == "default" then
	wb.expect("2 min by default", ns.db.innerFireMinutes, 2)
	wb.expect("3:53 left: no warning yet", Warned(), false)
	wb.advance(110) -- 123 s left
	wb.expect("just over 2 min left: still none", Warned(), false)
	wb.advance(6) -- 117 s left
	wb.check(wb.printed("Inner Fire: 2 min left"), "the warning at 2 min")
	wb.expect("and the countdown card", wb.shown(INNER), true)
elseif m == "short" then
	wb.advance(170) -- 63 s left
	wb.expect("a minute left, set to 30 s: no warning", Warned(), false)
	wb.expect("no card", wb.shown(INNER), false)
	wb.advance(36) -- 27 s left
	wb.check(wb.printed("Inner Fire: %d+ sec left"), "the warning at 30 s, in seconds")
	wb.expect("and the countdown card", wb.shown(INNER), true)
elseif m == "long" then
	wb.check(wb.printed("Inner Fire: 4 min left"), "set to 5 min: the warning comes at once with 3:53 left")
	wb.expect("and the countdown card", wb.shown(INNER), true)
elseif m == "saved" then
	wb.expect("a saved warning time stays", ns.db.innerFireMinutes, 1)
	wb.reload(); wb.advance(1)
	wb.expect("and after /reload", wb.ns.db.innerFireMinutes, 1)
elseif m == "clamp" then
	wb.expect("above the range: 5 min", ns.db.innerFireMinutes, 5)
	wb.expect("below the range: 30 s", ns.db.fortitudeMinutes, 0.5)
	wb.expect("not a number: the default", ns.db.divineSpiritMinutes, 2)
	wb.expect("between two steps: the nearest", ns.db.shadowProtectionMinutes, 1)
elseif m == "slider" then
	wb.slash("/spirit")
	for i, p in ipairs(ns.optionsState.pages) do if p.title == "Warning time" then ns.optionsState.Select(i) end end
	local titles, sliders = 0, {}
	for _, f in ipairs(wb.frames()) do
		if f.__scripts and f.__scripts.OnValueChanged and f:IsVisible() then sliders[#sliders + 1] = f end
		for _, r in ipairs(f.__regions or {}) do
			if r.__text and r:IsVisible() and r.__text:find("^Warn with time left  ") then
				titles = titles + 1
				wb.check(r.__text:find("0.5-5 min", 1, true), "the range beside the label: 0.5-5 min")
			end
		end
	end
	wb.expect("a Warn with time left slider per buff card", titles, #ns.BUFFS)
	-- the stand-in client's sliders keep no value: move the second card's (Inner Fire) through its script
	wb.expect("the page's sliders are the four warning times", #sliders, #ns.BUFFS)
	local inner = sliders[2]
	inner.__scripts.OnValueChanged(inner, 1.2) -- between two steps: the nearest
	wb.expect("moving the Inner Fire slider sets innerFireMinutes", ns.db.innerFireMinutes, 1)
	wb.expect("the other cards keep theirs", ns.db.fortitudeMinutes, 2)
	wb.advance(120) -- 113 s left, set to 1 min
	wb.expect("set to 1 min, 1:53 left: no warning", Warned(), false)
	wb.advance(60) -- 53 s left
	wb.check(wb.printed("Inner Fire: "), "the warning at 1 min")
end

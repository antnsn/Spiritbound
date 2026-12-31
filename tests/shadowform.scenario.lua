--@moods: show untalented combat learn when key off hidden away unlocked
-- the Shadowform card: you know Shadowform and are not in it, nothing else
local T = dofile(wb.dir .. "/tests/_priest.lua")
local R = dofile(wb.dir .. "/Libs/LibBound/tests/reminders.lua")
local m = wb.mood
local CARD, SF = "SpiritboundShadowformFrame", 15473
T.priest((m == "untalented" or m == "learn") and {} or { SF })
local function Form(n) wb.form(n); wb.advance(0.2) end
wb.login({ saved = { SpiritboundDB = m == "away" and { quietMounted = true } or {} } })
local ns = wb.ns
wb.expect("quiet right after login", wb.shown(CARD), false)
wb.advance(7)
local function Overlay() return wb.frame(CARD).overlay end
local function HasText(text) return wb.frame(CARD).statusText:GetText() == text end
if m == "show" then
	wb.expect("on by default", ns.db.shadowform, true)
	wb.expect("known, not in the form: the card", wb.shown(CARD), true)
	wb.check(HasText("Missing: click to cast"), "it says a click casts it")
	local o = Overlay()
	wb.expect("a click offers the cast", o:IsShown(), true)
	wb.expect("and never takes you out of the form", o:GetAttribute("macrotext"), "/cast [nocombat,noform] Shadowform")
	Form(1)
	wb.expect("in the form: gone", wb.shown(CARD), false)
	wb.expect("the click too", o:IsShown(), false)
	Form(0)
	wb.expect("out of it: back", wb.shown(CARD), true)
elseif m == "untalented" then
	wb.expect("without the talent: no card", wb.shown(CARD), false)
	Form(1); Form(0)
	wb.expect("whatever the form does", wb.shown(CARD), false)
elseif m == "combat" then
	Form(1)
	wb.combat(true); wb.advance(1)
	wb.expect("in the form in a fight: no card", wb.shown(CARD), false)
	Form(0)
	wb.expect("leaving it in the fight: the card", wb.shown(CARD), true)
	wb.check(HasText("Not in Shadowform"), "no word of a click, which can't cast in a fight")
	wb.expect("no click to cast", Overlay():IsShown(), false)
	Form(1)
	wb.expect("back in: gone, still in the fight", wb.shown(CARD), false)
	Form(0)
	wb.combat(false); wb.advance(0.2)
	wb.check(HasText("Missing: click to cast"), "after the fight the click is back")
	wb.expect("and casts", Overlay():IsShown(), true)
elseif m == "learn" then
	wb.expect("not learned: no card", wb.shown(CARD), false)
	wb.state.known[SF] = nil
	wb.fire("SPELLS_CHANGED"); wb.advance(0.2)
	wb.expect("learned: the card", wb.shown(CARD), true)
	wb.state.known[SF] = false
	wb.fire("SPELLS_CHANGED"); wb.advance(0.2)
	wb.expect("respecced: gone", wb.shown(CARD), false)
elseif m == "when" then
	R.Card(ns, "shadowform", CARD)
elseif m == "key" then
	local btn = wb.frame("SpiritboundBuffKey")
	wb.expect("the card is up", wb.shown(CARD), true)
	for _, attr in ipairs({ "macrotext", "combatmacro" }) do
		wb.check(not (btn:GetAttribute(attr) or ""):find("Shadowform", 1, true), "the buff key leaves it alone: " .. attr)
	end
elseif m == "off" then
	ns.db.shadowform = false; ns.Refresh()
	wb.expect("Show off: no card", wb.shown(CARD), false)
	ns.db.shadowform = true; ns.Refresh()
	wb.expect("on: back", wb.shown(CARD), true)
elseif m == "hidden" then
	rawset(wb.G, "GetShapeshiftForm", function() return wb.SECRET end)
	wb.fire("UPDATE_SHAPESHIFT_FORM"); wb.advance(0.2)
	wb.expect("a form the game hides: no card", wb.shown(CARD), false)
elseif m == "away" then
	wb.mount(true); wb.advance(1)
	wb.expect("Hide buff cards while mounted: this one too", wb.shown(CARD), false)
	wb.mount(false); wb.advance(1)
	wb.expect("off the mount: back", wb.shown(CARD), true)
elseif m == "unlocked" then
	Form(1)
	wb.slash("/spirit unlock"); wb.advance(0.5)
	wb.expect("unlocked: the sample to place", wb.shown(CARD), true)
	wb.expect("without a click to cast", Overlay():IsShown(), false)
	wb.slash("/spirit lock"); wb.advance(0.5)
	wb.expect("locked: gone", wb.shown(CARD), false)
end

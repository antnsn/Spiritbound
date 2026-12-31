-- Spiritbound's option pages; LibBound adds Extras and Skin, and builds the window.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

local function BuffPage(UI)
	local p = UI.NewPage("Buffs", "A card when a buff is missing or running out. Click it to cast (out of combat).")
	local W = UI.CONTENT_W
	-- one row of four switches; the short labels get narrow columns, as on the Extras page
	local short = math.floor(W * 0.18)
	local long = math.floor((W - 2 * short) / 2)
	local function Update() ns.UpdateBuffTimers() end
	for _, b in ipairs(ns.BUFFS) do
		p:Add(UI.Section(p, p.y - 2, b.label) + 2)
		UI.DBToggle(p, 0, p.y, short, b.key, "Show")
		UI.DBToggle(p, short, p.y, short, b.key .. "Sound", "Sound")
		UI.DBToggle(p, short * 2, p.y, long, b.key .. "Keep", "When missing", nil, Update)
		UI.DBToggle(p, short * 2 + long, p.y, W - short * 2 - long, b.key .. "Group", "Only in a group", nil, Update)
		p:Add(34)
	end
	p:Add(UI.Note(p, p.y, "Divine Spirit is trained at level 30; Shadow Protection is off until you turn it on."))
	p:Add(UI.Section(p, p.y - 2, "Group buffs") + 2)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "groupCard", "A card with who in the group lacks a buff",
		"Out of combat. Its tooltip names them.")) + 6)
	p:Add(select(2, UI.Slider(p, p.y, "Buff key: a Prayer when this many in a group need it", "prayerMin", 0, 5, 1, "")) + 8)
	p:Add(UI.Note(p, p.y, "The Prayer uses a candle; without one, or at 0, the key casts the single buffs."))
end

-- how long before a buff runs out its warning comes (<key>Minutes). Its own page: four more rows
-- don't fit under the switches on the Buffs page (pages don't scroll)
local function WarnPage(UI)
	local p = UI.NewPage("Warning time", "How long before a buff runs out its card and warning come.")
	local w = ns.WARN_TIME
	for _, b in ipairs(ns.BUFFS) do
		p:Add(UI.Section(p, p.y - 2, b.label) + 2)
		p:Add(select(2, UI.Slider(p, p.y, "Warn with time left", b.key .. "Minutes", w.min, w.max, w.step, " min")) + 8)
	end
	p:Add(UI.Note(p, p.y, "0.5 min is 30 seconds. To get no warning at all, turn off Show on the Buffs page."))
end

local function ReagentPage(UI)
	local p = UI.NewPage("Reagents", "Candles for Prayer of Fortitude and Light Feathers for Levitate.")
	local W = UI.CONTENT_W
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "candles", "Warn when candles run low", "Once you know Prayer of Fortitude.")) + 6)
	p:Add(select(2, UI.Slider(p, p.y, "Candles: warn at", "candleLow", 0, 40, 1, " left")) + 8)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "feathers", "Warn when Light Feathers run low", "Once you know Levitate.")) + 6)
	p:Add(select(2, UI.Slider(p, p.y, "Feathers: warn at", "featherLow", 0, 20, 1, " left")) + 8)
end

local function TravelPage(UI)
	local p = UI.NewPage("Travel", "Levitate and your Hearthstone beside the game menu (Escape).")
	p:Add(select(2, UI.DBToggle(p, 0, p.y, UI.CONTENT_W, "travel", "Show the travel panel when the game menu opens")) + 8)
end

ns.optionPages[#ns.optionPages + 1] = BuffPage
ns.optionPages[#ns.optionPages + 1] = WarnPage
ns.optionPages[#ns.optionPages + 1] = ReagentPage
if ns.CleansePage then ns.optionPages[#ns.optionPages + 1] = ns.CleansePage end -- Dispel (Dispel.lua)
ns.optionPages[#ns.optionPages + 1] = TravelPage
Bound.InstallOptions(ns, { header = "Priest helper", launcher = "Priest helper: buffs, reagents, Levitate." })

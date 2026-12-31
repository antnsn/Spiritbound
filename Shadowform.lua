-- Shadowform card: shows while you know Shadowform (the talent) and are not in it, in and out of
-- combat. The form is not an aura: GetShapeshiftForm() gives 0 for no form, and Shadowform is a
-- priest's only one. Click the card to go into the form (out of combat). Its Show when choice:
-- LibBound's Reminders page (98).
local _, ns = ...
if ns.disabled then return end
local KNOWN = { ns.DATA.shadowform }

ns.AddReminder("shadowform", "Shadowform")

-- the talent is there and you are not in the form; an answer the game hides counts as no
function ns.ShadowformMissing()
	if not ns.BestRank(KNOWN) then return false end
	local ok, form = pcall(GetShapeshiftForm)
	return ok and not ns.IsSecret(form) and form == 0
end

local M = {}
ns.modules[#ns.modules + 1] = M
local card, overlay
local quietUntil = 0 -- right after login or zoning the form may not be known yet (as the buff cards)

function M:Update()
	if not card then return end
	local want = ns.unlocked or (ns.db.shadowform and ns.ShowWhen("shadowform") and not ns.BuffsAway()
		and GetTime() >= quietUntil and ns.ShadowformMissing())
	if want then
		local sample = ns.unlocked and true or false
		card:SetFaded(not sample); card:SetUrgent(not sample)
		card:SetStatus((sample or not ns.InCombat()) and "Missing: click to cast" or "Not in Shadowform", not sample)
		card:Show(); card:Glow(not sample)
	else
		card:Glow(false); card:Hide()
	end
	-- noform: a second click must not take you out of the form again
	local spell = want and ns.SpellName(KNOWN[1]) or nil
	overlay:Sync(spell, "player", ns.Help.shadowform, spell and "/cast [nocombat,noform] " .. spell)
end

function M:Init()
	card = ns.MakeCard("SpiritboundShadowformFrame")
	card:SetIcon(136200)
	card:SetTitle("Shadowform")
	card:SetExplain(ns.Help.shadowform)
	ns.MakeMovable(card, "shadowformPoint")
	ns.ApplyPoint(card, "shadowformPoint")
	overlay = ns.CastOverlay(card)
	-- the buff key casts what the overlays in this list offer: Shadowform is not one of its buffs
	for i = #ns.overlays, 1, -1 do
		if ns.overlays[i] == overlay then table.remove(ns.overlays, i) end
	end
	local function Update() M:Update() end
	local f = CreateFrame("Frame")
	for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "SPELLS_CHANGED" }) do
		f:RegisterEvent(e)
	end
	-- the form, the talents, a mount, a city or inn (quietMounted, quietResting)
	for _, e in ipairs({ "UPDATE_SHAPESHIFT_FORM", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_TALENT_UPDATE",
		"PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_UPDATE_RESTING" }) do
		pcall(f.RegisterEvent, f, e)
	end
	f:RegisterUnitEvent("UNIT_AURA", "player")
	local function Quiet() quietUntil = GetTime() + 5; C_Timer.After(5.5, Update) end
	f:SetScript("OnEvent", function(_, event)
		if event == "PLAYER_ENTERING_WORLD" then Quiet() end
		if event == "PLAYER_MOUNT_DISPLAY_CHANGED" then C_Timer.After(0.3, Update) end -- IsMounted can lag
		M:Update()
	end)
	C_Timer.NewTicker(5, Update) -- a change no event told about
	Quiet()
	M:Update()
end

-- Your DoTs on your target, with the time left drawn by the game (LibBound DotWatch).
-- Spell IDs and durations are Classic values, placeholders until checked in game (bead). Every known
-- rank is also found by name in your spellbook; Forever's own spells (Vampiric Touch, Void Plague)
-- are found only that way, and take their icon from it. Each bar has its own colour, so they read apart.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

Bound.InstallDotWatch(ns, {
	{ key = "swp", name = "Shadow Word: Pain", icon = 136207, duration = 18, color = { 0.58, 0.32, 0.88 },
		ids = { 589, 594, 970, 992, 2767, 10892, 10893, 10894 } },
	{ key = "vt", name = "Vampiric Touch", duration = 15, color = { 0.30, 0.45, 0.90 }, ids = {} },
	{ key = "plague", name = "Devouring Plague", icon = 136188, duration = 24, color = { 0.40, 0.70, 0.30 },
		ids = { 2944, 19276, 19277, 19278, 19279, 19280 } },
	{ key = "embrace", name = "Vampiric Embrace", icon = 136230, duration = 60, color = { 0.80, 0.22, 0.28 },
		ids = { 15286 } },
	{ key = "void", name = "Void Plague", duration = 24, color = { 0.25, 0.65, 0.60 }, ids = {} },
	-- a Troll racial on Forever: only when you know it (IsPlayerSpell, or found by name in the spellbook)
	{ key = "hex", name = "Hex of Weakness", icon = 136150, duration = 120, color = { 0.70, 0.55, 0.30 }, talent = 9035,
		ids = { 9035, 19281, 19282, 19283, 19284, 19285 } },
})

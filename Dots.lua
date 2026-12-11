-- Your DoTs on your target, with the time left drawn by the game (LibBound DotWatch).
-- Spell IDs and durations are Classic values, placeholders until checked in game (bead). Every known
-- rank is also found by name in your spellbook; Forever's own spells (Vampiric Touch, Void Plague)
-- are found only that way, and take their icon from it.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

Bound.InstallDotWatch(ns, {
	{ key = "swp", name = "Shadow Word: Pain", icon = 136207, duration = 18,
		ids = { 589, 594, 970, 992, 2767, 10892, 10893, 10894 } },
	{ key = "vt", name = "Vampiric Touch", duration = 15, ids = {} },
	{ key = "plague", name = "Devouring Plague", icon = 136188, duration = 24,
		ids = { 2944, 19276, 19277, 19278, 19279, 19280 } },
	{ key = "void", name = "Void Plague", duration = 24, ids = {} },
	{ key = "hex", name = "Hex of Weakness", icon = 136150, duration = 120,
		ids = { 9035, 19281, 19282, 19283, 19284, 19285 } },
})

-- The stats a priest gears for, per spec, for the panel beside the character sheet (LibBound Stats).
-- tree: the talent tree in the game's order; the tree with the most points picks the preset, the
-- Stats options page can pick another and tick rows on or off. Row ids: lib.STAT_ROWS in LibBound.
local _, ns = ...
if ns.disabled then return end

local function Healer() return { "heal", "int", "mp5", "spi", "scrit" } end
ns.StatPresets({
	{ key = "disc", name = "Discipline", tree = 1, rows = Healer() },
	{ key = "holy", name = "Holy", tree = 2, default = true, rows = Healer() }, -- before any talent point
	{ key = "shadow", name = "Shadow", tree = 3, rows = { "spellhit", "spShadow", "scrit", "int" } },
})

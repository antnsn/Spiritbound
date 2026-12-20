--@moods: presets off
-- the stats panel beside the character sheet (LibBound Stats, tests/stats.lua): each spec shows
-- its rows in order and is never empty, rows are switched on the Stats page, hit reads "x% / cap",
-- the master switch turns it all off, and the text stays inside the box
local T = dofile(wb.dir .. "/tests/_priest.lua")
T.priest({ 1243 })
if wb.mood == "off" then
	wb.login({ saved = { SpiritboundDB = { stats = false } } })
	wb.advance(7)
	local S = dofile(wb.dir .. "/Libs/LibBound/tests/stats.lua")
	S.Off(wb.ns)
else
	wb.login()
	wb.advance(7)
	local S = dofile(wb.dir .. "/Libs/LibBound/tests/stats.lua")
	S.Fake()
	local healer = { "heal", "int", "mp5", "spi", "scrit" }
	S.Run(wb.ns, {
		{ trees = { 0, 0, 0 }, name = "Holy", rows = healer }, -- no talent point yet
		{ trees = { 31, 0, 20 }, name = "Discipline", rows = healer },
		{ trees = { 20, 31, 0 }, name = "Holy", rows = healer },
		{ trees = { 5, 10, 36 }, name = "Shadow", rows = { "spellhit", "spShadow", "scrit", "int" } },
	})
end

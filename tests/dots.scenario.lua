--@moods: shown forever load listed scale others
-- Your DoTs on the target (Dots.lua, LibBound DotWatch)
local T = dofile(wb.dir .. "/tests/_priest.lua")
local m = wb.mood
T.priest({ 1243 })
local s = wb.state
s.spells[589] = "Shadow Word: Pain"
s.target = { name = "Defias Thug", enemy = true, guid = "Creature-0-1-1-1-100-1" }
if m == "load" then s.inCombat = true end -- the build waits, so the add-on loader can be watched
if m == "scale" then s.spells[15286] = "Vampiric Embrace" end
wb.login(m == "scale" and { saved = { SpiritboundDB = { dotLook = "timelineV" } } } or nil)
wb.advance(1)
local ns = wb.ns
local name = "SpiritboundDots"
local function keys()
	local out = {}
	for _, slot in ipairs(ns.DotSlots()) do out[#out + 1] = slot.key end
	return table.concat(out, ",")
end

if m == "shown" then
	wb.combat(true); wb.advance(0.5)
	wb.check(wb.shown(name) and wb.frame(name):GetAlpha() > 0, "in combat with a hostile target: shown")
	wb.expect("only what you know: Shadow Word: Pain", keys(), "swp")
elseif m == "forever" then
	-- a Forever spell: no ID in the list; the spellbook names it and gives its icon
	s.spells[1234567] = { name = "Vampiric Touch", icon = 999 }
	rawset(wb.G, "C_SpellBook", {
		GetNumSpellBookSkillLines = function() return 1 end,
		GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = 1 } end,
		GetSpellBookItemInfo = function() return { spellID = 1234567 } end,
		GetSpellBookItemName = function() return "Vampiric Touch" end,
	})
	wb.fire("SPELLS_CHANGED"); wb.advance(0.3)
	wb.expect("found in the spellbook: shown", keys(), "swp,vt")
	local vt = ns.DotSlots()[2]
	wb.expect("with the spell's own icon", vt.iconTex:GetTexture(), 999)
elseif m == "load" then
	local loaded
	rawset(wb.G, "C_AddOns", setmetatable({ IsAddOnLoaded = function() return false end,
		LoadAddOn = function(n) loaded = n end }, { __index = wb.G.C_AddOns }))
	wb.combat(false); wb.advance(0.5)
	wb.expect("the game's aura container add-on is loaded first (no proc watch here)", loaded, "Blizzard_AuraContainer")
elseif m == "listed" then
	-- an entry without an icon whose ID is already in the list: the spellbook gives it one too
	local swp = ns.dotWatch.slots[1]
	swp.members[1].icon = nil
	s.spells[589] = { name = "Shadow Word: Pain", icon = 777 }
	rawset(wb.G, "C_SpellBook", {
		GetNumSpellBookSkillLines = function() return 1 end,
		GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = 1 } end,
		GetSpellBookItemInfo = function() return { spellID = 589 } end,
		GetSpellBookItemName = function() return "Shadow Word: Pain" end,
	})
	wb.fire("SPELLS_CHANGED"); wb.advance(0.3)
	wb.expect("the spell's icon", swp.iconTex:GetTexture(), 777)
elseif m == "scale" then
	-- the timeline fits what you use (LibBound 91): a 60 s Vampiric Embrace you haven't cast doesn't stretch it
	wb.expect("nothing cast: the DoTs up to 30 s (Shadow Word: Pain, 18 s)", ns.dotWatch.scaleSec, 20)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "cast-1", 15286)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 15286); wb.advance(0.3)
	wb.expect("Vampiric Embrace cast out of combat: it grows to fit it", ns.dotWatch.scaleSec, 60)
	wb.advance(301); wb.fire("PLAYER_REGEN_ENABLED"); wb.advance(0.3)
	wb.expect("five minutes on: back to the short ones", ns.dotWatch.scaleSec, 20)
elseif m == "others" then
	-- your other mobs (LibBound 92): a block per mob with a DoT that isn't your target
	local name = "SpiritboundDotOthers"
	local function others() return wb.shown(name) end
	wb.combat(true); wb.advance(0.3)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "cast-1", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 589); wb.advance(0.3)
	wb.check(not others(), "on your target only: nothing in the other frame")
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3)
	wb.check(others(), "another target: the first mob shows in the other frame")
	local b = ns.dotWatch.others.blocks[1]
	wb.expect("named", b.name:GetText(), "Defias Thug")
	wb.check(b.rows[1]:IsShown() and b.rows[1].label:GetText() == "Shadow Word: Pain", "with its Shadow Word: Pain")
	local _, max = b.rows[1]:GetMinMaxValues()
	wb.expect("counting down from 18 s", max, 18)
	wb.advance(18.5)
	wb.check(not others(), "the timer ran out: gone")
	-- dies while you look at it on its nameplate... here: as the target again, dead
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Pillager", "cast-2", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-2", 589)
	s.target = { name = "Defias Thug", enemy = true, guid = "Creature-0-1-1-1-100-1" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3)
	wb.check(others(), "the Pillager shows")
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2", dead = true }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.5)
	s.target = { name = "Defias Thug", enemy = true, guid = "Creature-0-1-1-1-100-1" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3)
	wb.check(not others(), "seen dead: gone")
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "cast-3", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-3", 589)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3)
	wb.check(others(), "shown again")
	wb.combat(false); wb.advance(0.3)
	wb.check(not others(), "the fight ends: cleared")
	-- dungeon: the target's GUID is hidden, so nothing is kept for other mobs
	wb.combat(true)
	s.target = { name = "Defias Thug", enemy = true, guid = wb.secret and wb.secret("Creature-0-1-1-1-100-1") or nil }
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "cast-4", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-4", 589)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3)
	wb.check(not others(), "a hidden mob isn't kept")
end

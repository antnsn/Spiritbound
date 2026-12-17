--@moods: shown forever load listed oldlook others hidden plates instance pull pullflight platelink hiddenname oldmin minimize hex page fit
-- Your DoTs on the target (Dots.lua, LibBound DotWatch)
local T = dofile(wb.dir .. "/tests/_priest.lua")
local m = wb.mood
T.priest({ 1243 })
local s = wb.state
s.spells[589] = "Shadow Word: Pain"
s.target = { name = "Defias Thug", enemy = true, guid = "Creature-0-1-1-1-100-1" }
if m == "load" then s.inCombat = true end -- the build waits, so the add-on loader can be watched
if m == "oldlook" then s.spells[15286] = "Vampiric Embrace" end
-- Hex of Weakness: a higher rank the game names for every priest (how it showed for all), rank 1 unknown
if m == "hex" then s.spells[19281] = "Hex of Weakness"; s.spells[9035] = "Hex of Weakness"; s.known[9035] = false end
local saved = m == "oldlook" and { dotLook = "timelineV" }
	or m == "oldmin" and { minimized = { dotOthersPoint = true } } or nil -- minimized before 93
wb.login(saved and { saved = { SpiritboundDB = saved } } or nil)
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
elseif m == "oldlook" then
	-- a timeline saved before LibBound 93: bars, with nothing of the timeline left
	local f = wb.frame(name)
	wb.expect("bars: two rows", keys(), "swp,embrace")
	wb.expect("as wide as a bar", f:GetWidth(), 170)
	wb.expect("as high as two rows", f:GetHeight(), 38)
	wb.check(ns.dotWatch.strip == nil and ns.dotWatch.scaleSec == nil, "no timeline strip or scale")
	wb.combat(true); wb.advance(0.5)
	wb.check(f:GetAlpha() > 0, "shown in combat as bars")
	wb.check(#wb.takeErrors() == 0, "no errors")
elseif m == "others" then
	-- your mobs (LibBound 92, 93): a block per mob with your DoTs, your target's framed
	local name = "SpiritboundDotOthers"
	local O = ns.dotWatch.others
	local function shownBlocks()
		local n = 0
		for _, b in ipairs(O.blocks) do if b:IsShown() then n = n + 1 end end
		return wb.shown(name) and n or 0
	end
	local function framed(b) return b.edges[1]:IsShown() end
	local function target(t) s.target = t; wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3) end
	local function cast(n) wb.fire("UNIT_SPELLCAST_SENT", "player", s.target.name, "c" .. n, 589); wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c" .. n, 589); wb.advance(0.3) end
	local thug = s.target
	local pill = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.combat(true); wb.advance(0.3)
	cast(1)
	wb.expect("your target is in it", shownBlocks(), 1)
	wb.check(framed(O.blocks[1]), "framed: it is your target")
	wb.expect("named", O.blocks[1].name:GetText(), "Defias Thug")
	target(pill)
	wb.expect("another target: still one block", shownBlocks(), 1)
	wb.check(not framed(O.blocks[1]), "the Thug isn't your target any more: no frame")
	local b = O.blocks[1]
	wb.check(b.rows[1]:IsShown() and b.rows[1].label:GetText() == "Shadow Word: Pain", "with its Shadow Word: Pain")
	local _, max = b.rows[1]:GetMinMaxValues()
	wb.expect("counting down from 18 s", max, 18)
	cast(2)
	wb.expect("the Pillager too: two blocks", shownBlocks(), 2)
	wb.check(framed(O.blocks[2]) and not framed(O.blocks[1]), "only the target's is framed")
	wb.advance(18.5)
	wb.expect("the timers ran out: gone", shownBlocks(), 0)
	-- seen dead as the target: gone
	cast(3); target(thug); cast(4)
	wb.expect("two again", shownBlocks(), 2)
	target({ name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2", dead = true }); wb.advance(0.3)
	wb.expect("the Pillager seen dead: gone", shownBlocks(), 1)
	wb.combat(false); wb.advance(0.3)
	wb.expect("the fight ends: cleared", shownBlocks(), 0)
elseif m == "hidden" then
	-- Forever hides GUID and name, and no nameplates (LibBound 93): the mob can't be followed, so it
	-- isn't listed; the report says why and you're told once to turn on enemy nameplates
	local name = "SpiritboundDotOthers"
	s.target = { name = wb.SECRET, enemy = true, guid = wb.SECRET }
	wb.combat(true); wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "", "c1", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c1", 589); wb.advance(0.3)
	wb.check(not wb.shown(name), "not listed")
	wb.check(wb.printed("turn on enemy nameplates"), "told to turn on enemy nameplates")
	wb.slash("/spirit dots")
	wb.check(wb.printed("not in the mobs frame, the game hides which mob it is"), "the report: why")
	wb.check(wb.printed("Target: GUID hidden, name hidden, nameplate none"), "the report: what the game hides")
	-- a spell ID the game hides is dropped, and said so; and a cast with no target
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c2", wb.SECRET)
	s.target = nil; wb.fire("PLAYER_TARGET_CHANGED")
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c3", 589)
	wb.slash("/spirit dots")
	wb.check(wb.printed("a cast with a hidden spell ID: dropped"), "the report: a hidden spell ID")
	wb.check(wb.printed("Shadow Word: Pain: dropped, no target"), "the report: no target")
elseif m == "plates" or m == "instance" then
	-- GUIDs hidden, nameplates on (LibBound 93, as in a dungeon): mobs are told apart by their plates,
	-- names (hidden in an instance) only shown. plates: the pull's GUID is readable, then hidden
	local name = "SpiritboundDotOthers"
	local O = ns.dotWatch.others
	local inst = m == "instance"
	if inst then s.instance = { inside = true, kind = "party", name = "The Deadmines", id = 36 } end
	local a = { name = inst and wb.SECRET or "Defias Thug", enemy = true, guid = inst and wb.SECRET or "Creature-0-1-1-1-100-1" }
	local b = { name = inst and wb.SECRET or "Defias Thug", enemy = true, guid = wb.SECRET }
	local plates = { nameplate1 = a, nameplate2 = b }
	local G = wb.G
	local base = { UnitExists = G.UnitExists, UnitGUID = G.UnitGUID, UnitName = G.UnitName, UnitIsDead = G.UnitIsDead, GetRaidTargetIndex = G.GetRaidTargetIndex }
	rawset(G, "UnitExists", function(u) if plates[u] then return true end return base.UnitExists(u) end)
	rawset(G, "UnitGUID", function(u) if plates[u] then return plates[u].guid end return base.UnitGUID(u) end)
	rawset(G, "UnitName", function(u) if plates[u] then return plates[u].name end return base.UnitName(u) end)
	rawset(G, "UnitIsDead", function(u) if plates[u] then return plates[u].dead or false end return base.UnitIsDead(u) end)
	rawset(G, "GetRaidTargetIndex", function(u) if plates[u] then return plates[u].mark end return base.GetRaidTargetIndex(u) end)
	rawset(G, "UnitIsUnit", function(x, y)
		local p, q = plates[x] or wb.unit(x), plates[y] or wb.unit(y)
		return p ~= nil and p == q
	end)
	local function shownBlocks()
		local n = 0
		for _, bl in ipairs(O.blocks) do if bl:IsShown() then n = n + 1 end end
		return wb.shown(name) and n or 0
	end
	local function blockOf(mob)
		for _, bl in ipairs(O.blocks) do if bl:IsShown() and bl.mob and bl.mob.keys then
			for k in pairs(bl.mob.keys) do if O.mobs[k] == bl.mob and k:find(mob, 1, true) then return bl end end
		end end
	end
	local function target(t) s.target = t; wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3) end
	local function cast(n) wb.fire("UNIT_SPELLCAST_SENT", "player", inst and "" or "Defias Thug", "c" .. n, 589); wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c" .. n, 589); wb.advance(0.3) end
	target(a); cast(1) -- the pull (plates: its GUID is readable now)
	wb.combat(true)
	a.guid = wb.SECRET -- in the fight the game hides it
	target(b); cast(2)
	wb.expect("two mobs, one name: two blocks", shownBlocks(), 2)
	wb.check(blockOf("nameplate2").edges[1]:IsShown() and not blockOf("nameplate1").edges[1]:IsShown(), "the target's block is framed")
	target(a)
	wb.check(blockOf("nameplate1").edges[1]:IsShown(), "back on the first: found by its plate, framed")
	wb.expect("still two", shownBlocks(), 2)
	-- marks and focus
	a.mark = 8; b.mark = wb.SECRET; plates.focus = b
	wb.fire("PLAYER_FOCUS_CHANGED"); wb.advance(0.3)
	wb.check(blockOf("nameplate1").mark:GetText():find("RaidTargetingIcon_8", 1, true), "the raid mark next to its name")
	wb.check(blockOf("nameplate2").focus:IsShown() and not blockOf("nameplate1").focus:IsShown(), "focus next to the focus's name")
	wb.check(blockOf("nameplate2").mob.hasMark, "a hidden mark is kept to be shown, never tested")
	wb.slash("/spirit dots")
	wb.check(wb.printed("kept, known by nameplate"), "the report: known by its nameplate")
	-- a plate token reused: the first mob walks out of range, another one gets nameplate1
	plates.focus = nil; wb.fire("PLAYER_FOCUS_CHANGED")
	target(b); cast(20) -- the second's timer fresh, so the first's runs out first
	plates.nameplate1 = nil
	wb.fire("NAME_PLATE_UNIT_REMOVED", "nameplate1"); wb.advance(0.3)
	wb.expect("its plate gone, its bars run on", shownBlocks(), 2)
	local c = { name = inst and wb.SECRET or "Defias Thug", enemy = true, guid = wb.SECRET }
	plates.nameplate1 = c
	wb.fire("NAME_PLATE_UNIT_ADDED", "nameplate1")
	target(c); cast(3)
	wb.expect("a new mob on the same token: a block of its own", shownBlocks(), 3)
	wb.advance(16)
	wb.expect("the first mob's bars ran out: two left", shownBlocks(), 2)
	-- the second dies; its plate goes
	b.dead = true
	wb.fire("NAME_PLATE_UNIT_REMOVED", "nameplate2"); wb.advance(0.3)
	wb.expect("its plate went with it dead: gone", shownBlocks(), 1)
elseif m == "pull" then
	-- the pull keyed by its GUID only (no plate yet); in the fight the GUID hides and the plate comes:
	-- still one mob while it stays your target (LibBound 93)
	local name = "SpiritboundDotOthers"
	local O = ns.dotWatch.others
	local a = s.target
	local plates = {}
	local G = wb.G
	local base = { UnitExists = G.UnitExists, UnitGUID = G.UnitGUID }
	rawset(G, "UnitExists", function(u) if plates[u] then return true end return base.UnitExists(u) end)
	rawset(G, "UnitGUID", function(u) if plates[u] then return plates[u].guid end return base.UnitGUID(u) end)
	rawset(G, "UnitIsUnit", function(x, y)
		local p, q = plates[x] or wb.unit(x), plates[y] or wb.unit(y)
		return p ~= nil and p == q
	end)
	local function cast(n) wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "c" .. n, 589); wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c" .. n, 589); wb.advance(0.3) end
	cast(1)
	wb.combat(true)
	a.guid = wb.SECRET
	plates.nameplate3 = a
	wb.fire("NAME_PLATE_UNIT_ADDED", "nameplate3"); wb.advance(0.3)
	cast(2)
	local n = 0
	for _, b in ipairs(O.blocks) do if b:IsShown() then n = n + 1 end end
	wb.expect("one mob, one block", wb.shown(name) and n or 0, 1)
	wb.check(O.blocks[1].edges[1]:IsShown(), "and it is framed as your target")
elseif m == "pullflight" then
	-- sent with the GUID readable, landed in the fight with it hidden and the plate there (the game
	-- answers "exists" for the plate with a hidden value): one mob under both keys, framed again
	-- when you come back to it (LibBound 93)
	local O = ns.dotWatch.others
	local a = s.target
	local other = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	local plates = {}
	local G = wb.G
	local base = { UnitExists = G.UnitExists, UnitGUID = G.UnitGUID }
	rawset(G, "UnitExists", function(u) if plates[u] then return wb.SECRET end return base.UnitExists(u) end)
	rawset(G, "UnitGUID", function(u) if plates[u] then return plates[u].guid end return base.UnitGUID(u) end)
	rawset(G, "UnitIsUnit", function(x, y)
		local p, q = plates[x] or wb.unit(x), plates[y] or wb.unit(y)
		return p ~= nil and p == q
	end)
	local function target(t) s.target = t; wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3) end
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "c1", 589)
	wb.combat(true)
	a.guid = wb.SECRET
	plates.nameplate3 = a
	wb.fire("NAME_PLATE_UNIT_ADDED", "nameplate3")
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c1", 589); wb.advance(0.3)
	local mob = O.blocks[1] and O.blocks[1].mob
	wb.check(mob and mob.keys["Creature-0-1-1-1-100-1"], "kept under the GUID it was sent at")
	local plate = false
	for k in pairs(mob and mob.keys or {}) do if k:find("^plate:nameplate3") then plate = true end end
	wb.check(plate, "and under the plate it landed with")
	target(other); target(a)
	local n = 0
	for _, b in ipairs(O.blocks) do if b:IsShown() then n = n + 1 end end
	wb.expect("back on it: still one block", n, 1)
	wb.check(O.blocks[1].edges[1]:IsShown(), "framed as your target again")
elseif m == "platelink" then
	-- DoTted by GUID before it had a plate; a plate then shows it with the GUID still readable: the
	-- mob learns the plate, so it is still followed once the GUID hides (LibBound 93)
	local O = ns.dotWatch.others
	local a = s.target
	local plates = {}
	local G = wb.G
	local base = { UnitExists = G.UnitExists, UnitGUID = G.UnitGUID, UnitIsDead = G.UnitIsDead }
	rawset(G, "UnitExists", function(u) if plates[u] then return true end return base.UnitExists(u) end)
	rawset(G, "UnitGUID", function(u) if plates[u] then return plates[u].guid end return base.UnitGUID(u) end)
	rawset(G, "UnitIsDead", function(u) if plates[u] then return plates[u].dead or false end return base.UnitIsDead(u) end)
	rawset(G, "UnitIsUnit", function(x, y)
		local p, q = plates[x] or wb.unit(x), plates[y] or wb.unit(y)
		return p ~= nil and p == q
	end)
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "c1", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c1", 589); wb.advance(0.3)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.3)
	plates.nameplate4 = a
	wb.fire("NAME_PLATE_UNIT_ADDED", "nameplate4"); wb.advance(0.3)
	a.guid = wb.SECRET
	a.dead = true; wb.advance(0.3)
	local n = 0
	for _, b in ipairs(O.blocks) do if b:IsShown() then n = n + 1 end end
	wb.expect("seen dead on its plate, GUID hidden: gone", n, 0)
elseif m == "hiddenname" then
	-- the game hides where a cast went and a mouseover is another mob: maybe that one got it. The
	-- pulse still counts it on the target; the mobs frame leaves it out (LibBound 93)
	local O = ns.dotWatch.others
	local G = wb.G
	local base = { UnitExists = G.UnitExists, UnitIsUnit = G.UnitIsUnit }
	local hover = true
	rawset(G, "UnitExists", function(u) if u == "mouseover" then return hover end return base.UnitExists(u) end)
	rawset(G, "UnitIsUnit", function(x, y) if x == "mouseover" or y == "mouseover" then return false end return base.UnitIsUnit(x, y) end)
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SENT", "player", wb.SECRET, "c1", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c1", 589); wb.advance(0.3)
	local n = 0
	for _, b in ipairs(O.blocks) do if b:IsShown() then n = n + 1 end end
	wb.expect("not filed under the target in the mobs frame", n, 0)
	wb.check(ns.dotWatch.slots[1].casts["Creature-0-1-1-1-100-1"], "the pulse still counts it on the target")
	-- no record of where it was sent at all (a hidden cast GUID): the same
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", wb.SECRET, 589); wb.advance(0.3)
	n = 0
	for _, b in ipairs(O.blocks) do if b:IsShown() then n = n + 1 end end
	wb.expect("a hidden cast GUID: left out too", n, 0)
	hover = false
	wb.fire("UNIT_SPELLCAST_SENT", "player", wb.SECRET, "c2", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c2", 589); wb.advance(0.3)
	n = 0
	for _, b in ipairs(O.blocks) do if b:IsShown() then n = n + 1 end end
	wb.expect("no other mob under the mouse: the target's", n, 1)
elseif m == "oldmin" then
	-- the mobs frame minimized before 93, Can be minimized off: born shown with the first DoT
	wb.combat(true); wb.advance(0.3)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "c1", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c1", 589); wb.advance(0.5)
	wb.check(wb.shown("SpiritboundDotOthers"), "the mobs frame shows")
	wb.check(not (ns.db.minimized and ns.db.minimized.dotOthersPoint), "the old flag is gone")
elseif m == "minimize" then
	-- "Can be minimized" (LibBound 93): off by default, a right-click does nothing
	local df, of = wb.frame("SpiritboundDots"), nil
	wb.combat(true); wb.advance(0.5)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "c1", 589)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c1", 589)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.5)
	of = wb.frame("SpiritboundDotOthers")
	local function minimized(k) return ns.db.minimized ~= nil and ns.db.minimized[k] == true end
	wb.expect("off by default", ns.db.dotMinimizable, false)
	df:GetScript("OnMouseUp")(df, "RightButton"); of:GetScript("OnMouseUp")(of, "RightButton")
	wb.check(not minimized("dotPoint") and not minimized("dotOthersPoint"), "off: a right-click minimizes neither")
	wb.check(wb.shown("SpiritboundDotOthers"), "the other mobs still show")
	wb.expect("off: the other-mobs frame's clicks go through", of.__clicks, false)
	ns.db.dotMinimizable = true; ns.dotWatch.others.ApplyMinimizable(); wb.advance(0.5)
	wb.expect("on: it takes the right button again", of.__clicks, true)
	of:GetScript("OnMouseUp")(of, "RightButton")
	wb.check(minimized("dotOthersPoint") and not wb.shown("SpiritboundDotOthers"), "on: a right-click minimizes it")
	ns.db.dotMinimizable = false; ns.dotWatch.others.ApplyMinimizable(); wb.advance(0.5)
	wb.check(not minimized("dotOthersPoint") and wb.shown("SpiritboundDotOthers"), "switched off: it comes back")
elseif m == "hex" then
	-- Hex of Weakness is a Troll racial: a rank the game names isn't enough, you must know it
	wb.expect("not a Troll: no Hex of Weakness", keys(), "swp")
	local book = {}
	rawset(wb.G, "C_SpellBook", {
		GetNumSpellBookSkillLines = function() return 1 end,
		GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #book } end,
		GetSpellBookItemInfo = function(i) return { spellID = book[i] } end,
		GetSpellBookItemName = function(i) return s.spells[book[i]] end,
	})
	book[1] = 7654321; s.spells[7654321] = "Hex of Weakness" -- Forever's own ID: found by name
	wb.fire("SPELLS_CHANGED"); wb.advance(0.3)
	wb.expect("a Troll: in the spellbook, shown", keys(), "swp,hex")
	book[1] = nil
	wb.fire("SPELLS_CHANGED"); wb.advance(0.3)
	wb.expect("gone from the spellbook: gone", keys(), "swp")
elseif m == "fit" then
	-- nothing runs out of its box (LibBound 93): long names cut before the seconds and the mark,
	-- the blocks stacked without overlap, the frame as tall as its blocks (six at most)
	local L = dofile(wb.dir .. "/Libs/LibBound/tests/layout.lua")
	s.spells[2944] = "Devouring Plague"
	wb.reload(); wb.advance(1) -- built again, with the helper's measuring stub in place
	ns = wb.ns
	local O = ns.dotWatch.others
	local long = "Defias Overseer of the Lower Foundry Gate, Deadmines Champion"
	local mobs, units = {}, {}
	for i = 1, 8 do
		mobs[i] = { name = i == 1 and long or ("Defias Thug " .. i), enemy = true, guid = "Creature-0-1-1-1-" .. (200 + i) .. "-" .. i }
		units["nameplate" .. i] = mobs[i]
	end
	mobs[1].mark, mobs[2].mark = 8, 4
	units.focus = mobs[1]
	local G = wb.G
	local base = { UnitExists = G.UnitExists, UnitGUID = G.UnitGUID, UnitName = G.UnitName, GetRaidTargetIndex = G.GetRaidTargetIndex }
	rawset(G, "UnitExists", function(u) if units[u] then return true end return base.UnitExists(u) end)
	rawset(G, "UnitGUID", function(u) if units[u] then return units[u].guid end return base.UnitGUID(u) end)
	rawset(G, "UnitName", function(u) if units[u] then return units[u].name end return base.UnitName(u) end)
	rawset(G, "GetRaidTargetIndex", function(u) if units[u] then return units[u].mark end return base.GetRaidTargetIndex(u) end)
	rawset(G, "UnitIsUnit", function(x, y)
		local p, q = units[x] or wb.unit(x), units[y] or wb.unit(y)
		return p ~= nil and p == q
	end)
	wb.combat(true)
	for i = 8, 1, -1 do
		s.target = mobs[i]; wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.1)
		for _, id in ipairs({ 589, 2944 }) do
			wb.fire("UNIT_SPELLCAST_SENT", "player", mobs[i].name, "f" .. i .. id, id)
			wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "f" .. i .. id, id)
		end
		wb.advance(0.1)
	end
	wb.fire("PLAYER_FOCUS_CHANGED"); wb.advance(0.3)
	local of = wb.frame("SpiritboundDotOthers")
	local shown, cut = {}, {}
	for _, b in ipairs(O.blocks) do
		if b:IsShown() then
			shown[#shown + 1] = b; cut[b.name] = true
			for _, r in ipairs(b.rows) do cut[r.label] = true end
		end
	end
	wb.expect("eight mobs: six blocks", #shown, 6)
	local last = shown[#shown]
	wb.check(last.mob == O.targetMob, "your target among them, though it came last")
	local _, _, _, low = L.Rect(last, of)
	wb.expect("the frame ends at its last block", -low, of:GetHeight())
	local tb
	for _, b in ipairs(shown) do if b.mob == O.targetMob then tb = b end end
	wb.check(tb.focus:IsShown() and tb.mark:GetText():find("_8", 1, true), "the target: a mark and focus")
	wb.check(L.NaturalWidth(tb.name) > tb:GetWidth(), "its name is longer than the block")
	local probs = L.Problems(of, { frames = shown, truncates = cut })
	wb.check(#probs == 0, "the mobs frame: everything inside its block" .. (#probs > 0 and (": " .. table.concat(probs, "; ")) or ""))
	local nl, nr = L.Rect(tb.name, of)
	local ml = L.Rect(tb.mark, of)
	local fl = L.Rect(tb.focus, of)
	wb.check(nr <= ml and ml < fl, "name, then mark, then focus, left to right")
	wb.check(tb.name.__wrap == false, "a long name is cut, not wrapped")
	for _, r in ipairs(tb.rows) do
		if r:IsShown() then
			local _, lr = L.Rect(r.label, of)
			local tl = L.Rect(r.time, of)
			wb.check(lr <= tl, "a DoT's name stops before its seconds")
		end
	end
	-- the DoT bars: a long spell name stops before the seconds
	local df = wb.frame(name)
	local swp = ns.DotSlots()[1]
	swp.text:SetText("Shadow Word: Pain of the Endless Foundry, Rank 12")
	local dcut = {}
	for _, sl in ipairs(ns.DotSlots()) do dcut[sl.text] = true end
	local dp = L.Problems(df, { truncates = dcut })
	wb.check(#dp == 0, "the DoT bars: everything inside" .. (#dp > 0 and (": " .. table.concat(dp, "; ")) or ""))
	if swp.timeText then
		swp.timeText:SetText("12")
		local _, tr = L.Rect(swp.text, df)
		local sl = L.Rect(swp.timeText, df)
		wb.check(tr <= sl, "the bar's name stops before its seconds")
	end
	wb.check(swp.text.__wrap == false, "the bar's name is cut, not wrapped")
elseif m == "page" then
	-- the DoTs page (LibBound 93): the switches two to a row, none for a debuff you don't know, and it fits
	s.spells[2944] = "Devouring Plague"; s.spells[15286] = "Vampiric Embrace"
	wb.fire("SPELLS_CHANGED"); wb.advance(0.3)
	wb.slash("/spirit"); wb.advance(0.3)
	local page
	for _, p in ipairs(ns.optionsState.pages) do if p.title == "DoTs" then page = p.frame end end
	page:Hide(); page:Show()
	local at, shownKeys = {}, {}
	for _, r in ipairs(ns.dotWatch.optionRows) do
		if r.row:IsShown() then
			local _, _, _, x, y = r.row:GetPoint(1)
			at[r.slot.key] = { x, y }; shownKeys[#shownKeys + 1] = r.slot.key
		end
	end
	wb.expect("a switch for each debuff you know", table.concat(shownKeys, ","), "swp,plague,embrace")
	wb.check(at.swp[1] == 0 and at.plague[1] > 0 and at.plague[2] == at.swp[2], "two to a row")
	wb.check(at.embrace[1] == 0 and at.embrace[2] < at.swp[2], "the third starts the next row")
	wb.check(-page.y <= 494, "the page fits: " .. -page.y .. " of 494 px")
end

--@moods: self group groupbuffed far dead shadowoff nothing bind combat combatoff combatnofire combatall combatorder combatnone unreadable low shadowform
-- the buff key (LibBound): each press casts the next thing needed: the top card's spell (your own
-- buffs), else a group buff on the next party member in range who is missing it
local T = dofile(wb.dir .. "/tests/_priest.lua")
local m = wb.mood
local ALL = { 1243, 588, 14752, 976 } -- Fortitude, Inner Fire, Divine Spirit, Shadow Protection (off by default)
T.priest(m == "low" and { 1243, 1244, 1245, 2791, 10937, 10938, 588 } or m == "combatnofire" and { 1243 }
	or (m == "combatall" or m == "combatorder" or m == "shadowform") and ALL
	or { 1243, 588 }) -- Fortitude (all ranks for "low"), Inner Fire (not yet for "combatnofire")
local s = wb.state
local function aura(name) return { name = name, spellId = 1, duration = 1800, expirationTime = 9999999, sourceUnit = "player" } end
if m == "combatnofire" then s.auras.player = { aura("Power Word: Fortitude") }
elseif m == "combatall" or m == "shadowform" then s.auras.player = { aura("Power Word: Fortitude"), aura("Inner Fire"), aura("Divine Spirit") }
elseif m == "combatorder" then s.auras.player = { aura("Power Word: Fortitude"), aura("Inner Fire") } -- no Divine Spirit
elseif m ~= "self" then s.auras.player = { aura("Power Word: Fortitude"), aura("Inner Fire") } end
wb.login()
local G = wb.G
local bound = {}
G.SetOverrideBindingClick = function(owner, prio, key, button) bound[key] = button end
G.ClearOverrideBindings = function() bound = {} end
G.UnitCanAssist = function(_, unit) return wb.unit(unit) ~= nil end -- not in the stub
if m ~= "self" and m ~= "nothing" and m ~= "bind" then
	local p = { unit = "party1", name = "Friend", classFile = "WARRIOR" }
	if m == "far" then p.far = true end
	if m == "low" then p.level = 22 end -- rank 6 (level 60) can't go on a level 22: rank 3 (level 24) can
	if m == "dead" then p.dead = true end
	local members = { p }
	if m == "unreadable" then members[2] = { unit = "party2", name = "Other", classFile = "MAGE" } end
	wb.join(members)
	if m == "unreadable" then s.auras.party1 = { { name = nil, spellId = 1 } } end -- names hidden from addons
	if m == "groupbuffed" then s.auras.party1 = { aura("Prayer of Fortitude") } end
	if m == "shadowoff" then
		s.auras.party1 = { aura("Power Word: Fortitude") } -- has Fortitude; Shadow Protection is off by default
		s.known[976] = nil -- Shadow Protection learned
	end
end
wb.advance(7) -- the cards look every few seconds
local key = wb.frame("SpiritboundBuffKey")
wb.check(key ~= nil, "the buff key button exists")
local macro = key and key:GetAttribute("macrotext") or ""

if m == "self" then
	wb.expect("your own missing buff first (the top card)", macro, "/cast [nocombat,@player] Power Word: Fortitude")
elseif m == "group" then
	wb.expect("then the party member missing a group buff", macro, "/cast [nocombat,@party1] Power Word: Fortitude")
elseif m == "groupbuffed" or m == "far" or m == "dead" or m == "shadowoff" or m == "nothing" then
	wb.expect("nothing to cast (" .. m .. ")", macro, "")
	key:GetScript("PostClick")(key, "LeftButton", false)
	wb.check(wb.printed("nothing to buff"), "a press says there's nothing to do")
elseif m == "bind" then
	wb.ns.db.buffKey = "F"
	wb.ns.BindBuffKey()
	wb.expect("the key clicks the button", bound.F, "SpiritboundBuffKey")
	wb.ns.db.buffKey = nil
	wb.ns.BindBuffKey()
	wb.expect("and is let go when cleared", bound.F, nil)
elseif m == "combat" then
	wb.join({ { unit = "party1", name = "Friend", classFile = "WARRIOR" } })
	wb.combat(true)
	wb.advance(2)
	-- in combat: your own buffs on you, one per press; both are up, so the one that only goes on you first
	wb.expect("in combat the key casts your buffs in turn", key:GetAttribute("macrotext"),
		"/castsequence [@player] reset=combat Inner Fire, Power Word: Fortitude")
	wb.expect("as a macro", key:GetAttribute("type"), "macro")
	wb.combat(false)
	wb.advance(1)
	wb.expect("after the fight it is the group's buff again", key:GetAttribute("macrotext"), macro)
	wb.expect("as a macro still", key:GetAttribute("type"), "macro")
elseif m == "combatoff" or m == "combatnofire" then
	-- no Inner Fire to cast (its card off, or not learned): the other buff alone, as a plain cast
	if m == "combatoff" then wb.ns.db.innerFire = false end
	wb.advance(1)
	wb.combat(true)
	wb.advance(2)
	wb.expect("one buff: a plain cast on you", key:GetAttribute("macrotext"), "/cast [@player] Power Word: Fortitude")
	wb.expect("as a macro", key:GetAttribute("type"), "macro")
	wb.combat(false)
	wb.advance(1)
	wb.expect("after the fight it is the group's buff again", key:GetAttribute("macrotext"), macro)
elseif m == "combatall" or m == "combatorder" then
	wb.combat(true)
	wb.advance(2)
	if m == "combatall" then
		-- all up: Inner Fire (only ever on you) first, then the cards' order; Shadow Protection is off
		wb.expect("every buff that is turned on, on you", key:GetAttribute("macrotext"),
			"/castsequence [@player] reset=combat Inner Fire, Power Word: Fortitude, Divine Spirit")
	else
		wb.expect("the buff that was missing before the fight comes first", key:GetAttribute("macrotext"),
			"/castsequence [@player] reset=combat Divine Spirit, Inner Fire, Power Word: Fortitude")
	end
	wb.check(not key:GetAttribute("macrotext"):find("nocombat", 1, true), "nothing in it waits for the fight to end")
	-- Shadowform lets you cast these on Forever: no form condition, so the key works in the form too
	wb.check(not key:GetAttribute("macrotext"):find("form", 1, true), "and it works in Shadowform (no form condition)")
elseif m == "shadowform" then
	-- pressed for real, in Shadowform and in combat: the buffs land and the form stays, one per press.
	-- With a [noform] condition (LibBound 97 before the owner tried it) not one of these would be cast
	wb.form(1)
	wb.advance(1)
	wb.combat(true)
	wb.advance(1)
	wb.expect("in the form", G.GetShapeshiftForm(), 1)
	wb.expect("1st press", wb.press(key), "Inner Fire")
	wb.advance(2)
	s.refuse["Power Word: Fortitude"] = true -- no mana
	wb.expect("a press the game refuses casts nothing", wb.press(key), nil)
	s.refuse["Power Word: Fortitude"] = nil
	wb.expect("2nd press: the refused one is not skipped", wb.press(key), "Power Word: Fortitude")
	wb.advance(2)
	wb.expect("3rd press", wb.press(key), "Divine Spirit")
	wb.advance(2)
	wb.expect("then from the start", wb.press(key), "Inner Fire")
	for _, c in ipairs(wb.casts) do wb.expect(c.spell .. " goes on you", c.unit, "player") end
	wb.expect("still in Shadowform", G.GetShapeshiftForm(), 1)
	wb.combat(false)
	wb.advance(1)
	wb.combat(true)
	wb.expect("the next fight starts at the first again", wb.press(key), "Inner Fire")
elseif m == "combatnone" then
	for _, k in ipairs({ "fortitude", "innerFire", "divineSpirit", "shadowProtection" }) do wb.ns.db[k] = false end
	wb.advance(1)
	wb.combat(true)
	wb.advance(2)
	wb.check(key:GetAttribute("type") ~= "macro", "every buff turned off: the key casts nothing in combat")
	wb.combat(false)
	wb.advance(1)
	wb.expect("it works again after the fight", key:GetAttribute("type"), "macro")
elseif m == "low" then
	wb.expect("a lower rank, cast by its spell ID", key:GetAttribute("type"), "spell")
	wb.expect("the best rank a level 22 can take", key:GetAttribute("spell"), 1245)
	wb.expect("on them", key:GetAttribute("unit"), "party1")
	key:GetScript("PostClick")(key, "LeftButton", false)
	wb.check(not wb.printed("nothing to buff"), "a press is not 'nothing to buff'")
elseif m == "unreadable" then
	wb.expect("a member whose buffs can't be read is skipped", macro, "/cast [nocombat,@party2] Power Word: Fortitude")
end

-- Self-buff cards (LibBound buff timers): Power Word: Fortitude, Inner Fire, Divine Spirit (trained at 30 on Forever)
-- and Shadow Protection (off by default). The group version on you (Prayer of ...) counts. Click
-- a card to cast (out of combat). Nothing shows while the spell isn't learned, or (with a card's
-- "Only in a group" on) while you're in no party or raid.
-- In combat the buff key casts the ones turned on, on you, one per press (LibBound 97).
local _, ns = ...
if ns.disabled then return end
local D = ns.DATA

local function Name(list) local id = ns.BestRank(list) return id and ns.SpellName(id) end
local function BuffName(list, english) return ns.SpellName(list[1]) or english end

local BUFFS = {
	{ key = "fortitude", frame = "SpiritboundFortitudeFrame", label = "Power Word: Fortitude", short = "Fortitude", icon = 135987,
		list = D.fortitude, group = D.prayerFortitude, groupName = "Prayer of Fortitude",
		levels = D.levels.fortitude, groupLevels = D.levels.prayerFortitude, duration = 3600, -- 1 hour on Forever
		candles = { D.holyCandle, D.sacredCandle } }, -- per rank of the Prayer
	{ key = "innerFire", frame = "SpiritboundInnerFireFrame", label = "Inner Fire", icon = 135926, list = D.innerFire,
		duration = 600 }, -- 10 minutes, until the buff has been seen once (then its own duration)
	{ key = "divineSpirit", frame = "SpiritboundDivineSpiritFrame", label = "Divine Spirit", short = "Spirit", icon = 135898,
		list = D.divineSpirit, group = D.prayerSpirit, groupName = "Prayer of Spirit", candles = { D.sacredCandle },
		levels = D.levels.divineSpirit, groupLevels = D.levels.prayerSpirit, duration = 3600 },
	{ key = "shadowProtection", frame = "SpiritboundShadowProtectionFrame", label = "Shadow Protection", short = "Shadow Protection", icon = 136121,
		list = D.shadowProtection, group = D.prayerShadow, groupName = "Prayer of Shadow Protection",
		candles = { D.sacredCandle }, levels = D.levels.shadowProtection, groupLevels = D.levels.prayerShadow, duration = 600 },
}
ns.BUFFS = BUFFS

-- in a party or raid. An answer that can't be read counts as in one: the card then shows, as before
local function InGroup()
	local ok, g = pcall(IsInGroup)
	if not ok or ns.IsSecret(g) then return true end
	return g and true or false
end
-- <key>Group ("Only in a group" on the Buffs page): no card, warning or buff-key cast for it alone
local function Wanted(key) return not ns.db[key .. "Group"] or InGroup() end

-- joining or leaving a group: the cards with "Only in a group" come or go at once
local roster = CreateFrame("Frame")
pcall(roster.RegisterEvent, roster, "GROUP_ROSTER_UPDATE")
roster:SetScript("OnEvent", function() if ns.UpdateBuffTimers then ns.UpdateBuffTimers() end end)

for _, b in ipairs(BUFFS) do
	ns.MakeBuffTimer({
		key = b.key, point = b.key .. "Point", frameName = b.frame,
		label = b.label, icon = b.icon,
		names = function()
			local n = { BuffName(b.list, b.label) }
			if b.group then n[#n + 1] = BuffName(b.group, b.groupName) end
			return n
		end,
		active = function() return ns.BestRank(b.list) ~= nil and Wanted(b.key) end,
		cast = function() return Name(b.list) end,
		explain = ns.Help[b.key],
		goneText = "Missing: click to cast",
		-- In a fight the game hides your buffs, and the buff key casts these on you (LibBound 97). A
		-- cast then tells the card the buff is up; after the fight the real buffs are read again.
		-- Inner Fire only goes on you, so any cast of it counts (castIDs). The others can go on someone
		-- else: a cast of one counts only right after a press of the buff key in combat (keyIDs).
		castIDs = not b.group and b.list or nil, keyIDs = b.group and b.list or nil, duration = b.duration,
	})
end

-- In combat the buff key casts these on you (LibBound 97), in Shadowform too: on Forever the form
-- lets you cast them and stays on (tried in game, 2026-12-31), so there is no form condition.

local function Count(id)
	local ok, n = pcall(C_Item.GetItemCount, id)
	return (ok and not ns.IsSecret(n) and n) or 0
end

-- the buff key (LibBound) also gives these to the group, on the next member in range missing them
-- (only the ones turned on: Shadow Protection is off until you want it); the Prayer when enough of
-- one group need it and its candle (for the best rank known) is in the bags
for _, b in ipairs(BUFFS) do
	if b.group then
		-- slot: shared with other priests (Spiritbound, Buffy, Priestly): who buffs the group
		ns.groupBuffs[#ns.groupBuffs + 1] = { list = b.list, short = b.short, icon = b.icon, levels = b.levels, slot = b.list[1],
			names = function() return { BuffName(b.list, b.label), BuffName(b.group, b.groupName) } end,
			enabled = function() return ns.db[b.key] ~= false end,
			prayer = function()
				local id, rank = ns.BestRank(b.group)
				local candle = id and b.candles[rank]
				if not (candle and Count(candle) > 0) then return nil end
				return ns.SpellName(id), b.groupLevels and b.groupLevels[rank]
			end }
	end
end

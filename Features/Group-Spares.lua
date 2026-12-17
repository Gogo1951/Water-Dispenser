local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

--------------------------------------------------------------------------------
-- Constants
--------------------------------------------------------------------------------

--[[
	Payload budget per message: the client's ceiling less 25 bytes of headroom for
	the "<chunk>/<total>|" header this file prepends.
]]
local MESSAGE_MAX_LENGTH = ns.CHAT_MESSAGE_MAX_LENGTH - 25

-- Healthstones are Common quality; the talent row has no single item to read it from.
local HEALTHSTONE_QUALITY = 1

-- Leading pad on each row: two spaces, so the rows read as sitting under the header.
local ROW_INDENT = "  "

-- Coalesces a burst of bag changes into one broadcast.
local BROADCAST_DEBOUNCE = 2

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

--[[
	What each group member last said they would hand over:
	receivedSpares[playerKey] = { Items = { [itemId] = { Count, ShowQuantity } }, Talent }.

	Runtime only. Nothing another player told us is ever written to disk, and the
	table is emptied when we leave a group.
]]
local receivedSpares = {}

-- Partial broadcasts, keyed by sender, until their last chunk arrives.
local incoming = {}

local broadcastTimer

--[[
	The last payload actually sent and the channel it went to. Bags settle far more
	often than the giveaway list changes, so an unchanged list is not repeated;
	anything that needs the group told again regardless clears lastBroadcast first.
]]
local lastBroadcast, lastChannel

--[[
	The last offer composed, held until something that could change it schedules a
	broadcast. The player's own tooltip is built from this, and the game rebuilds a
	hovered unit tooltip about five times a second, so uncached it would walk every
	bag slot on each of those refreshes for an answer that has not moved.
]]
local cachedOffer

-- A roster change that arrived in combat, replayed on PLAYER_REGEN_ENABLED.
local rosterChangedInCombat = false

-- A broadcast combat held back, sent on PLAYER_REGEN_ENABLED.
local broadcastHeldForCombat = false

--------------------------------------------------------------------------------
-- Player Keys
--------------------------------------------------------------------------------

--[[
	One spelling of a player, "Name-Realm", so the tooltip can match what arrived
	over the wire. CHAT_MSG_ADDON already reports its sender that way, with the
	realm normalized: spaces, hyphens and periods stripped. UnitName only returns a
	realm for a foreign one, so the local realm is filled in from
	GetNormalizedRealmName, and any realm is stripped the same way, since that call
	can return nil during a loading screen.
]]
local function UnitKey(unit)
	local name, realm = UnitName(unit)
	if ns.IsSecretValue(name) or ns.IsSecretValue(realm) then
		return nil
	end
	if not name or name == "" then
		return nil
	end
	if not realm or realm == "" then
		realm = GetNormalizedRealmName() or GetRealmName() or ""
	end
	return name .. "-" .. (realm:gsub("[%s%-%.]", ""))
end

--------------------------------------------------------------------------------
-- Building the Offer
--------------------------------------------------------------------------------

--[[
	0, 1 or 2 for a warlock; nil for anyone else and on a client with no such talent.
	Talents grant passive spells, so the highest rank known is the rank taken.
]]
local function HealthstoneTalentRank()
	local _, class = UnitClass("player")
	if class ~= "WARLOCK" or not ns.HEALTHSTONE_TALENT_SPELLS[1] then
		return nil
	end

	local rank = 0
	for index, spellId in ipairs(ns.HEALTHSTONE_TALENT_SPELLS) do
		if ns.IsSpellLearned(spellId) then
			rank = index
		end
	end
	return rank
end

-- Diagnostics reports the rank through this, so its number is the one the group is sent.
ns.HealthstoneTalentRank = HealthstoneTalentRank

--[[
	Item ID to how many of it this player has to give away, for every item on their
	Dispensed Items list.

	The counts are ns.BuildTooltipSnapshot's, already net of each item's reserve and
	already filtered to what this character would actually hand over, so the number
	the group reads is a number they can ask for.

	Empty while Dispense is switched off. Someone not dispensing is not offering, so
	their own tooltip drops the block and the group is told they have nothing.
]]
local function ComposeOffer()
	local offer = { Items = {} }
	if not ns.BuildTooltipSnapshot then
		return offer
	end
	if not (ns.db and ns.db.profile.Dispense) then
		return offer
	end

	for _, entry in ipairs(ns.BuildTooltipSnapshot()) do
		offer.Items[entry.Id] = { Count = entry.Count, ShowQuantity = entry.IncludeQuantity }
	end
	--[[
		The healthstone row's quantity preference travels with the talent rather than
		with a carried stone: a warlock holding none sends no healthstone item, and the
		row still has to know whether to print its 0.
	]]
	offer.Talent = HealthstoneTalentRank()
	if offer.Talent then
		offer.TalentShowQuantity = ns.GetItemIncludeQuantity(ns.db.profile.Items.WarlockHealthstone)
	end

	return offer
end

-- Both readers, the tooltip and the broadcast, take the same table, so the two can never disagree. Neither writes to it.
local function BuildOffer()
	if not cachedOffer then
		cachedOffer = ComposeOffer()
	end
	return cachedOffer
end

local function InvalidateOffer()
	cachedOffer = nil
end

--------------------------------------------------------------------------------
-- Wire Format
--------------------------------------------------------------------------------

--[[
	"<chunk>/<total>|<itemId>:<count>;..", the count being how many they have to give
	away. An item whose quantity is switched off sends a third field,
	"<itemId>:<count>:0", left out otherwise so the common case stays short. A warlock
	also sends "H:<rank>[:0]", their Improved Healthstone rank, which is not an item
	and so cannot collide with an item chunk.

	Chunked because a player with many configured items overruns one message, and a
	silently truncated list is worse than a slow one. A receiver resets its buffer on
	chunk 1, so a broadcast that starts again mid-way simply replaces the old one.
]]
local function EncodeOffer(offer)
	local parts = {}
	for itemId, item in pairs(offer.Items) do
		parts[#parts + 1] = itemId .. ":" .. item.Count .. (item.ShowQuantity and "" or ":0")
	end
	table.sort(parts)
	if offer.Talent then
		table.insert(parts, 1, "H:" .. offer.Talent .. (offer.TalentShowQuantity and "" or ":0"))
	end

	local messages, current = {}, ""
	for _, part in ipairs(parts) do
		local candidate = (current == "") and part or (current .. ";" .. part)
		if #candidate > MESSAGE_MAX_LENGTH then
			messages[#messages + 1] = current
			current = part
		else
			current = candidate
		end
	end
	messages[#messages + 1] = current
	return messages
end

local function DecodeInto(target, payload)
	for chunk in payload:gmatch("[^;]+") do
		local talent, talentShown = chunk:match("^H:(%d):?(%d*)$")
		if talent then
			target.Talent = tonumber(talent)
			target.TalentShowQuantity = talentShown ~= "0"
		else
			local itemId, count, shown = chunk:match("^(%d+):(%d+):?(%d*)$")
			itemId, count = tonumber(itemId), tonumber(count)
			if itemId and count and count > 0 then
				target.Items[itemId] = { Count = count, ShowQuantity = shown ~= "0" }
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Broadcasting
--------------------------------------------------------------------------------

--[[
	Sends the current offer to the group. Silent when ungrouped (there is nobody to
	tell) and whenever the payload would repeat what the group already has. In
	combat, where the client can drop addon traffic, the send waits for combat to
	end, so a stone used or water handed out mid-fight still reaches the group.
]]
local function Broadcast()
	broadcastTimer = nil
	if ns.IsInCombat() then
		broadcastHeldForCombat = true
		return
	end

	local channel = ns.GetGroupChatChannel()
	if not channel then
		return
	end
	if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then
		return
	end

	--[[
		Sharing off sends an empty offer, not silence, so the group drops the stale list.
		ShowInventoryTooltips is the master switch, so it gates this too.
	]]
	local sharing = ns.db and ns.db.profile.ShowInventoryTooltips and ns.db.profile.ShareInventory
	local offer = sharing and BuildOffer() or { Items = {} }
	local messages = EncodeOffer(offer)

	--[[
		A payload identical to the last one tells the group nothing it does not
		already have, and the client throttles addon traffic, so a party of dispensers
		repeating an unchanged list through a dungeon's worth of bag settles delays
		each other's real updates. The empty offer is covered by the same rule: it
		clears everyone's tooltip once and is then just as unchanged as any other.
		The channel is part of the comparison because the same list sent to a party
		and to a raid are two different broadcasts.
	]]
	local payload = table.concat(messages, "\n")
	if payload == lastBroadcast and channel == lastChannel then
		return
	end
	lastBroadcast, lastChannel = payload, channel

	local total = #messages
	for index, chunk in ipairs(messages) do
		C_ChatInfo.SendAddonMessage(ns.ADDON_MESSAGE_PREFIX, index .. "/" .. total .. "|" .. chunk, channel)
	end
end

--[[
	The one place the cached offer is dropped, since every trigger here could change it.
	Ahead of the early-out: a second trigger inside the debounce window still counts.
]]
local function ScheduleBroadcast()
	InvalidateOffer()
	if broadcastTimer then
		return
	end
	broadcastTimer = C_Timer.NewTimer(BROADCAST_DEBOUNCE, Broadcast)
end

--------------------------------------------------------------------------------
-- Receiving
--------------------------------------------------------------------------------

-- Only the group channels a broadcast goes out on; a whisper on the prefix is from someone outside the group.
local GROUP_CHANNELS = {
	PARTY = true,
	RAID = true,
	INSTANCE_CHAT = true,
}

local function OnAddonMessage(_, prefix, message, channel, sender)
	if
		ns.IsSecretValue(prefix)
		or ns.IsSecretValue(message)
		or ns.IsSecretValue(channel)
		or ns.IsSecretValue(sender)
	then
		return
	end
	if prefix ~= ns.ADDON_MESSAGE_PREFIX or not sender or not GROUP_CHANNELS[channel] then
		return
	end

	local index, total, payload = message:match("^(%d+)/(%d+)|(.*)$")
	index, total = tonumber(index), tonumber(total)
	if not index or not total then
		return
	end

	-- Chunk 1 replaces whatever that player last sent, rather than merging into it.
	if index == 1 then
		incoming[sender] = { Items = {} }
	end
	local buffer = incoming[sender]
	if not buffer then
		return
	end

	DecodeInto(buffer, payload)
	if index >= total then
		receivedSpares[sender] = buffer
		incoming[sender] = nil
	end
end

--[[
	Nothing is kept for players we are no longer grouped with.

	The roster is read through real unit tokens rather than by asking the client to
	find a player by a name we spelled ourselves. That keeps the whole feature on
	one assumption, that UnitKey's output matches CHAT_MSG_ADDON's sender spelling,
	which the tooltip lookup already depends on. A self-spelled lookup would add a
	second spelling to get right, and getting it wrong is silent: every member reads
	as ungrouped and their spares are dropped on any roster change, then quietly
	reappear when everyone rebroadcasts.
]]
local function RosterKeys()
	local grouped = {}
	local prefix, count = "party", 4
	if IsInRaid() then
		prefix, count = "raid", 40
	end
	for index = 1, count do
		local key = UnitKey(prefix .. index)
		if key then
			grouped[key] = true
		end
	end
	-- party1..4 leaves the player out, where raid1..40 already includes them.
	local ownKey = UnitKey("player")
	if ownKey then
		grouped[ownKey] = true
	end
	return grouped
end

local function PruneToGroup()
	if not ns.GetGroupChatChannel() then
		wipe(receivedSpares)
		wipe(incoming)
		return
	end

	local grouped = RosterKeys()

	for playerKey in pairs(receivedSpares) do
		if not grouped[playerKey] then
			receivedSpares[playerKey] = nil
		end
	end
	-- Walked separately so a half-received broadcast is dropped even with no completed one beside it.
	for playerKey in pairs(incoming) do
		if not grouped[playerKey] then
			incoming[playerKey] = nil
		end
	end
end

--------------------------------------------------------------------------------
-- Tooltip
--------------------------------------------------------------------------------

local function QualityColor(quality)
	return ns.ITEM_QUALITY_COLORS[quality or 1] or ns.ITEM_QUALITY_COLORS[1]
end

--[[
	The rows for one player, sorted by name. Nil when there is nothing to show, so
	the caller adds no heading to an empty block.
]]
local function BuildRows(offer, isWarlock)
	local rows = {}
	local healthstones = 0

	for itemId, item in pairs(offer.Items) do
		if isWarlock and ns.ITEM_TO_COLLECTION[itemId] == "WarlockHealthstone" then
			-- Folded into the talent row below rather than listed as its own item.
			healthstones = healthstones + item.Count
		else
			local name, _, quality = C_Item.GetItemInfo(itemId)
			if name then
				rows[#rows + 1] = { Name = name, Quality = quality, Amount = item.ShowQuantity and item.Count or nil }
			end
		end
	end

	--[[
		A warlock always gets this row, carrying none included: the talent variant is
		what a raid coordinates on. Named by the talent so the number never reads as a
		stone's rank; skipped for this paint if the name isn't loaded.
	]]
	local talentName = isWarlock and offer.Talent and C_Spell.GetSpellName(ns.HEALTHSTONE_TALENT_SPELLS[1])
	if talentName then
		rows[#rows + 1] = {
			Name = format(L["TOOLTIP_HEALTHSTONE_TALENT"], talentName, offer.Talent, #ns.HEALTHSTONE_TALENT_SPELLS),
			Quality = HEALTHSTONE_QUALITY,
			Amount = offer.TalentShowQuantity and healthstones or nil,
		}
	end
	if #rows == 0 then
		return nil
	end

	table.sort(rows, function(a, b)
		return a.Name < b.Name
	end)
	return rows
end

--[[
	The block for one player, each row its left and right text, or nil when there
	is nothing to show. The house tooltip header: the title gold on the left, the
	Short Name gray on the right. Item names keep their quality color rather than
	the silver other add-ons use for a plain label, because here the label is an
	item. The tooltip and the Inventory Tooltips page's Example both draw from
	this, so the two cannot drift apart.
]]
function ns.BuildOpenTradeTooltipRows(offer, isWarlock)
	local rows = BuildRows(offer, isWarlock)
	if not rows then
		return nil
	end

	local lines = {
		{ GetColor("TITLE") .. L["TOOLTIP_OPEN_TRADE"] .. "|r", GetColor("MUTED") .. L["ADDON_SHORT_NAME"] .. "|r" },
	}
	for _, row in ipairs(rows) do
		-- Quantity switched off keeps the name column and drops the number.
		lines[#lines + 1] = {
			ROW_INDENT .. "|cff" .. QualityColor(row.Quality) .. row.Name .. "|r",
			row.Amount and (GetColor("TEXT") .. row.Amount .. "|r") or "",
		}
	end
	return lines
end

-- The block the player's own tooltip shows, or nil when there is nothing to show.
function ns.BuildOwnOpenTradeRows()
	local _, playerClass = UnitClass("player")
	return ns.BuildOpenTradeTooltipRows(BuildOffer(), playerClass == "WARLOCK")
end

local function AddSpareBlock(tooltip, unit)
	if not (ns.db and ns.db.profile.ShowInventoryTooltips) then
		return
	end
	if ns.IsInCombat() or not UnitIsPlayer(unit) then
		return
	end

	--[[
		Own tooltip is built from local data and shows everywhere, grouped or not:
		it is the only way to see what the add-on is offering on your behalf. Anyone
		else has to be in the group and to have told us something.
	]]
	local offer
	if UnitIsUnit(unit, "player") then
		offer = BuildOffer()
	elseif UnitInParty(unit) or UnitInRaid(unit) then
		offer = receivedSpares[UnitKey(unit)]
	end
	if not offer then
		return
	end

	local _, unitClass = UnitClass(unit)
	local lines = ns.BuildOpenTradeTooltipRows(offer, unitClass == "WARLOCK")
	if not lines then
		return
	end

	tooltip:AddLine(" ")
	for _, line in ipairs(lines) do
		tooltip:AddDoubleLine(line[1], line[2])
	end
	tooltip:Show()
end

--[[
	Two hook paths, one live per client, picked by whether GameTooltip still has the
	OnTooltipSetUnit script. Era and TBC Anniversary do, and their GameTooltip never
	passes through TooltipDataProcessor -- TBC ships that table, but a post-call
	there never fires for GameTooltip. Forever runs the Retail engine, which has no
	OnTooltipSetUnit script at all (hooking it throws and takes the rest of login
	setup down with it) and builds every tooltip through TooltipDataProcessor.

	The post-call fires for every tooltip showing a unit; the script hook only ever
	covered GameTooltip, so the modern path is gated to it to match.
]]
local function OnUnitTooltip(tooltip)
	-- Before GetUnit: in combat on Forever, the unit it returns can be a hidden value.
	if ns.IsInCombat() then
		return
	end
	local _, unit = tooltip:GetUnit()
	if unit and not ns.IsSecretValue(unit) then
		AddSpareBlock(tooltip, unit)
	end
end

-- Records the path taken in ns.unitTooltipPath, which the Diagnostic Tools context report prints.
local function HookTooltip()
	if not GameTooltip:HasScript("OnTooltipSetUnit") then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
			if tooltip == GameTooltip then
				OnUnitTooltip(tooltip)
			end
		end)
		ns.unitTooltipPath = "TooltipDataProcessor"
		return
	end

	GameTooltip:HookScript("OnTooltipSetUnit", OnUnitTooltip)
	ns.unitTooltipPath = "OnTooltipSetUnit"
end

-- Deferred in combat: Forever can hide roster names there, and a prune that can't read them drops real groupmates.
local function OnRosterUpdate()
	if ns.IsInCombat() then
		rosterChangedInCombat = true
		return
	end
	PruneToGroup()
	-- Someone who just joined has heard nothing from us yet, unchanged list or not.
	lastBroadcast = nil
	ScheduleBroadcast()
end

--------------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------------

local function CopyOffer(offer)
	local copy = { Items = {}, Talent = offer.Talent, TalentShowQuantity = offer.TalentShowQuantity }
	for itemId, item in pairs(offer.Items or {}) do
		copy.Items[itemId] = { Count = item.Count, ShowQuantity = item.ShowQuantity }
	end
	return copy
end

--[[
	What the group channel has seen, copied for the Diagnostic Tools Inventory
	Tooltips report. The roster comes from RosterKeys, the walk the prune relies on,
	so a groupmate whose messages arrive under another spelling shows as a sender
	with no roster match. Never builds the offer, which scans the bags; LastBroadcast
	is what the group was actually told.
]]
function ns.GetGroupSparesState()
	local roster = {}
	if ns.GetGroupChatChannel() then
		for key in pairs(RosterKeys()) do
			roster[#roster + 1] = key
		end
	end
	table.sort(roster)
	local received = {}
	for sender, offer in pairs(receivedSpares) do
		received[sender] = CopyOffer(offer)
	end
	local partial = {}
	for sender in pairs(incoming) do
		partial[#partial + 1] = sender
	end
	table.sort(partial)
	return {
		OwnKey = UnitKey("player"),
		Roster = roster,
		Received = received,
		Partial = partial,
		LastBroadcast = lastBroadcast,
		LastChannel = lastChannel,
		BroadcastPending = broadcastTimer ~= nil,
		HeldForCombat = broadcastHeldForCombat,
		RosterChangedInCombat = rosterChangedInCombat,
	}
end

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

function ns.InitGroupSpares()
	if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
		C_ChatInfo.RegisterAddonMessagePrefix(ns.ADDON_MESSAGE_PREFIX)
	end

	HookTooltip()

	ns.RegisterEvent("CHAT_MSG_ADDON", OnAddonMessage)
	-- Bag changes settle into one broadcast; BAG_UPDATE_DELAYED fires once per batch.
	ns.RegisterEvent("BAG_UPDATE_DELAYED", ScheduleBroadcast)
	ns.RegisterEvent("GROUP_ROSTER_UPDATE", OnRosterUpdate)
	ns.RegisterEvent("PLAYER_REGEN_ENABLED", function()
		local held = broadcastHeldForCombat
		broadcastHeldForCombat = false
		if rosterChangedInCombat then
			rosterChangedInCombat = false
			-- Schedules its own broadcast.
			OnRosterUpdate()
		elseif held then
			ScheduleBroadcast()
		end
	end)
	ns.RegisterEvent("PLAYER_ENTERING_WORLD", ScheduleBroadcast)
	-- Also fires on a talent change, which moves a warlock's healthstone rank.
	ns.RegisterEvent("SPELLS_CHANGED", ScheduleBroadcast)
end

--[[
	ns.RefreshGiveaways rebroadcasts through this after a rule changes. A rule can
	change what the list means without changing the list, so the skip is cleared.
]]
function ns.RefreshGroupSpares()
	lastBroadcast = nil
	ScheduleBroadcast()
end

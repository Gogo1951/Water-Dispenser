local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

--------------------------------------------------------------------------------
-- Constants
--------------------------------------------------------------------------------

-- 25 bytes of headroom for the "<chunk>/<total>|" header.
local MESSAGE_MAX_LENGTH = ns.CHAT_MESSAGE_MAX_LENGTH - 25

-- Healthstones are Common quality; the talent row has no single item to read it from.
local HEALTHSTONE_QUALITY = 1

-- Leading pad on each row, matching the other add-ons' tooltip blocks.
local ROW_INDENT = " "

local BROADCAST_DEBOUNCE = 2

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

--[[
	receivedSpares[playerKey] = { Items = { [itemId] = { Count, ShowQuantity } }, Talent }.
	Runtime only: nothing another player sends is ever saved.
]]
local receivedSpares = {}

-- Partial broadcasts, keyed by sender, until their last chunk arrives.
local incoming = {}

local broadcastTimer

-- An unchanged payload is not resent, so anything that must tell the group again clears lastBroadcast first.
local lastBroadcast, lastChannel

-- Unit tooltips rebuild about five times a second; uncached, each would walk every bag slot.
local cachedOffer

local rosterChangedInCombat = false

local broadcastHeldForCombat = false

--------------------------------------------------------------------------------
-- Player Keys
--------------------------------------------------------------------------------

--[[
	Must match CHAT_MSG_ADDON's sender spelling: "Name-Realm", realm stripped of
	spaces, hyphens and periods. UnitName gives no realm for the player's own, and
	GetNormalizedRealmName can be nil during a loading screen.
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

-- Empty with Dispense off: someone not dispensing is not offering, and the group is told so.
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
	-- Travels with the talent: a warlock with no stone sends no healthstone item, yet the row still prints its 0.
	offer.Talent = HealthstoneTalentRank()
	if offer.Talent then
		offer.TalentShowQuantity = ns.GetItemIncludeQuantity(ns.db.profile.Items.WarlockHealthstone)
	end

	return offer
end

-- The tooltip and the broadcast share this table, so neither may write to it.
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
	"<chunk>/<total>|<itemId>:<count>[:0];..", ":0" when quantity is switched off;
	a warlock adds "H:<rank>[:0]". Chunked so a long list is never silently
	truncated; a receiver resets its buffer on chunk 1.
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

-- Held in combat, where the client can drop addon traffic, and sent when it ends.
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

	-- The client throttles addon traffic, so an unchanged list isn't resent; party and raid are different broadcasts.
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
	Walks real unit tokens so UnitKey stays the only spelling of a player. A lookup by
	a self-spelled name that mismatched would silently drop every groupmate's spares.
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

local function AddSpareBlock(tooltip, unit)
	if not (ns.db and ns.db.profile.ShowInventoryTooltips) then
		return
	end
	if ns.IsInCombat() or not UnitIsPlayer(unit) then
		return
	end

	-- Own tooltip shows grouped or not: the only way to see what the add-on offers for you.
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
	local rows = BuildRows(offer, unitClass == "WARLOCK")
	if not rows then
		return
	end

	-- Item names keep their quality color, not the silver other add-ons use for a plain label.
	tooltip:AddLine(" ")
	tooltip:AddLine(ns.BuildTooltipBrandedLine(L["TOOLTIP_OPEN_TRADE"]))
	for _, row in ipairs(rows) do
		tooltip:AddDoubleLine(
			ROW_INDENT .. "|cff" .. QualityColor(row.Quality) .. row.Name .. "|r",
			row.Amount and (GetColor("TEXT") .. row.Amount .. "|r") or ""
		)
	end
	tooltip:Show()
end

--[[
	Pick the path by HasScript, never by TooltipDataProcessor's presence: TBC ships it,
	but GameTooltip never passes through it. On Forever, hooking OnTooltipSetUnit
	throws and kills the rest of login. The post-call is gated to GameTooltip to match.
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
	For the Inventory Tooltips report. The roster comes from RosterKeys, so a spelling
	mismatch shows as a sender with no roster match. Never builds the offer (a bag scan).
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

-- A rule can change what the list means without changing the list, so the skip is cleared.
function ns.RefreshGroupSpares()
	lastBroadcast = nil
	ScheduleBroadcast()
end

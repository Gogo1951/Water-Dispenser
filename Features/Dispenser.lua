local _, ns = ...

local L = ns.L

--------------------------------------------------------------------------------
-- Constants
--------------------------------------------------------------------------------

local ICON_COORDS = ns.ICON_COORDS

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

-- Latches the "nothing configured for your class" hint to once per session.
local noneActiveWarned = false

-- What we were offering the moment the player last accepted, keyed by config key.
local acceptedOffer = nil

--[[
	conjureWatch[itemId][bag:slot] = count. Up here because FillTrade reads it too:
	a shaping split makes a slot appear, which the watch would misread as a cast.
]]
local conjureWatch = {}

--[[
	placedThisTrade[itemId][bag:slot] = count. The trade API lags a placement by a
	round trip and the slot lock fires a bag update first, so without this a pass
	hands over a second stack. A recorded slot no longer locked has left the window.
]]
local placedThisTrade = {}

-- Whether this trade has had its one lockbox pass (see OfferLockbox).
local lockboxDone = false

--------------------------------------------------------------------------------
-- Combat Notices
--------------------------------------------------------------------------------

--[[
	Without this the add-on looks broken rather than blocked. Abandoned, never
	queued: a trade window doesn't survive a fight.
]]
local function PrintCombatBlocked()
	if ns.db and ns.db.profile.CombatNotifications then
		ns:PrintMessage(L["CHAT_COMBAT_BLOCKED"])
	end
end

--------------------------------------------------------------------------------
-- Dispense Toggle
--------------------------------------------------------------------------------

--[[
	The only writer of Dispense: the Dispense panel, the Features switch, the
	mini-map Toggle row and Left-Click all route here, so none forgets a step.
]]
function ns.SetDispense(value)
	if not ns.db then
		return
	end
	value = value and true or false
	ns.db.profile.Dispense = value
	ns.RefreshGiveaways()
	-- The conjure buttons hide with Dispense, so nothing acts from behind a switch that is off.
	ns.RefreshConjureButtons()
	ns.RefreshSettings()
end

--------------------------------------------------------------------------------
-- Trade Filling
--------------------------------------------------------------------------------

function ns.ClearTrade()
	if ns.IsInCombat() then
		PrintCombatBlocked()
		return
	end
	if not ns.State.Trade.Active then
		ns:PrintMessage(L["CHAT_NO_TRADE"])
		return
	end

	for i = 1, MAX_TRADABLE_ITEMS do
		ClearCursor()
		ClickTradeButton(i)
	end
	ClearCursor()
	ns.ResetTradeStatus(L["TRADE_STATUS_CLEARED"])
	ns.RefreshTradeStatus()
	-- Cleared slots stay locked until acknowledged; unrecorded, they read as in flight and the next pass waits.
	wipe(placedThisTrade)
end

local function CountForScope(itemConfig, scope, class)
	return (itemConfig[scope] and itemConfig[scope][class]) or 0
end

local function PickScope()
	local trade = ns.State.Trade
	if trade.Party then
		return IsInRaid() and "Raid" or "Group"
	end
	return "Solo"
end

--[[
	Items in the player's trade slots by config key, and trade slots per item ID:
	the slot tally tells a locked bag slot in the window from one still mid-move.
]]
local function CountOffered()
	local items, slotsByItem = {}, {}
	if not (GetTradePlayerItemLink and GetTradePlayerItemInfo) then
		return items, slotsByItem
	end
	if not (ns.db and ns.db.profile.Items) then
		return items, slotsByItem
	end
	for slot = 1, MAX_TRADABLE_ITEMS do
		local link = GetTradePlayerItemLink(slot)
		local _, _, slotCount = GetTradePlayerItemInfo(slot)
		if link and slotCount and slotCount > 0 then
			local itemId = tonumber(link:match("item:(%d+)"))
			if itemId then
				slotsByItem[itemId] = (slotsByItem[itemId] or 0) + 1
				local key = ns.GetItemConfigKey(itemId)
				if key ~= nil then
					items[key] = (items[key] or 0) + slotCount
				end
			end
		end
	end
	return items, slotsByItem
end

--[[
	CountOffered's two shapes from placedThisTrade, pruning slots that left the
	window. FillTrade takes the larger per key: the API misses an unacknowledged
	placement, this misses a hand-dragged stack, so each is a lower bound.
]]
local function PendingOffer()
	local items, slotsByItem = {}, {}
	for itemId, slots in pairs(placedThisTrade) do
		for key, count in pairs(slots) do
			local bag, slot = key:match("^(%-?%d+):(%d+)$")
			local info = bag and C_Container.GetContainerItemInfo(tonumber(bag), tonumber(slot))
			if info and info.isLocked and info.itemID == itemId then
				slotsByItem[itemId] = (slotsByItem[itemId] or 0) + 1
				local configKey = ns.GetItemConfigKey(itemId)
				if configKey ~= nil then
					items[configKey] = (items[configKey] or 0) + count
				end
			else
				slots[key] = nil
			end
		end
		if next(slots) == nil then
			placedThisTrade[itemId] = nil
		end
	end
	return items, slotsByItem
end

local function PickupWhole(bag, slot)
	C_Container.PickupContainerItem(bag, slot)
end

--[[
	Returns placed, full; only `full` (no trade slot open) ends the pass. Checked
	before lifting, since nothing comes back out of a trade slot: lifting a locked
	slot is a silent no-op that must not count as placed, a changed count means a
	fresh pass is on its way, and an empty cursor after pickup proves nothing lifted.
]]
local function PlaceStack(bag, slot, expectedCount, tradePos)
	local info = C_Container.GetContainerItemInfo(bag, slot)
	local reason
	if not info then
		reason = "empty"
	elseif info.isLocked then
		reason = "locked"
	elseif expectedCount and (info.stackCount or 0) ~= expectedCount then
		reason = "count=" .. tostring(info.stackCount or 0) .. "/" .. expectedCount
	end

	if not reason then
		ClearCursor()
		PickupWhole(bag, slot)
		if not CursorHasItem() then
			reason = "cursor"
		end
	end

	if reason then
		if ns.diagnostics and ns.diagnostics.logging then
			ns:LogEventNow("PLACE", bag, slot, "skip=" .. reason)
		end
		return false, false
	end

	tradePos = tradePos or TradeFrame_GetAvailableSlot()
	if not tradePos then
		ClearCursor()
		if ns.diagnostics and ns.diagnostics.logging then
			ns:LogEventNow("PLACE", bag, slot, "skip=full")
		end
		return false, true
	end
	ClickTradeButton(tradePos)

	local placed = placedThisTrade[info.itemID]
	if not placed then
		placed = {}
		placedThisTrade[info.itemID] = placed
	end
	placed[bag .. ":" .. slot] = info.stackCount or 0
	return true, false
end

--------------------------------------------------------------------------------
-- Lockboxes for Rogues
--------------------------------------------------------------------------------

--[[
	A rogue can pick a lockbox in the Will not be traded slot without it changing
	hands. Locked is read off the bag slot's tooltip: no item API reports it, and
	the same item ID reads Locked or not by copy. One pass per trade, so a lockbox
	taken back out stays out and bags with none aren't rescanned every refill.
]]
local LOCKBOX_TRADE_SLOT = TRADE_ENCHANT_SLOT or 7
local LOCKBOX_TOOLTIP_NAME = "WaterDispenserLockboxTooltip"
local lockboxTooltip

local function IsLockedBagItem(bag, slot)
	if not lockboxTooltip then
		lockboxTooltip = CreateFrame("GameTooltip", LOCKBOX_TOOLTIP_NAME, nil, "GameTooltipTemplate")
	end
	lockboxTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
	lockboxTooltip:ClearLines()
	lockboxTooltip:SetBagItem(bag, slot)
	local locked = false
	for index = 2, lockboxTooltip:NumLines() do
		local line = _G[LOCKBOX_TOOLTIP_NAME .. "TextLeft" .. index]
		if line and line:GetText() == LOCKED then
			locked = true
			break
		end
	end
	lockboxTooltip:Hide()
	return locked
end

local function OfferLockbox()
	local trade, db = ns.State.Trade, ns.db.profile
	if lockboxDone or trade.Class ~= "ROGUE" or not (db.Dispense and db.LockboxForRogues) then
		return
	end
	if GetTradePlayerItemLink(LOCKBOX_TRADE_SLOT) then
		lockboxDone = true
		return
	end
	for bag = 0, ns.LAST_BAG_INDEX do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			if info and not info.isLocked and IsLockedBagItem(bag, slot) then
				-- A lift that did not take is left for the next pass to try again.
				lockboxDone = PlaceStack(bag, slot, info.stackCount, LOCKBOX_TRADE_SLOT)
				return
			end
		end
	end
	lockboxDone = true
end

local function ReportMissing(configId, inventoryItem, count)
	local icon = (inventoryItem and inventoryItem.Icon) or ns.GetItemConfigIcon(configId)
	local name = (inventoryItem and inventoryItem.Name) or ns.GetItemConfigName(configId) or "?"
	local iconTag = icon and ("|T" .. icon .. ICON_COORDS .. "|t ") or ""
	ns:PrintMessage(L["CHAT_MISSING_STACK"], iconTag .. format(L["FORMAT_ITEM_COUNT"], name, count))
end

function ns.FillTrade(forced)
	local trade = ns.State.Trade
	if not trade.Active then
		ns:PrintMessage(L["CHAT_NO_TRADE"])
		return
	end

	if ns.IsInCombat() then
		PrintCombatBlocked()
		return
	end

	--[[
		Something on the cursor is the player's, and every path below reaches for the
		cursor. This fires exactly while they move things mid-trade (a pickup locks a
		slot: a bag update). MissingStack books a re-run on their next drop.
	]]
	if GetCursorInfo() then
		if ns.diagnostics and ns.diagnostics.logging then
			ns:LogEventNow("FILL", "skip=cursor")
		end
		ns.State.MissingStack = true
		return
	end

	local changed = ns.ScanInventory()
	if not changed and not forced then
		return
	end

	ns.State.MissingStack = false
	if forced then
		ns.ClearTrade()
	end
	ns.ResetTradeStatus(nil)
	local holdReasons, shortNotes = trade.HoldReasons, trade.ShortNotes

	local scope = PickScope()

	-- Ahead of the items: it takes a slot of its own, and the cursor is still free.
	OfferLockbox()

	-- A forced fill has just cleared the window; its still-locked slots read as mid-move below.
	local offeredItems, offeredSlots, pendingSlots = {}, {}, {}
	if not forced then
		local pendingItems
		offeredItems, offeredSlots = CountOffered()
		pendingItems, pendingSlots = PendingOffer()
		for key, count in pairs(pendingItems) do
			if count > (offeredItems[key] or 0) then
				offeredItems[key] = count
			end
		end
	end

	local activeForPlayer = 0

	for configId, itemConfig in pairs(ns.db.profile.Items) do
		local isActive = ns.IsItemActiveForPlayer(itemConfig)
		if isActive then
			activeForPlayer = activeForPlayer + 1
		end
		-- Kept out of activeForPlayer on purpose: an item held back by place or partner is still set up for the class.
		local canDistribute = isActive
			and ns.IsItemDistributableNow(itemConfig)
			and ns.IsItemAllowedForPartner(itemConfig, trade.Guild)
		-- Every count here is in individual items, the configured amount included.
		local needed = canDistribute and CountForScope(itemConfig, scope, trade.Class) or 0

		-- The first gate that holds an item back, for the status line when the window stays empty.
		local name = ns.GetItemConfigName(configId) or "?"
		if isActive and not ns.IsItemDistributableNow(itemConfig) then
			holdReasons[configId] = format(L["TRADE_STATUS_INSTANCE_ONLY"], name)
		elseif isActive and not ns.IsItemAllowedForPartner(itemConfig, trade.Guild) then
			holdReasons[configId] = format(L["TRADE_STATUS_GUILD_ONLY"], name)
		elseif canDistribute and needed <= 0 then
			local className = trade.ClassName or "?"
			holdReasons[configId] = format(L["TRADE_STATUS_ZERO"], className, name)
		end
		needed = needed - (offeredItems[configId] or 0)

		-- The window counts against the cap: credit lands only on a completed trade, so a re-fill would give twice.
		local sessionCap = ns.GetItemSessionCap(itemConfig)
		if sessionCap and trade.Partner then
			local budget = sessionCap - ns.GivenThisSession(configId, trade.Partner) - (offeredItems[configId] or 0)
			if budget < needed then
				if budget <= 0 and needed > 0 then
					holdReasons[configId] = format(L["TRADE_STATUS_CAPPED"], ns.TradePartnerName(), name)
				end
				if budget <= 0 and needed > 0 and ns.ClaimSessionCapNotice(configId) then
					--[[
						Not gated on MissingStackWarnings: that ships off, and this is the one line
						explaining an empty window. Latched per item per trade.
					]]
					ns:PrintMessage(format(L["CHAT_PLAYER_CAP_REACHED"], name, ns.TradePartnerName(), sessionCap))
				end
				needed = budget
			end
		end

		if needed > 0 then
			-- Built-in collections are exempt: conjured items report bound but trade.
			local skipBound = ns.COLLECTIONS[configId] == nil

			-- reportInv backs the missing-stack warning.
			local entries, bestOverallId, reportInv

			if ns.COLLECTIONS[configId] then
				-- The partner-level cap is intrinsic here, so FactorLevel governs user-added items only.
				local levelLimit = (trade.Level and trade.Level > 0) and trade.Level or nil
				entries = ns.UsableRankEntries(configId, levelLimit)
				-- The reserve guards only the player's top-tier stash, so it's resolved without the partner-level cap.
				bestOverallId = ns.BestRankItemId(configId, nil)
				reportInv = entries[1] or (bestOverallId and ns.GetInventoryItem(bestOverallId)) or nil
				if #entries == 0 then
					local best = bestOverallId and ns.GetInventoryItem(bestOverallId)
					if best and levelLimit and (best.Level or 0) > levelLimit then
						holdReasons[configId] =
							format(L["TRADE_STATUS_LEVEL"], ns.TradePartnerName(), best.Name or name, best.Level)
					else
						holdReasons[configId] = format(L["TRADE_STATUS_NONE_HELD"], name)
					end
				end
			else
				-- User-added item: one concrete ID, no alternate rank, so FactorLevel skips it outright when the partner is too low.
				local inventoryItem = ns.GetInventoryItem(configId)
				local skip = false
				if itemConfig.FactorLevel and trade.Level and trade.Level > 0 then
					local requiredLevel = inventoryItem and inventoryItem.Level
					if not requiredLevel and type(configId) == "number" then
						local _, _, _, _, itemMinLevel = C_Item.GetItemInfo(configId)
						requiredLevel = itemMinLevel
					end
					if requiredLevel and requiredLevel > trade.Level then
						skip = true
					end
				end
				entries = (inventoryItem and not skip) and { inventoryItem } or {}
				bestOverallId = configId
				reportInv = inventoryItem
				if skip then
					holdReasons[configId] = format(L["TRADE_STATUS_TOO_LOW"], ns.TradePartnerName(), name)
				elseif not inventoryItem then
					holdReasons[configId] = format(L["TRADE_STATUS_NONE_HELD"], name)
				end
			end

			local aborted, inFlight = false, false
			for _, entry in ipairs(entries) do
				if needed <= 0 or aborted then
					break
				end
				-- The reserve guards only the best-overall rank; lower ranks are pure giveaway.
				local keep = (entry.Id == bestOverallId) and ns.GetItemReserve(itemConfig) or 0

				--[[
					A locked slot is in the window or mid-move: never available, or the offered
					ones count twice. Locked slots beyond what the window accounts for are moves
					in flight, so this rank waits for their bag update.
				]]
				local slots = {}
				local onHand, available, locked = 0, 0, 0
				for _, bagEntry in ipairs(entry.Bags) do
					if bagEntry.Locked then
						locked = locked + 1
					elseif (bagEntry.Count or 0) > 0 then
						onHand = onHand + bagEntry.Count
						if not (skipBound and bagEntry.Bound) then
							slots[#slots + 1] = bagEntry
							available = available + bagEntry.Count
						end
					end
				end
				local inWindow = math.max(offeredSlots[entry.Id] or 0, pendingSlots[entry.Id] or 0)
				if locked > inWindow then
					inFlight = true
					break
				end

				-- A bound copy of a user item counts toward the reserve, never toward the offer.
				local giveable = math.min(onHand - keep, available)
				-- Bag and slot break the tie, so the comparator is a strict ordering table.sort can't fault on.
				table.sort(slots, function(a, b)
					if a.Count ~= b.Count then
						return a.Count > b.Count
					end
					if a.Bag ~= b.Bag then
						return a.Bag < b.Bag
					end
					return a.Slot < b.Slot
				end)

				--[[
					Whole slots only when they don't fragment the offer: a full stack, or
					exactly what's owed. `Full` is true while the stack size is uncached, so a
					cold cache still places.
				]]
				local spent = {}
				for index, bagEntry in ipairs(slots) do
					local want = math.min(needed, giveable)
					if want <= 0 then
						break
					end
					local count = bagEntry.Count
					if count <= want and (count == want or bagEntry.Full) then
						local placed, full = PlaceStack(bagEntry.Bag, bagEntry.Slot, count)
						if full then
							aborted = true
							break
						end
						spent[index] = true
						if placed then
							needed = needed - count
							giveable = giveable - count
						end
					end
				end

				-- Never shape while a conjure is watched: PlaceConjured would hand the shaped slot over as a cast.
				local want = math.min(needed, giveable)
				if entry.StackSize and entry.StackSize > 0 and want > entry.StackSize then
					want = entry.StackSize
				end
				local settling = ns.IsShapeSettling(configId)
				if want > 0 and not aborted and settling then
					inFlight = true
					if ns.diagnostics and ns.diagnostics.logging then
						ns:LogEventNow("SHAPE", configId, "want=" .. want, "settling")
					end
				elseif want > 0 and not aborted and next(conjureWatch) == nil then
					local loose = {}
					for index, bagEntry in ipairs(slots) do
						if not spent[index] then
							loose[#loose + 1] = bagEntry
						end
					end
					local moved, waiting = ns.ShapeStack(configId, loose, want)
					if moved then
						ns.MarkShapeSettling(configId)
					end
					if moved or waiting then
						inFlight = true
					else
						-- Can't shape: hand over what fits as it is. Several slots is worse than one, but better than none.
						for _, bagEntry in ipairs(loose) do
							local room = math.min(needed, giveable)
							if room <= 0 then
								break
							end
							local count = bagEntry.Count
							if count <= room then
								local placed, full = PlaceStack(bagEntry.Bag, bagEntry.Slot, count)
								if full then
									aborted = true
									break
								end
								if placed then
									needed = needed - count
									giveable = giveable - count
								end
							end
						end
					end
				end
			end

			if needed > 0 then
				-- Always flag so OnBagUpdate retries after a restock, or after a portion settles.
				ns.State.MissingStack = true
				if not inFlight and #entries > 0 then
					local shortKey = ns.GetItemReserve(itemConfig) > 0 and "TRADE_STATUS_SHORT_RESERVE"
						or "TRADE_STATUS_SHORT"
					shortNotes[configId] = format(L[shortKey], needed, name)
					holdReasons[configId] = holdReasons[configId] or shortNotes[configId]
				end
				-- A move in flight isn't a shortfall: a warning now would be contradicted next pass.
				if ns.db.profile.MissingStackWarnings and not inFlight then
					ReportMissing(configId, reportInv, needed)
				end
			end
		end
	end

	if forced and activeForPlayer == 0 and ns.db.profile.MissingStackWarnings and not noneActiveWarned then
		noneActiveWarned = true
		ns:PrintMessage(format(L["CHAT_NONE_ACTIVE_FOR_CLASS"], (UnitClass("player"))))
	end

	ns.RefreshTradeStatus()
end

--------------------------------------------------------------------------------
-- Conjure During a Trade
--------------------------------------------------------------------------------

--[[
	The conjured slot bypasses the reserve, the session cap and the per-class
	counts: casting into an open trade is the player saying to hand it over.
]]

local function WatchConjure(spellId)
	local itemIds = ns.SPELL_TO_ITEMS[spellId]
	if not itemIds then
		return
	end

	for _, itemId in ipairs(itemIds) do
		conjureWatch[itemId] = {}
	end
	for bag = BACKPACK_CONTAINER, ns.LAST_BAG_INDEX do
		local slots = C_Container.GetContainerNumSlots(bag) or 0
		for slot = 1, slots do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			local watched = info and conjureWatch[info.itemID]
			if watched then
				watched[bag .. ":" .. slot] = info.stackCount or 0
			end
		end
	end
end

local function PlaceConjured()
	for bag = BACKPACK_CONTAINER, ns.LAST_BAG_INDEX do
		local slots = C_Container.GetContainerNumSlots(bag) or 0
		for slot = 1, slots do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			local watched = info and conjureWatch[info.itemID]
			-- A locked slot is still moving server-side; leaving it be lets the next bag update catch it settled.
			if watched and not info.isLocked then
				local before = watched[bag .. ":" .. slot]
				if not before or (info.stackCount or 0) > before then
					local _, full = PlaceStack(bag, slot)
					if full then
						wipe(conjureWatch)
						return
					end
				end
			end
		end
	end

	wipe(conjureWatch)
end

-- The player's own conjure during a trade arms the watch; the bag update that follows does the placing.
local function OnSpellcastSucceeded(_, _, _, spellId)
	-- Every check before the lookup: in combat on Forever the spell ID can be a hidden value.
	if not ns.State.Trade.Active or ns.IsInCombat() or ns.IsSecretValue(spellId) then
		return
	end
	if not ns.SPELL_TO_COLLECTION[spellId] then
		return
	end
	WatchConjure(spellId)
end

--------------------------------------------------------------------------------
-- Trade Events
--------------------------------------------------------------------------------

-- The status line's note when auto-fill is off for the partner's scope, keyed by the scope's toggle.
local SCOPE_OFF_NOTES = {
	DispenseSolo = "TRADE_STATUS_OFF_STRANGERS",
	DispenseGroup = "TRADE_STATUS_OFF_PARTY",
	DispenseRaid = "TRADE_STATUS_OFF_RAID",
}

--[[
	In an instance the master looter's trades are for boss loot, so the automatic
	fill stands down (Fill and a mid-trade conjure still work). Party or raid, never
	raid-only: the loot window is instance-wide.
]]
local function HoldForMasterLoot()
	if not ns.db.profile.HoldForMasterLoot then
		return false
	end
	local inInstance, instanceType = IsInInstance()
	if not inInstance or not (instanceType == "raid" or instanceType == "party") then
		return false
	end
	return ns.IsPlayerMasterLooter()
end

local function OnTradeShow()
	local trade = ns.State.Trade
	trade.Active = true
	local npcClassName, npcClass = UnitClass("NPC")
	trade.Class = npcClass
	trade.ClassName = npcClassName
	trade.Level = UnitLevel("NPC")
	-- UnitLevel can be nil, -1 or 0 (unknown or loading); player level + 10 keeps the level filter from locking out everything.
	if not trade.Level or trade.Level <= 0 then
		trade.Level = UnitLevel("player") + 10
	end
	trade.Party = UnitInParty("NPC") or UnitInRaid("NPC")
	-- Read here with the unit still around, like Class and Level above it.
	trade.Guild = UnitIsInMyGuild("NPC") and true or false
	trade.Partner = ns.TradePartnerKey()
	ns.ResetShaping()
	wipe(placedThisTrade)
	lockboxDone = false
	ns.ResetSessionCapNotices()
	-- OnBagUpdate fills on this flag, so a leftover would fill this trade past a declined auto-fill.
	ns.State.MissingStack = false

	-- Dispense off still shows the panel, since Fill is then the manual path.
	if ns.TradeUI and ns.HasItemsForPlayer() then
		ns.TradeUI:Attach(TradeFrame)
	end
	ns.ClearInventory()

	local dispenseKey = "DispenseSolo"
	if trade.Party then
		dispenseKey = IsInRaid() and "DispenseRaid" or "DispenseGroup"
	end

	ns.ResetTradeStatus(nil)
	if not ns.db.profile.Dispense then
		ns.ResetTradeStatus(L["TRADE_STATUS_DISPENSE_OFF"])
	elseif not ns.db.profile[dispenseKey] then
		ns.ResetTradeStatus(L[SCOPE_OFF_NOTES[dispenseKey]])
	elseif HoldForMasterLoot() then
		ns.ResetTradeStatus(L["TRADE_STATUS_MASTER_LOOT"])
	else
		ns.FillTrade(false)
	end
	ns.RefreshTradeStatus()
end

--[[
	Snapshot on the player's own accept, never both sides: when the partner accepted
	first the trade completes with no (1,1) update, and the partner toggling theirs
	would wipe a good snapshot. A trade failing at the last instant is credited
	anyway; for a cap, erring toward giving less is safe.
]]
local function OnTradeAcceptUpdate(_, playerAccepted)
	if playerAccepted == 1 then
		acceptedOffer = CountOffered()
	else
		acceptedOffer = nil
	end
end

local function OnTradeClosed()
	local trade = ns.State.Trade

	if acceptedOffer and trade.Partner then
		for configKey, count in pairs(acceptedOffer) do
			ns.CreditSession(configKey, trade.Partner, count)
		end
	end
	acceptedOffer = nil

	trade.Active = false
	trade.Class = nil
	trade.ClassName = nil
	trade.Level = nil
	trade.Party = false
	trade.Guild = false
	trade.Partner = nil
	trade.Status = nil
	ns.ResetTradeStatus(nil)
	ns.State.MissingStack = false

	wipe(conjureWatch)
	ns.StopShapeSettling()
	ns.ClearInventory()
	if ns.TradeUI then
		ns.TradeUI:Detach()
	end
end

local function OnBagUpdate()
	if not ns.State.Trade.Active then
		return
	end
	if ns.IsInCombat() then
		-- Nothing can move into the window now, and the conjure is stale by the time combat ends.
		wipe(conjureWatch)
		return
	end

	local placing = next(conjureWatch) ~= nil
	local refilling = ns.State.MissingStack
	if not (placing or refilling) then
		return
	end

	-- The event log excludes BAG_UPDATE as a firehose; log the firings acted on.
	if ns.diagnostics and ns.diagnostics.logging then
		ns:LogEventNow("BAG_UPDATE")
	end

	if placing then
		PlaceConjured()
	end
	if refilling then
		ns.FillTrade(false)
	end
end

local function OnSpellsChanged()
	-- Warms the item cache so the first scan resolves; every collection, since a non-mage can hold mage water.
	for _, collection in pairs(ns.COLLECTIONS) do
		for itemId in pairs(collection.Items) do
			C_Item.GetItemInfo(itemId)
		end
	end
	if ns.db and ns.db.profile.Items then
		for id in pairs(ns.db.profile.Items) do
			local numericId = tonumber(id)
			if numericId then
				C_Item.GetItemInfo(numericId)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------------

-- Copies for the Diagnostic Tools Trade & Fill report, so a report can never change what the fill reads.
function ns.GetFillState()
	local state = ns.GetShapingState()
	state.Placed = {}
	state.ConjureWatch = {}
	for itemId, slots in pairs(placedThisTrade) do
		local slotCount, itemCount = 0, 0
		for _, count in pairs(slots) do
			slotCount = slotCount + 1
			itemCount = itemCount + count
		end
		state.Placed[itemId] = { Slots = slotCount, Items = itemCount }
	end
	for itemId in pairs(conjureWatch) do
		state.ConjureWatch[#state.ConjureWatch + 1] = itemId
	end
	table.sort(state.ConjureWatch)
	return state
end

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

function ns.InitDispenser()
	ns.TradeUI = ns.CreateTradeUI()

	ns.RegisterEvent("TRADE_SHOW", OnTradeShow)
	ns.RegisterEvent("TRADE_CLOSED", OnTradeClosed)
	ns.RegisterEvent("TRADE_ACCEPT_UPDATE", OnTradeAcceptUpdate)
	-- The status line reads the window itself, and a placement only shows there once the server acknowledges it.
	ns.RegisterEvent("TRADE_PLAYER_ITEM_CHANGED", ns.RefreshTradeStatus)
	ns.RegisterEvent("BAG_UPDATE", OnBagUpdate)
	-- Fires on login and any spellbook change. Not LEARNED_SPELL_IN_TAB: redundant, and invalid on TBC (2.5.5).
	ns.RegisterEvent("SPELLS_CHANGED", OnSpellsChanged)
	-- The "player" filter keeps every other unit's casts off the dispatcher.
	ns.RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", OnSpellcastSucceeded, "player")
end

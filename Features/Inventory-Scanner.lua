local _, ns = ...

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

local inventory = nil

--[[
	Only the fill's own scan replaces this. Comparing against a display read's rebuild
	would make the fill's next bag update read no change and skip its refill.
]]
local fillBaseline = nil

--------------------------------------------------------------------------------
-- Accessors
--------------------------------------------------------------------------------

function ns.GetInventoryItem(id)
	return inventory and inventory[id] or nil
end

--------------------------------------------------------------------------------
-- Inventory Scan
--------------------------------------------------------------------------------

local function ClearInventory()
	inventory = nil
	fillBaseline = nil
end
ns.ClearInventory = ClearInventory

--[[
	Locked matters: with a trade open, a locked slot is in the window or mid-move.
	Lifting one is a silent no-op, and counting it as available double-counts it.
]]
local function BuildInventory()
	inventory = {}

	for bag = BACKPACK_CONTAINER, ns.LAST_BAG_INDEX do
		local slots = C_Container.GetContainerNumSlots(bag) or 0
		for slot = 1, slots do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			if info then
				local itemId = info.itemID

				local itemName, _, _, _, itemMinLevel, _, _, itemStackCount, _, itemIcon = C_Item.GetItemInfo(itemId)

				-- Uncached: request a load for the next scan, and distrust this pass's other returns.
				if not itemName then
					C_Item.RequestLoadItemDataByID(itemId)
				end

				--[[
					No item-class gate: the player decides what is dispensed. No bindType gate:
					conjured items report BoP but trade. Untradable slots are flagged Bound below.
				]]
				local collectionKey = ns.ITEM_TO_COLLECTION[itemId]
				-- One entry per item ID; ranks of a collection stay separate and BestRankItemId picks across them.
				local rank = collectionKey and ns.ITEM_RANK[itemId] or nil
				local effectiveLevel = ns.ITEM_LEVEL[itemId] or itemMinLevel or 0

				if not inventory[itemId] then
					inventory[itemId] = {
						Id = itemId,
						Link = info.hyperlink,
						Name = itemName,
						Icon = itemIcon,
						Level = effectiveLevel,
						Collection = collectionKey,
						Rank = rank,
						-- Nil while the item cache is cold; the fill caps the stack it shapes at this.
						StackSize = itemStackCount,
						-- Drives the Add an Item picker.
						HasUnbound = false,
						Bags = {},
					}
				else
					-- Backfill only missing fields, so a cold GetItemInfo can't blank out good values.
					local existing = inventory[itemId]
					if collectionKey and not existing.Collection then
						existing.Collection = collectionKey
						existing.Rank = rank
					end
					existing.Link = existing.Link or info.hyperlink
					existing.Name = existing.Name or itemName
					existing.Icon = existing.Icon or itemIcon
					existing.StackSize = existing.StackSize or itemStackCount
					if (not existing.Level or existing.Level == 0) and effectiveLevel > 0 then
						existing.Level = effectiveLevel
					end
				end

				-- An unknown stack size reads as full, so a real full stack isn't skipped.
				local slotCount = info.stackCount or 0
				local isFull = true
				if itemStackCount then
					isFull = slotCount == itemStackCount
				end

				-- Gates user items only: conjured items report bound but trade.
				local bound = info.isBound and true or false
				table.insert(inventory[itemId].Bags, {
					Bag = bag,
					Slot = slot,
					Count = slotCount,
					Full = isFull,
					Bound = bound,
					Locked = info.isLocked and true or false,
				})
				if not bound then
					inventory[itemId].HasUnbound = true
				end
			end
		end
	end
end

local function InventoryChanged(previous, current)
	for id, item in pairs(current) do
		local previousItem = previous[id]
		if not previousItem or #item.Bags ~= #previousItem.Bags then
			return true
		end
		-- A split slot can settle locked-then-unlocked across two updates; the second must re-enter the fill.
		for i, bagEntry in ipairs(item.Bags) do
			local previousEntry = previousItem.Bags[i]
			if
				not previousEntry
				or bagEntry.Count ~= previousEntry.Count
				or bagEntry.Locked ~= previousEntry.Locked
			then
				return true
			end
		end
	end
	for id in pairs(previous) do
		if not current[id] then
			return true
		end
	end
	return false
end

-- The fill's own scan, the only one that moves fillBaseline.
local function ScanInventory()
	local previous = fillBaseline
	BuildInventory()
	fillBaseline = inventory
	return previous == nil or InventoryChanged(previous, inventory)
end
ns.ScanInventory = ScanInventory

-- One bag walk per frame for display reads (GetTime is constant within a frame); trade paths always scan fresh.
local lastDisplayScan = nil
local function ScanInventoryForDisplay()
	local now = GetTime()
	if inventory == nil or now ~= lastDisplayScan then
		BuildInventory()
		lastDisplayScan = now
	end
end

--------------------------------------------------------------------------------
-- Inventory Helpers
--------------------------------------------------------------------------------

local function TotalItemCount(inventoryItem)
	local total = 0
	for _, bagEntry in ipairs(inventoryItem.Bags) do
		total = total + (bagEntry.Count or 0)
	end
	return total
end

-- Tradable slots only, so a user item never advertises what can't be given.
local function UnboundItemCount(inventoryItem)
	local total = 0
	for _, bagEntry in ipairs(inventoryItem.Bags) do
		if not bagEntry.Bound then
			total = total + (bagEntry.Count or 0)
		end
	end
	return total
end

-- With a levelLimit and no rank usable at it, falls back to the lowest rank held.
local function BestRankItemId(collectionKey, levelLimit)
	local bestId, bestRank = nil, -1
	for id, item in pairs(inventory or {}) do
		if item.Collection == collectionKey and #item.Bags > 0 then
			local rank = item.Rank or 0
			if rank > bestRank and (not levelLimit or (item.Level or 0) <= levelLimit) then
				bestId, bestRank = id, rank
			end
		end
	end
	if bestId or not levelLimit then
		return bestId
	end
	local fallbackId, fallbackLevel = nil, math.huge
	for id, item in pairs(inventory or {}) do
		if item.Collection == collectionKey and #item.Bags > 0 then
			local level = item.Level or 0
			if level < fallbackLevel then
				fallbackId, fallbackLevel = id, level
			end
		end
	end
	return fallbackId
end
ns.BestRankItemId = BestRankItemId

-- Usable ranks best first, for the fill's cascade; if none qualify, the single lowest rank on hand.
local function UsableRankEntries(collectionKey, levelLimit)
	local entries = {}
	if levelLimit and levelLimit > 0 then
		for _, item in pairs(inventory or {}) do
			if item.Collection == collectionKey and #item.Bags > 0 and (item.Level or 0) <= levelLimit then
				entries[#entries + 1] = item
			end
		end
	end

	if #entries == 0 then
		local lowest
		for _, item in pairs(inventory or {}) do
			if item.Collection == collectionKey and #item.Bags > 0 then
				if not lowest or (item.Level or 0) < (lowest.Level or 0) then
					lowest = item
				end
			end
		end
		if lowest then
			entries[1] = lowest
		end
	end

	table.sort(entries, function(a, b)
		return (a.Rank or 0) > (b.Rank or 0)
	end)
	return entries
end
ns.UsableRankEntries = UsableRankEntries

--------------------------------------------------------------------------------
-- Public Inventory Access for Options
--------------------------------------------------------------------------------

function ns.GetAvailableItemsToAdd()
	ScanInventoryForDisplay()
	local list = {}
	if not inventory then
		return list
	end
	for id, item in pairs(inventory) do
		local isCollectionItem = item.Collection ~= nil
		local isConfigured = ns.db.profile.Items[id] ~= nil
		--[[
			Tradable copies only, as OPTIONS_ADD_DESC promises. A name is required too, or an
			uncached item reaches the picker unlabeled; it was requested, so it lists once warm.
		]]
		if not isCollectionItem and not isConfigured and item.HasUnbound and item.Name then
			table.insert(list, {
				Id = id,
				Name = item.Name,
				Icon = item.Icon,
			})
		end
	end
	table.sort(list, function(a, b)
		return (a.Name or "") < (b.Name or "")
	end)
	return list
end

--------------------------------------------------------------------------------
-- Public Inventory Access for Announcements
--------------------------------------------------------------------------------

--[[
	Gated like the fill, so the macro never names what it would refuse. ignoreReserve is
	for the mini-map Dispense Report, which lists water carried below the reserve too.
]]
function ns.BuildAnnouncementSnapshot(ignoreReserve)
	ScanInventoryForDisplay()

	local entries = {}
	if not inventory or not ns.db or not ns.db.profile.Dispense or not ns.db.profile.Items then
		return entries
	end

	-- Only the best rank on hand is counted, never summed across ranks, though a trade cascades to lower ones.
	for _, key in ipairs(ns.BUILTIN_ORDER) do
		local itemConfig = ns.db.profile.Items[key]
		if itemConfig and ns.IsItemActiveForPlayer(itemConfig) and ns.IsItemDistributableNow(itemConfig) then
			local bestId = BestRankItemId(key)
			local inventoryItem = bestId and inventory[bestId] or nil
			if inventoryItem and #inventoryItem.Bags > 0 then
				local total = TotalItemCount(inventoryItem)
				local keep = ignoreReserve and 0 or ns.GetItemReserve(itemConfig)
				local count = math.max(0, total - keep)
				if count > 0 then
					table.insert(entries, {
						Link = inventoryItem.Link or ("[" .. (inventoryItem.Name or "?") .. "]"),
						Name = inventoryItem.Name,
						Count = count,
						IncludeQuantity = ns.GetItemIncludeQuantity(itemConfig),
						Collection = key,
					})
				end
			end
		end
	end

	local custom = {}
	for id, itemConfig in pairs(ns.db.profile.Items) do
		if
			not ns.COLLECTION_META[id]
			and ns.IsItemActiveForPlayer(itemConfig)
			and ns.IsItemDistributableNow(itemConfig)
		then
			local inventoryItem = inventory[id]
			if inventoryItem and #inventoryItem.Bags > 0 then
				local total = UnboundItemCount(inventoryItem)
				local keep = ignoreReserve and 0 or ns.GetItemReserve(itemConfig)
				local count = math.max(0, total - keep)
				if count > 0 then
					table.insert(custom, {
						Link = inventoryItem.Link or ("[" .. (inventoryItem.Name or "?") .. "]"),
						Name = inventoryItem.Name or tostring(id),
						Count = count,
						IncludeQuantity = ns.GetItemIncludeQuantity(itemConfig),
						Collection = nil,
					})
				end
			end
		end
	end
	table.sort(custom, function(a, b)
		return (a.Name or "") < (b.Name or "")
	end)
	for _, entry in ipairs(custom) do
		table.insert(entries, entry)
	end

	return entries
end

--------------------------------------------------------------------------------
-- Public Inventory Access for Group Spares
--------------------------------------------------------------------------------

-- Net of reserve, like the macro: the tooltip's number is a promise, and the reserve isn't on offer.
function ns.BuildTooltipSnapshot()
	ScanInventoryForDisplay()

	local entries = {}
	if not inventory or not (ns.db and ns.db.profile.Items) then
		return entries
	end

	for key, itemConfig in pairs(ns.db.profile.Items) do
		local isCollection = ns.COLLECTION_META[key] ~= nil
		--[[
			Never advertise what the fill would refuse. Per-class counts stay unfiltered on
			purpose: they shape one trade, and an item whose counts are all 0 can still be asked for.
		]]
		local gated = not (ns.IsItemDistributableNow(itemConfig) and ns.IsItemActiveForPlayer(itemConfig))
		-- A collection reports its best rank on hand, the item the fill reaches for, never summed across ranks.
		local id = (not gated) and (isCollection and BestRankItemId(key) or key) or nil
		local inventoryItem = id and inventory[id] or nil
		if inventoryItem and #inventoryItem.Bags > 0 then
			local total = isCollection and TotalItemCount(inventoryItem) or UnboundItemCount(inventoryItem)
			-- The reserve guards the best rank, the entry reported here, so this matches the fill and the macro.
			local count = math.max(0, total - ns.GetItemReserve(itemConfig))
			if count > 0 then
				entries[#entries + 1] = {
					Id = id,
					Name = inventoryItem.Name,
					Count = count,
					IncludeQuantity = ns.GetItemIncludeQuantity(itemConfig),
				}
			end
		end
	end

	return entries
end

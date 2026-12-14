local _, ns = ...

local L = ns.L

--------------------------------------------------------------------------------
-- Constants
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

-- Latches the "nothing configured for your class" hint to once per session.
local noneActiveWarned = false

-- What we were offering the moment the player last accepted, keyed by config key.
local acceptedOffer = nil

--[[
	Bag slots a mid-trade conjure is waiting to place, as [itemId][bag:slot] = count.
	Declared up here rather than beside PlaceConjured because FillTrade reads it too:
	a shaping split makes a slot appear, which the watch would misread as a cast.
]]
local conjureWatch = {}

--[[
	Bag slots this trade's fill has put in the window, as
	placedThisTrade[itemId][bag:slot] = count.

	The trade API is the record of what is offered, but it lags: ClickTradeButton is
	a server round trip, and the lock it puts on the bag slot fires a bag update
	before the acknowledgement lands. A pass running in that gap would read the
	target as unmet and hand over a second stack. This record closes the gap. A
	recorded slot that is no longer locked has left the window -- the server
	refused it, or the player took it back out -- and is forgotten on the next read.
]]
local placedThisTrade = {}

-- Whether this trade has had its one lockbox pass (see OfferLockbox).
local lockboxDone = false

--[[
	The partner putting an item in takes ours back out, once per trade (see
	OnTradeTargetItemChanged). steppedAside then holds off unforced fills until
	Fill Trade Window, so a later bag update doesn't put them straight back.
]]
local stepAsideDone = false
local steppedAside = false

--------------------------------------------------------------------------------
-- Combat Notices
--------------------------------------------------------------------------------

--[[
	Tells the player why nothing filled. Not a warning about something that might
	go wrong: the attempt has already failed, and without this the add-on looks
	broken rather than blocked.

	A fill blocked by combat is abandoned, never queued. A trade window does not
	stay open through a fight, so there is nothing worth replaying afterwards.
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
	The only place the master Dispense switch is written. The Dispense panel's toggle,
	the front page's Features switch and the mini-map menu's Toggle row all route
	through here, so none can pick up a step another forgets: telling the group what
	is on offer, and repainting every panel and the open menu.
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

--[[
	The Trade Window Panel switch, from the front page and the mini-map menu. Off
	hides the panel and its conjure buttons, even mid-trade; the automatic fill
	still runs. On brings it back beside a trade that is open.
]]
function ns.SetTradeWindowPanel(value)
	if not ns.db then
		return
	end
	value = value and true or false
	ns.db.profile.TradeWindowPanel = value
	if ns.TradeUI then
		if not value then
			ns.TradeUI:Detach()
		elseif ns.State.Trade.Active and ns.HasItemsForPlayer() then
			ns.TradeUI:Attach(TradeFrame)
			ns.RefreshTradeStatus()
		end
	end
	ns.RefreshConjureButtons()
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
	How many individual items the player's own trade slots hold, grouped by config
	key (collection key for built-ins, item-ID key for user items), and how many
	trade slots each item ID occupies.

	A non-forced refill subtracts the counts from the target so a mid-trade restock
	tops up instead of over-filling; the same counts are what the session budget is
	measured in, and are the snapshot credited when a trade goes through. The slot
	tally is what lets the fill tell a locked bag slot that is in the window from
	one that is still mid-move.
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
	What this trade's own placements still hold in the window, in the same two
	shapes as CountOffered, read from placedThisTrade with stale entries pruned: a
	recorded slot that is unlocked, empty, or holding something else has left the
	window.

	The two views are reconciled by taking the larger per key. The trade API
	misses a placement until the server acknowledges it; this record misses a stack
	the player dragged in by hand. Each is a lower bound on the truth, so the larger
	is the closer one, and both err toward giving less.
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
	Places (bag, slot)'s whole contents into trade slot tradePos, or the next open
	one.

	Returns placed, full. `placed` means the slot was lifted and dropped into the
	window. `full` means no trade slot was open, which ends the pass: nothing else
	will fit either. Both false means this one slot could not be used and the fill
	moves on to the next.

	Everything is checked *before* the slot is disturbed, because nothing comes back
	out of a trade slot (README-Technical, Pitfalls). A locked slot is already in the
	window or still mid-move, and lifting one is a silent no-op that must never count
	as a placement, or the fill believes it handed over a stack that never left the
	bag and stops one short. A count that no longer matches the scan means the bag
	changed under the pass; the update that changed it re-enters the fill with a
	fresh scan, so the slot is left to that pass. The cursor is the last word: pickup
	is the only thing that puts an item on it, so an empty cursor after pickup is
	proof nothing was lifted.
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

-- The trade panel's own short note, with the item as its link: "Short 28 [Conjured Crystal Water]. ...".
local function ReportMissing(configId, inventoryItem, count)
	ns:PrintMessage(format(L["TRADE_STATUS_SHORT"], count, ns.GetItemConfigLink(configId, inventoryItem)))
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

	-- Fill Trade Window brings the items back after a step-aside; nothing else does.
	if forced then
		steppedAside = false
	elseif steppedAside then
		return
	end

	--[[
		Something already on the cursor is the player's, and every path below reaches for
		the cursor itself -- ClearTrade, PlaceStack's pickup, ShapeStack's merge, the
		split. Filling now would drop what they were holding. The window is not a narrow
		one either: picking an item up locks its slot, which is a bag update, which is
		what re-enters this function, so this fires exactly while they are moving things
		by hand mid-trade.

		The latch is what makes standing down free. It normally means a stack was owed
		and not met, and all it drives is a re-run of the fill -- so setting it here
		books the pass to run again, and their next drop is the update that runs it. It
		has to be set on the way out rather than left to the scan below, which never
		gets to run.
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

	--[[
		What is already in the window, from the trade API and from this trade's own
		placements, the larger per key (see PendingOffer). A forced fill has just
		cleared the window and forgotten its placements, so nothing counts against
		it; the cleared slots stay locked until the server says so, and read as
		mid-move below until then.
	]]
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

	-- Count of items enabled for the player's class, so a forced fill can report when none is.
	local activeForPlayer = 0

	for configId, itemConfig in pairs(ns.db.profile.Items) do
		local isActive = ns.IsItemActiveForPlayer(itemConfig)
		if isActive then
			activeForPlayer = activeForPlayer + 1
		end
		--[[
			Both gates are kept out of activeForPlayer on purpose: that count drives the
			"nothing is set up for your class" hint, and an item held back only because
			you are not in an instance, or because this particular partner is not a
			guildmate, is very much set up for your class.
		]]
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

		--[[
			The Maximum per Player budget is in items too, so it simply clamps the target
			rather than being tracked alongside it. What is already in the window counts
			against it: the credit only happens on a completed trade, so without this a
			re-fill would let the same offer through twice.
		]]
		local sessionCap = ns.GetItemSessionCap(itemConfig)
		if sessionCap and trade.Partner then
			local budget = sessionCap - ns.GivenThisSession(configId, trade.Partner) - (offeredItems[configId] or 0)
			if budget < needed then
				--[[
					Say so when the cap is what empties the trade, rather than leaving the
					player staring at a window that filled itself with nothing. This is the
					same reasoning as the combat notice: the attempt has already failed, and
					silence makes the add-on look broken instead of obedient. Latched per item
					per trade, since a fill re-runs on every bag update.
				]]
				if budget <= 0 and needed > 0 then
					holdReasons[configId] = format(L["TRADE_STATUS_CAPPED"], ns.TradePartnerName(), name)
				end
				if budget <= 0 and needed > 0 and ns.ClaimSessionCapNotice(configId) then
					--[[
						Not gated on MissingStackWarnings. That setting ships off, and this is the
						one line explaining why a trade window the player expected to fill sits
						empty -- behind an opt-in, the cap looks like the add-on being broken.
						Latched per item per trade, so it is said once.
					]]
					-- Named by the rank this partner would get, and the partner in their class color.
					local levelLimit = (trade.Level and trade.Level > 0) and trade.Level or nil
					local itemId = ns.COLLECTIONS[configId] and ns.BestRankItemId(configId, levelLimit) or configId
					ns:PrintMessage(
						format(
							L["CHAT_PLAYER_CAP_REACHED"],
							ns.GetItemConfigLink(configId, itemId and ns.GetInventoryItem(itemId)),
							ns.ClassColoredName(ns.TradePartnerName(), trade.Class),
							sessionCap
						)
					)
				end
				needed = budget
			end
		end

		if needed > 0 then
			--[[
				Soulbound slots can't be traded. Skip them for user-added items; built-in
				collections are exempt (conjured items report bound but trade fine).
			]]
			local skipBound = ns.COLLECTIONS[configId] == nil

			-- reportInv backs the missing-stack warning.
			local entries, bestOverallId, reportInv

			if ns.COLLECTIONS[configId] then
				--[[
					Collections always dispense the best rank the partner can actually use --
					water/food above their level is useless to them -- and cascade down through
					lower usable ranks when the best one runs short. The partner-level cap is
					intrinsic here, so FactorLevel only governs user-added items below.
				]]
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

			--[[
				Fill from the resolved entries, best rank first. A trade slot takes a whole
				bag slot, so the job is to cover `needed` items out of the slots on hand in
				as few trade slots as it takes -- ideally one. Whole slots go in only when
				they do not fragment the offer: a full stack, or the exact remainder.
				Anything else is shaped in the bags first (ShapeStack) and handed over on
				the pass after it lands, so a partner owed two doesn't see two slots of one
				while the bags can be shaped.
			]]
			local aborted, inFlight = false, false
			for _, entry in ipairs(entries) do
				if needed <= 0 or aborted then
					break
				end
				-- The reserve guards only the best-overall rank; lower ranks are pure giveaway.
				local keep = (entry.Id == bestOverallId) and ns.GetItemReserve(itemConfig) or 0

				--[[
					A locked slot is off the table: with a trade open it is either already
					sitting in the window or still settling from a move, and either way it is
					not something this pass can hand over. The offered ones were subtracted
					from `needed` above; listing them here as well would count the same items
					twice, once as given and once as still available.

					Locked slots beyond the ones the window accounts for are moves still in
					flight -- a split landing, a merge settling, a cleared window unlocking.
					Their bag update is on its way and re-enters the fill with a fresh scan, so
					this rank waits for it rather than filling around what is about to land.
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

				--[[
					What this rank may part with at all: the reserve takes its share of what is
					in hand, and no more can go than the tradable slots hold. A bound copy of a
					user item counts toward the reserve it is staying home for, but never toward
					the offer.
				]]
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
					Whole slots first, biggest first, but only ones that do not fragment the
					offer: a full stack, or a slot holding exactly what is still owed. A loose
					1 inside a target of 2 waits, and the shaping below builds the 2, rather
					than going in beside a second 1 split off on the next pass.

					`Full` is true while the stack size is uncached, so a cold cache places any
					slot no larger than what is owed rather than refusing to place anything.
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

				--[[
					Still short: shape one stack of exactly what is owed, capped at a full
					stack, out of the slots not used this pass. The bag update the move causes
					re-enters the fill, where the shaped slot is an exact match above.

					Not while a conjure is waiting to be placed. A split or merge makes a slot
					appear or grow, and PlaceConjured offers any slot that did since its
					snapshot, so it would hand the result over as though the player had just
					cast it. The conjure lands first and the bag update after it comes back here.
				]]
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
						--[[
							The bags cannot be shaped: the move budget is spent, the client will not
							split, or one loose slot is all there is. Hand over what fits as it is,
							so the partner still gets what the bags can give -- several slots is
							worse than one, but better than none.
						]]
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
				--[[
					A move in flight is not a shortfall -- the items exist and a slot of the
					right size is on its way -- so it must not print a warning the next pass
					will contradict. A refused split has already said its own piece.
				]]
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
	Conjured items arrive in small partial stacks, and shaping cannot invent items
	the player does not have yet, so casting mid-trade would otherwise show nothing
	until enough casts had piled up. Instead the bag slots holding that spell's
	items are snapshotted at cast time, and whatever grew by the next bag update
	goes into the window as-is.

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
	stepAsideDone = false
	steppedAside = false
	ns.ResetSessionCapNotices()
	-- OnBagUpdate fills on this flag, so a leftover would fill this trade past a declined auto-fill.
	ns.State.MissingStack = false

	-- Dispense off still shows the panel, since Fill is then the manual path. Only its own switch hides it.
	if ns.TradeUI and ns.db.profile.TradeWindowPanel and ns.HasItemsForPlayer() then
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
	Snapshot on the *player's* own accept, never on both sides, and credit it to the
	session ledger when the window closes. When the partner has accepted first and
	the player clicks second, the server completes the trade immediately and
	TRADE_CLOSED arrives with no (1,1) update ever firing: a both-sides snapshot
	never happens, so nothing is credited and the session cap silently never
	accumulates. Watching one side also survives the partner toggling theirs, which
	fires further updates that would wipe a good snapshot.

	A trade that fails at the last instant is credited anyway, spending budget the
	partner never received: for a cap, erring toward giving less is the safe
	direction.
]]
local function OnTradeAcceptUpdate(_, playerAccepted)
	if playerAccepted == 1 then
		acceptedOffer = CountOffered()
	else
		acceptedOffer = nil
	end
end

-- Takes only our dispensed items out of the trade, leaving anything placed by hand. Returns whether it took any.
local function TakeBackDispensed()
	local tookAny = false
	for slot = 1, MAX_TRADABLE_ITEMS do
		local link = GetTradePlayerItemLink(slot)
		local itemId = link and tonumber(link:match("item:(%d+)"))
		if itemId and ns.GetItemConfigKey(itemId) ~= nil then
			ClearCursor()
			ClickTradeButton(slot)
			tookAny = true
		end
	end
	ClearCursor()
	-- Cleared slots stay locked until acknowledged; unrecorded, they read as in flight and the next pass waits.
	wipe(placedThisTrade)
	return tookAny
end

--[[
	A partner putting something in is usually buying or swapping, not asking for
	food, so ours come back out once with a note; items the player placed by hand
	stay. Slot 7 is their Will not be traded slot and doesn't count, and our
	lockbox there is left alone.
]]
local function OnTradeTargetItemChanged(_, slot)
	if not ns.State.Trade.Active or ns.IsInCombat() or stepAsideDone then
		return
	end
	if not slot or slot < 1 or slot > MAX_TRADABLE_ITEMS or not GetTradeTargetItemLink(slot) then
		return
	end

	if not TakeBackDispensed() then
		return
	end

	stepAsideDone = true
	steppedAside = true
	ns.ResetTradeStatus(format(L["TRADE_STATUS_PARTNER_ADDED"], ns.TradePartnerName()))
	ns.RefreshTradeStatus()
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
	stepAsideDone = false
	steppedAside = false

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

	--[[
		This handler is the only thing that acts on BAG_UPDATE, which the event log
		excludes as a firehose; write the firings it acts on back into the log.
	]]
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

-- For the Trade & Fill report: the step-aside and lockbox gates this trade has passed.
function ns.GetTradeGates()
	return { StepAsideDone = stepAsideDone, SteppedAside = steppedAside, LockboxDone = lockboxDone }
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
	ns.RegisterEvent("TRADE_TARGET_ITEM_CHANGED", OnTradeTargetItemChanged)
	ns.RegisterEvent("BAG_UPDATE", OnBagUpdate)
	-- Fires on login and any spellbook change. Not LEARNED_SPELL_IN_TAB: redundant, and invalid on TBC (2.5.5).
	ns.RegisterEvent("SPELLS_CHANGED", OnSpellsChanged)
	-- The "player" filter keeps every other unit's casts off the dispatcher.
	ns.RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", OnSpellcastSucceeded, "player")
end

local _, ns = ...

--------------------------------------------------------------------------------
-- Bag Moves
--------------------------------------------------------------------------------

--[[
	The add-on's only bag writes. Every move: never against a locked slot, and never
	leave an item on the cursor (a stranded cursor makes the next split fail with
	"Couldn't split those items"). No move reports that it landed; the caller
	re-scans on the bag update that follows.

	Empty slots are found by GetContainerItemInfo returning nil: a free-slot count
	can disagree with the slots, and GetContainerItemLink is nil for an uncached item.
]]

--------------------------------------------------------------------------------
-- Candidate Slots
--------------------------------------------------------------------------------

local function IsTracked(itemId)
	if not itemId then
		return false
	end
	if ns.ITEM_TO_COLLECTION[itemId] then
		return true
	end
	local items = ns.db and ns.db.profile.Items
	if not items then
		return false
	end
	-- Built-ins are keyed by collection name, handled above; user items by numeric item ID.
	return items[itemId] ~= nil
end

--[[
	A move against a locked slot is dropped with no error, so locked slots wait for
	the pass after. An uncached max stack is skipped, not guessed: unlike the
	scanner, a restack loses nothing by waiting for a warm cache.
]]
local function CollectPartials()
	local partials = {}
	for bag = BACKPACK_CONTAINER, ns.LAST_BAG_INDEX do
		local slots = C_Container.GetContainerNumSlots(bag) or 0
		for slot = 1, slots do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			local itemId = info and info.itemID
			if itemId and not info.isLocked and IsTracked(itemId) then
				local _, _, _, _, _, _, _, maxStack = C_Item.GetItemInfo(itemId)
				local count = info.stackCount or 0
				if maxStack and maxStack > 1 and count > 0 and count < maxStack then
					local list = partials[itemId]
					if not list then
						list = {}
						partials[itemId] = list
					end
					list[#list + 1] = { Bag = bag, Slot = slot, Count = count }
				end
			end
		end
	end
	return partials
end

--------------------------------------------------------------------------------
-- Merging
--------------------------------------------------------------------------------

-- Bag and slot break the tie so the comparator is a strict ordering and table.sort can't fault on equal counts.
local function ByCountDescending(a, b)
	if a.Count ~= b.Count then
		return a.Count > b.Count
	end
	if a.Bag ~= b.Bag then
		return a.Bag < b.Bag
	end
	return a.Slot < b.Slot
end

local function Merge(src, dst)
	ClearCursor()
	C_Container.PickupContainerItem(src.Bag, src.Slot)
	C_Container.PickupContainerItem(dst.Bag, dst.Slot)
	--[[
		What didn't fit stays on the cursor: put it back in the now-empty source slot.
		Both calls no-op after a clean merge.
	]]
	C_Container.PickupContainerItem(src.Bag, src.Slot)
	ClearCursor()
end

-- Merges src onto dst, both {Bag, Slot}; used by Stack-Shaping.lua.
ns.MergeSlots = Merge

--[[
	Every merge one item's partials allow in one pass, returning how many were
	issued. Never reuses a slot (locked for its round trip, so a second move is
	dropped silently), but disjoint pairs can't race, so they all go at once.
	Smallest onto largest: the stack most likely to vanish, onto the one closest to
	full. Terminates: each merge empties its source or fills its destination.
]]
function ns.MergePartials(list)
	if #list < 2 then
		return 0
	end
	table.sort(list, ByCountDescending)
	local low, high, moves = #list, 1, 0
	while high < low do
		-- Re-read per move rather than once per pass: the cursor does not reliably report as occupied in the frame a split is issued.
		if GetCursorInfo() or CursorHasItem() then
			break
		end
		Merge(list[low], list[high])
		moves = moves + 1
		low, high = low - 1, high + 1
	end
	return moves
end

--------------------------------------------------------------------------------
-- Portioning
--------------------------------------------------------------------------------

--[[
	Splits `count` off (bag, slot) onto the cursor. True means the cursor holds
	something and the caller MUST put it somewhere (StowCursorItem); false means
	nothing reached it. Never promises exactly `count`: GetCursorInfo gives no count
	and the source slot lags, so the caller stows it in a bag and the next scan says
	what landed.
]]
function ns.SplitToCursor(bag, slot, count)
	if not count or count <= 0 then
		return false
	end
	--[[
		Splitting a locked source earns "Couldn't split those items". Splitting a
		slot's entire contents is refused; the caller should have placed it whole.
	]]
	local info = C_Container.GetContainerItemInfo(bag, slot)
	if not info or info.isLocked or (info.stackCount or 0) <= count then
		return false
	end
	-- Something already held is the player's; taking the cursor would drop it.
	if GetCursorInfo() then
		return false
	end

	local before = info.stackCount or 0
	ClearCursor()

	--[[
		Never retried: the cursor can read empty in the frame a good split is issued,
		and asking again hits the now-locked slot with "Couldn't split those items".
	]]
	C_Container.SplitContainerItem(bag, slot, count)
	local took = CursorHasItem() and true or false

	-- Logged, not acted on: the source slot's count this instant hints at what happened but can't be trusted.
	if ns.diagnostics and ns.diagnostics.logging then
		local after = C_Container.GetContainerItemInfo(bag, slot)
		ns:LogEventNow(
			"SPLIT",
			bag .. ":" .. slot,
			"asked=" .. count,
			"before=" .. before,
			"took=" .. tostring(took),
			"left=" .. tostring(after and after.stackCount or 0)
		)
	end

	return took
end

--[[
	recentStows["bag:slot"] = GetTime(). On Forever a dropped item reads as an empty
	slot until the server confirms it, and a second stow there merges two portions.
]]
local STOW_SETTLE = 1
local recentStows = {}

-- True if the cursor item landed in an empty bag slot, false if it went back. Either way the cursor ends empty.
function ns.StowCursorItem()
	if not CursorHasItem() then
		return false
	end
	-- Every empty slot, not just the first: a profession bag refuses some items silently, leaving them on the cursor.
	local now = GetTime()
	for bag = BACKPACK_CONTAINER, ns.LAST_BAG_INDEX do
		local slots = C_Container.GetContainerNumSlots(bag) or 0
		for slot = 1, slots do
			local key = bag .. ":" .. slot
			local stowedAt = recentStows[key]
			if not C_Container.GetContainerItemInfo(bag, slot) and not (stowedAt and now - stowedAt < STOW_SETTLE) then
				C_Container.PickupContainerItem(bag, slot)
				recentStows[key] = now
				if not CursorHasItem() then
					return true
				end
			end
		end
	end

	ClearCursor()
	return false
end

--------------------------------------------------------------------------------
-- Post-Trade Restack
--------------------------------------------------------------------------------

--[[
	The one bag write outside a fill, run only after a trade closes. Never drive it
	off bag updates: it would merge stacks the player just built by hand and take
	manual splits off the cursor. A pass only halves the loose slots, so it chains
	the next only if it merged something.
]]

-- Long enough for a pass's merges to land server-side before the next pass reads the slots.
local RESTACK_SETTLE = 0.5

-- Backstop only: a converging chain ends itself well inside this.
local RESTACK_MAX_PASSES = 5

local restackTimer
local restackPassesLeft = 0

-- Abandons the chain rather than pausing it: the bags are no longer the add-on's to tidy.
local function CanRestack()
	if not (ns.db and ns.db.profile.Dispense and ns.db.profile.RestackBags) then
		return false
	end
	if ns.IsInCombat() or ns.State.Trade.Active then
		return false
	end
	return not GetCursorInfo()
end

local function RestackPass()
	restackTimer = nil
	if not CanRestack() then
		return
	end

	local moves = 0
	for _, list in pairs(CollectPartials()) do
		moves = moves + ns.MergePartials(list)
	end

	if moves > 0 and restackPassesLeft > 0 then
		restackPassesLeft = restackPassesLeft - 1
		restackTimer = C_Timer.NewTimer(RESTACK_SETTLE, RestackPass)
	end
end

--------------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------------

-- Read-only: the partials a restack pass would merge, for the Diagnostic Tools Conjure & Restack report.
ns.CollectRestackPartials = CollectPartials

-- The restack chain's own state, for the same report.
function ns.GetRestackState()
	return {
		TimerPending = restackTimer ~= nil,
		PassesLeft = restackPassesLeft,
	}
end

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

function ns.InitRestacker()
	--[[
		Registered after InitDispenser, so its handler has already cleared
		State.Trade.Active. The first pass waits out the settle too, so the closing
		trade's own bag changes have landed.
	]]
	ns.RegisterEvent("TRADE_CLOSED", function()
		if restackTimer then
			restackTimer:Cancel()
		end
		restackPassesLeft = RESTACK_MAX_PASSES
		restackTimer = C_Timer.NewTimer(RESTACK_SETTLE, RestackPass)
	end)
end

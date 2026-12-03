local _, ns = ...

local L = ns.L

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

--[[
	Move ceilings. Each move's bag update re-enters the fill, and a move the server
	bounces back is a bag change too, so without these a bouncing item reshuffles
	the bags forever. Per item, eight covers a merge, a split and a few scraps; per
	trade, twenty-four is deliberately generous so a legitimate fill never reaches it.
]]
local MAX_MOVES_PER_TRADE = 24
local MAX_MOVES_PER_ITEM = 8
local movesThisTrade = 0
local movesPerItem = {}

--[[
	Each item's loose counts when its last move was issued. A landed move always
	changes them, so unchanged after the settle window means it bounced (Classic Era
	has been seen moving the whole stack to a fresh slot instead of splitting). One
	bounce ends shaping for that item this trade.
]]
local lastShape = {}

--[[
	shapeSettling[configId] = the GetTime() a move is given up on. On Forever a split
	can take several bag updates to land (the portion reads as an empty slot, the
	source can unlock with its old count first), so a pass in that gap would split
	again or read a bounce. While settling, the item is neither reshaped nor handed
	over loose.
]]
local SHAPE_SETTLE = 1
local shapeSettling = {}
local settleTimer

--------------------------------------------------------------------------------
-- Portioning
--------------------------------------------------------------------------------

--[[
	Into a bag, never straight into the trade window: nothing can verify the
	cursor's count, and a wrong guess puts a whole stack in front of a partner owed
	two. The next scan says what landed.
]]
local function PortionIntoBag(source, portion)
	if not ns.SplitToCursor(source.Bag, source.Slot, portion) then
		return false
	end
	-- Never leaves the cursor holding anything, whatever the client did with the split.
	ns.StowCursorItem()
	return true
end

--------------------------------------------------------------------------------
-- Stack Shaping
--------------------------------------------------------------------------------

--[[
	Shapes one bag slot of exactly `want` out of `loose` (the item's unused slots,
	biggest first), so the partner gets one stack rather than a slot per scrap.
	Returns moved, waiting: `moved`, a move was issued and its bag update re-enters
	the fill; `waiting`, nothing issued but nothing to place either (the cursor is
	busy, and the player's drop is a bag update of its own). Both false: the caller
	hands the loose slots over as they are. Cheapest move first: each is a round trip.
]]
function ns.ShapeStack(configId, loose, want)
	shapeSettling[configId] = nil
	if #loose == 0 then
		return false, false
	end
	if (movesPerItem[configId] or 0) >= MAX_MOVES_PER_ITEM or movesThisTrade >= MAX_MOVES_PER_TRADE then
		return false, false
	end
	-- Something already held is the player's; a merge or split would drop it.
	if GetCursorInfo() then
		return false, true
	end

	local counts = {}
	for index, bagEntry in ipairs(loose) do
		counts[index] = bagEntry.Count
	end
	local shape = table.concat(counts, ",")
	local logging = ns.diagnostics and ns.diagnostics.logging
	if shape == lastShape[configId] then
		movesPerItem[configId] = MAX_MOVES_PER_ITEM
		if logging then
			ns:LogEventNow("SHAPE", configId, "want=" .. want, "loose=" .. shape, "bounced")
		end
		return false, false
	end

	local function Spend(moves, how)
		movesPerItem[configId] = (movesPerItem[configId] or 0) + moves
		movesThisTrade = movesThisTrade + moves
		lastShape[configId] = shape
		if logging then
			ns:LogEventNow("SHAPE", configId, "want=" .. want, "loose=" .. shape, how)
		end
	end

	-- 1. An exact pair. Sorted biggest first, so the later slot is the smaller and moves onto the earlier.
	for i = 1, #loose - 1 do
		for j = i + 1, #loose do
			if loose[i].Count + loose[j].Count == want then
				Spend(1, "pair")
				ns.MergeSlots(loose[j], loose[i])
				return true, false
			end
		end
	end

	-- 2. The smallest slot larger than `want`, so breaking a 7 to find 5 leaves a full 20 intact.
	local source
	for index = #loose, 1, -1 do
		if loose[index].Count > want then
			source = loose[index]
			break
		end
	end
	if source then
		Spend(1, "split")
		if PortionIntoBag(source, want) then
			return true, false
		end
		-- Nothing reached the cursor: this client won't split. Spend the whole budget so it isn't retried.
		movesPerItem[configId] = MAX_MOVES_PER_ITEM
		--[[
			Opt-in, since the player has usually seen the trade work. Never inferred from
			a later pass still being short: a pass before the move settles is short too.
		]]
		if ns.db.profile.MissingStackWarnings then
			local name = ns.GetItemConfigName(configId) or "?"
			-- The stack size names the amount that would work. The item is in the bags, so its info is cached.
			local info = C_Container.GetContainerItemInfo(source.Bag, source.Slot)
			local stackSize = info and select(8, C_Item.GetItemInfo(info.itemID)) or want
			ns:PrintMessage(format(L["CHAT_SPLIT_NEEDS_FULL_STACK"], name, want, stackSize))
		end
		return false, false
	end

	-- 3. Everything is smaller than `want`: combine, and let the next pass look again.
	local merges = ns.MergePartials(loose)
	if merges > 0 then
		Spend(merges, "combine")
		return true, false
	end
	return false, false
end

--------------------------------------------------------------------------------
-- Settle Window
--------------------------------------------------------------------------------

--[[
	Covers a move whose last bag update came while it was still settling. Dropping
	the inventory cache makes the scan report a change, so the non-forced pass runs.
]]
local function ScheduleSettleCheck()
	if settleTimer then
		settleTimer:Cancel()
	end
	settleTimer = C_Timer.NewTimer(SHAPE_SETTLE, function()
		settleTimer = nil
		if ns.State.Trade.Active and ns.State.MissingStack and not ns.IsInCombat() then
			ns.ClearInventory()
			ns.FillTrade(false)
		end
	end)
end

function ns.MarkShapeSettling(configId)
	shapeSettling[configId] = GetTime() + SHAPE_SETTLE
	ScheduleSettleCheck()
end

function ns.IsShapeSettling(configId)
	return (shapeSettling[configId] or 0) > GetTime()
end

--------------------------------------------------------------------------------
-- Trade Lifecycle
--------------------------------------------------------------------------------

-- TRADE_SHOW: the ceilings, shapes and settle windows are all per trade.
function ns.ResetShaping()
	movesThisTrade = 0
	wipe(movesPerItem)
	wipe(lastShape)
	wipe(shapeSettling)
end

-- TRADE_CLOSED: nothing is left to settle, and the check after the window must not fire.
function ns.StopShapeSettling()
	wipe(shapeSettling)
	if settleTimer then
		settleTimer:Cancel()
		settleTimer = nil
	end
end

--------------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------------

-- Copies of the shaping brakes, for ns.GetFillState and the Diagnostic Tools Trade & Fill report.
function ns.GetShapingState()
	local now = GetTime()
	local state = {
		MovesThisTrade = movesThisTrade,
		MaxMovesPerTrade = MAX_MOVES_PER_TRADE,
		MaxMovesPerItem = MAX_MOVES_PER_ITEM,
		MovesPerItem = {},
		LastShape = {},
		SettlingSeconds = {},
	}
	for key, moves in pairs(movesPerItem) do
		state.MovesPerItem[key] = moves
	end
	for key, shape in pairs(lastShape) do
		state.LastShape[key] = shape
	end
	for key, giveUpAt in pairs(shapeSettling) do
		state.SettlingSeconds[key] = giveUpAt - now
	end
	return state
end

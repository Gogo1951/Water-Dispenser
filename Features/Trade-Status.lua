local _, ns = ...

local L = ns.L

--------------------------------------------------------------------------------
-- Trade Status Line
--------------------------------------------------------------------------------

function ns.TradePartnerName()
	return ns.NameWithoutRealm(ns.State.Trade.Partner) or "?"
end

-- Built-ins in their display order, then user items by key, so the reason shown never depends on pairs().
local function FirstInItemOrder(byKey)
	for _, key in ipairs(ns.BUILTIN_ORDER) do
		if byKey[key] then
			return byKey[key]
		end
	end
	local keys = {}
	for key in pairs(byKey) do
		keys[#keys + 1] = key
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	return keys[1] and byKey[keys[1]]
end

-- Item IDs the status line showed with the Loading placeholder; their arrival redraws it with the real names.
local pendingNames = {}

-- Whether GET_ITEM_INFO_RECEIVED is registered; it is only while a name is pending.
local watchingNames = false

local function OnItemInfoReceived(_, itemId)
	if not pendingNames[itemId] then
		return
	end
	pendingNames[itemId] = nil
	if next(pendingNames) == nil then
		ns.UnregisterEvent("GET_ITEM_INFO_RECEIVED", OnItemInfoReceived)
		watchingNames = false
	end
	ns.RefreshTradeStatus()
end

-- The client's name, or the Loading placeholder while the item is uncached, watched so the line redraws.
local function StatusItemName(itemId)
	local name = C_Item.GetItemInfo(itemId)
	if name then
		return name
	end
	C_Item.RequestLoadItemDataByID(itemId)
	pendingNames[itemId] = true
	if not watchingNames then
		watchingNames = true
		ns.RegisterEvent("GET_ITEM_INFO_RECEIVED", OnItemInfoReceived)
	end
	return format(L["LOADING_ITEM"], itemId)
end

-- Each amounts column's heading on the Dispensed Items pages, named on the line under the status.
local AMOUNT_COLUMN_KEYS = {
	Solo = "OPTIONS_SCOPE_SOLO",
	Group = "OPTIONS_SCOPE_GROUP",
	Raid = "OPTIONS_SCOPE_RAID",
	Battleground = "OPTIONS_SCOPE_BATTLEGROUND",
}

--[[
	"Added" plus what the player's side of the window holds, read from the window
	itself so a stack dragged in by hand or conjured mid-trade counts too, in green,
	or in red with the first short note, with a gray line under it naming the
	amounts column and the partner's class. With the window empty: the trade-wide
	note, else the first item the fill held back, in gray.
]]
function ns.RefreshTradeStatus()
	local trade = ns.State.Trade
	if not (trade.Active and ns.TradeUI) then
		return
	end

	local totals, order = {}, {}
	for slot = 1, MAX_TRADABLE_ITEMS do
		local link = GetTradePlayerItemLink(slot)
		local _, _, slotCount = GetTradePlayerItemInfo(slot)
		local itemId = link and tonumber(link:match("item:(%d+)"))
		if itemId and slotCount and slotCount > 0 then
			if not totals[itemId] then
				order[#order + 1] = itemId
				totals[itemId] = 0
			end
			totals[itemId] = totals[itemId] + slotCount
		end
	end

	local text, kind, amountsText
	if #order > 0 then
		local parts = {}
		for _, itemId in ipairs(order) do
			parts[#parts + 1] = format(L["FORMAT_ITEM_COUNT"], StatusItemName(itemId), totals[itemId])
		end
		text = format(L["TRADE_STATUS_ADDED"], ns.JoinList(parts))
		local short = FirstInItemOrder(trade.ShortNotes)
		if short then
			text = text .. " " .. short
		end
		kind = short and "short" or "done"
		local className = trade.Class and ns.GetClassName(trade.Class)
		if className then
			local column = ns.GetAmountColumn(trade.Party)
			amountsText = format(L["TRADE_STATUS_AMOUNTS"], L[AMOUNT_COLUMN_KEYS[column]], className)
		end
	else
		text = trade.Note or FirstInItemOrder(trade.HoldReasons)
		kind = "held"
	end
	trade.Status = text
	ns.TradeUI:SetStatus(text, kind, amountsText)
	ns.TradeUI:SetClearEnabled(#order > 0)
end

function ns.ResetTradeStatus(note)
	local trade = ns.State.Trade
	trade.Note = note
	wipe(trade.HoldReasons)
	wipe(trade.ShortNotes)
end

-- Whether the status line is waiting on this item's name, for the Diagnostic Tools event log.
function ns.IsTradeStatusNamePending(itemId)
	return pendingNames[itemId] ~= nil
end

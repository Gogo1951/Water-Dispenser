local _, ns = ...

-- luacheck: read globals GetCursorPosition UISpecialFrames

local GetClientHeader = ns.GetDiagnosticClientHeader

--------------------------------------------------------------------------------
-- API Endpoints
--------------------------------------------------------------------------------

--[[
	Existence and shape checks only: read-only, no side effects, no protected
	calls. One row per API Water Dispenser calls or guards, wherever it lives.

	Each tooltip hook has a modern and a fallback row, and a client takes only one
	of the two paths, so one half of each pair failing is the report working. The
	Inventory Tooltips report names the path each hook took.
]]
ns.DIAGNOSTIC_API_CHECKS = {
	-- { label, testFunction }
	{
		"C_Container.GetContainerNumSlots",
		function()
			return type(C_Container) == "table" and type(C_Container.GetContainerNumSlots) == "function"
		end,
	},
	{
		"C_Container.GetContainerItemInfo",
		function()
			return type(C_Container) == "table" and type(C_Container.GetContainerItemInfo) == "function"
		end,
	},
	{
		"C_Container.PickupContainerItem",
		function()
			return type(C_Container) == "table" and type(C_Container.PickupContainerItem) == "function"
		end,
	},
	{
		-- Portioning rests on these: without a split that honors its count, the fill can only hand over whole bag slots.
		"C_Container.SplitContainerItem",
		function()
			return type(C_Container) == "table" and type(C_Container.SplitContainerItem) == "function"
		end,
	},
	{
		"GetCursorInfo",
		function()
			return type(GetCursorInfo) == "function"
		end,
	},
	{
		"CursorHasItem",
		function()
			return type(CursorHasItem) == "function"
		end,
	},
	{
		"ClearCursor",
		function()
			return type(ClearCursor) == "function"
		end,
	},
	{
		"C_Item.GetItemCount",
		function()
			return type(C_Item) == "table" and type(C_Item.GetItemCount) == "function"
		end,
	},
	{
		"C_PartyInfo.GetLootMethod",
		function()
			return type(C_PartyInfo) == "table" and type(C_PartyInfo.GetLootMethod) == "function"
		end,
	},
	{
		"TradeFrame_GetAvailableSlot",
		function()
			return type(TradeFrame_GetAvailableSlot) == "function"
		end,
	},
	{
		"ClickTradeButton",
		function()
			return type(ClickTradeButton) == "function"
		end,
	},
	{
		"MAX_TRADABLE_ITEMS",
		function()
			return MAX_TRADABLE_ITEMS ~= nil
		end,
	},
	{
		"GetTradePlayerItemLink",
		function()
			return type(GetTradePlayerItemLink) == "function"
		end,
	},
	{
		"GetTradePlayerItemInfo",
		function()
			return type(GetTradePlayerItemInfo) == "function"
		end,
	},
	-- A partner's item in their window takes ours back out once; without it the fill never steps aside.
	{
		"GetTradeTargetItemLink",
		function()
			return type(GetTradeTargetItemLink) == "function"
		end,
	},
	{
		"UnitIsInMyGuild",
		function()
			return type(UnitIsInMyGuild) == "function"
		end,
	},
	{
		"GetMacroIndexByName",
		function()
			return type(GetMacroIndexByName) == "function"
		end,
	},
	{
		"CreateMacro",
		function()
			return type(CreateMacro) == "function"
		end,
	},
	{
		"EditMacro",
		function()
			return type(EditMacro) == "function"
		end,
	},
	{
		"DeleteMacro",
		function()
			return type(DeleteMacro) == "function"
		end,
	},
	{
		"C_ChatInfo.RegisterAddonMessagePrefix",
		function()
			return type(C_ChatInfo) == "table" and type(C_ChatInfo.RegisterAddonMessagePrefix) == "function"
		end,
	},
	{
		"C_ChatInfo.SendAddonMessage",
		function()
			return type(C_ChatInfo) == "table" and type(C_ChatInfo.SendAddonMessage) == "function"
		end,
	},
	{
		"TooltipDataProcessor.AddTooltipPostCall (modern tooltip path)",
		function()
			return type(TooltipDataProcessor) == "table" and type(TooltipDataProcessor.AddTooltipPostCall) == "function"
		end,
	},
	{
		"GameTooltip:SetBagItem (fallback bag tooltip path; the lockbox check on every client)",
		function()
			return type(GameTooltip) == "table" and type(GameTooltip.SetBagItem) == "function"
		end,
	},
	-- Offer Lockboxes to Rogues: without LOCKED no bag slot matches and no lockbox is offered.
	{
		"TRADE_ENCHANT_SLOT",
		function()
			return type(TRADE_ENCHANT_SLOT) == "number"
		end,
	},
	{
		"LOCKED",
		function()
			return type(LOCKED) == "string"
		end,
	},
	{
		"GameTooltip OnTooltipSetItem script (fallback bag tooltip path)",
		function()
			return GameTooltip:HasScript("OnTooltipSetItem") and true or false
		end,
	},
	{
		"GameTooltip OnTooltipSetUnit script (fallback unit tooltip path)",
		function()
			return GameTooltip:HasScript("OnTooltipSetUnit") and true or false
		end,
	},
	{
		"Enum.TooltipDataType.Unit / .Item (modern tooltip path)",
		function()
			return type(Enum) == "table"
				and type(Enum.TooltipDataType) == "table"
				and Enum.TooltipDataType.Unit ~= nil
				and Enum.TooltipDataType.Item ~= nil
		end,
	},
	{
		"hooksecurefunc",
		function()
			return type(hooksecurefunc) == "function"
		end,
	},
	{
		"GameTooltip:GetUnit",
		function()
			return type(GameTooltip) == "table" and type(GameTooltip.GetUnit) == "function"
		end,
	},
	{
		"Settings.OpenToCategory",
		function()
			return type(Settings) == "table" and type(Settings.OpenToCategory) == "function"
		end,
	},
	{
		"C_Timer.NewTimer",
		function()
			return type(C_Timer) == "table" and type(C_Timer.NewTimer) == "function"
		end,
	},
	{
		"C_Timer.After",
		function()
			return type(C_Timer) == "table" and type(C_Timer.After) == "function"
		end,
	},
	{
		"C_AddOns.GetAddOnMetadata",
		function()
			return type(C_AddOns) == "table" and type(C_AddOns.GetAddOnMetadata) == "function"
		end,
	},
	{
		"issecretvalue",
		function()
			return type(issecretvalue) == "function"
		end,
	},
	-- ns.IsInCombat: every fill, conjure button, broadcast and macro update stands down on it.
	{
		"InCombatLockdown",
		function()
			return type(InCombatLockdown) == "function"
		end,
	},
	-- ns.GetGroupChatChannel asks for instance groups first; without it every group would read as instance chat.
	{
		"LE_PARTY_CATEGORY_INSTANCE",
		function()
			return LE_PARTY_CATEGORY_INSTANCE ~= nil
		end,
	},
	-- The master-loot hold indexes this on every trade opened inside an instance.
	{
		"Enum.LootMethod.Masterlooter",
		function()
			return type(Enum) == "table" and type(Enum.LootMethod) == "table" and Enum.LootMethod.Masterlooter ~= nil
		end,
	},
	-- The trade panel anchors to it on every TRADE_SHOW.
	{
		"TradeFrame",
		function()
			return type(TradeFrame) == "table"
		end,
	},
	-- Groupmate tooltips match a sender to a groupmate through it, falling back to GetRealmName when it returns nil.
	{
		"GetNormalizedRealmName",
		function()
			return type(GetNormalizedRealmName) == "function"
		end,
	},
	{
		"GetRealmName",
		function()
			return type(GetRealmName) == "function"
		end,
	},
	-- Guarded in ns.GetClassName; the Dispensed Items grid sorts and labels classes by it.
	{
		"LOCALIZED_CLASS_NAMES_MALE",
		function()
			return type(LOCALIZED_CLASS_NAMES_MALE) == "table"
		end,
	},
	-- Every bag walk runs from BACKPACK_CONTAINER to ns.LAST_BAG_INDEX, which falls back to 4 without NUM_BAG_SLOTS.
	{
		"BACKPACK_CONTAINER",
		function()
			return type(BACKPACK_CONTAINER) == "number"
		end,
	},
	{
		"NUM_BAG_SLOTS",
		function()
			return type(NUM_BAG_SLOTS) == "number"
		end,
	},
	-- Data/Flavor.lua reads both on Classic Era to pick the Season of Discovery data folder.
	{
		"C_Seasons.GetActiveSeason",
		function()
			return type(C_Seasons) == "table" and type(C_Seasons.GetActiveSeason) == "function"
		end,
	},
	{
		"Enum.SeasonID.SeasonOfDiscovery",
		function()
			return type(Enum) == "table" and type(Enum.SeasonID) == "table" and Enum.SeasonID.SeasonOfDiscovery ~= nil
		end,
	},
	-- The Inventory Tooltips and Announcement Macro reports read these.
	{
		"C_ChatInfo.IsAddonMessagePrefixRegistered",
		function()
			return type(C_ChatInfo) == "table" and type(C_ChatInfo.IsAddonMessagePrefixRegistered) == "function"
		end,
	},
	{
		"GetMacroInfo",
		function()
			return type(GetMacroInfo) == "function"
		end,
	},
	{
		"GetNumMacros",
		function()
			return type(GetNumMacros) == "function"
		end,
	},
	{
		"MAX_CHARACTER_MACROS",
		function()
			return type(MAX_CHARACTER_MACROS) == "number"
		end,
	},
	--[[
		The mini-map menu's reads (Features/Minimap-Menu.lua and Menu-Kit.lua): the
		cursor position that keeps it open while hovered, the quality color an item
		row shows, the Escape list it joins, and the Shift key its clicks read.
		Without the cursor read the menu closes the moment it opens.
	]]
	{
		"GetCursorPosition",
		function()
			return type(GetCursorPosition) == "function"
		end,
	},
	{
		"GameTooltip.SetItemByID",
		function()
			return type(GameTooltip) == "table" and type(GameTooltip.SetItemByID) == "function"
		end,
	},
	{
		"C_Item.GetItemQualityColor",
		function()
			return type(C_Item) == "table" and type(C_Item.GetItemQualityColor) == "function"
		end,
	},
	{
		"UISpecialFrames",
		function()
			return type(UISpecialFrames) == "table"
		end,
	},
	{
		"IsShiftKeyDown",
		function()
			return type(IsShiftKeyDown) == "function"
		end,
	},
}

--------------------------------------------------------------------------------
-- Event Log
--------------------------------------------------------------------------------

-- The add-on's own example reports, appended to the shared Event Log intro.
ns.DIAGNOSTIC_EVENT_EXAMPLES = "Best for 'the trade window didn't fill' or 'the macro didn't update' reports."

--[[
	BAG_UPDATE is the one sustained firehose the add-on registers: it fires per slot
	change, where BAG_UPDATE_DELAYED (once per settle) is kept. The fill writes back
	the BAG_UPDATE firings it acts on, and its own PLACE, SHAPE, FILL and SPLIT
	steps, through ns:LogEventNow.
]]
ns.DIAGNOSTIC_EVENT_EXCLUDE = {
	BAG_UPDATE = true,
}

--[[
	Events classified per firing by an id, through the same lookups the live handlers
	make. GET_ITEM_INFO_RECEIVED fires once per item the client loads, hundreds of
	times while Validate Data or a bag add-on runs; the add-on acts only on the names
	the Dispensed Items panel or the trade status line is waiting on.
	UNIT_SPELLCAST_SUCCEEDED fires on every one of the player's casts; the fill acts
	only on a conjure spell.
]]
ns.DIAGNOSTIC_MESSAGE_EVENTS = {
	GET_ITEM_INFO_RECEIVED = {
		id = 1,
		correlates = function(itemId)
			return ns.IsItemNamePending(itemId) or ns.IsTradeStatusNamePending(itemId)
		end,
	},
	UNIT_SPELLCAST_SUCCEEDED = {
		id = 3,
		correlates = function(spellId)
			return ns.SPELL_TO_COLLECTION[spellId] ~= nil
		end,
	},
}

--[[
	CHAT_MSG_ADDON carries every add-on's traffic in the group, and in a raid the boss
	mods and meters alone would push everything else out of the buffer. Its id is a
	string prefix, which the id filter can't classify, so it is gated on the handler's
	own prefix test.
]]
ns.DIAGNOSTIC_GATED_EVENTS = {
	CHAT_MSG_ADDON = {
		reason = "another add-on's message",
		acts = function(prefix)
			return not ns.IsSecretValue(prefix) and prefix == ns.ADDON_MESSAGE_PREFIX
		end,
	},
}

--------------------------------------------------------------------------------
-- Report Helpers
--------------------------------------------------------------------------------

-- Plain text for a report line: pipes escaped so a link pastes as text rather than a clickable swatch.
local function Plain(value)
	return (tostring(value):gsub("|", "||"))
end

local function YesNo(value)
	return value and "yes" or "no"
end

local function ConfiguredKeys()
	local keys = {}
	local items = ns.db and ns.db.profile.Items
	if not items then
		return keys
	end
	for _, key in ipairs(ns.BUILTIN_ORDER) do
		if items[key] then
			keys[#keys + 1] = key
		end
	end
	local custom = {}
	for key in pairs(items) do
		if not ns.COLLECTION_META[key] then
			custom[#custom + 1] = key
		end
	end
	table.sort(custom, function(a, b)
		return tostring(a) < tostring(b)
	end)
	for _, key in ipairs(custom) do
		keys[#keys + 1] = key
	end
	return keys
end

--[[
	Every carried slot holding a collection item or a configured user item, read
	straight from the bags. Never through ns.ScanInventory: it moves the baseline
	the fill compares against, so the next bag update would read no change and
	skip its refill.
]]
local function ReadTrackedBags()
	local items, order = {}, {}
	local configured = ns.db and ns.db.profile.Items or {}
	for bag = BACKPACK_CONTAINER, ns.LAST_BAG_INDEX do
		local slots = C_Container.GetContainerNumSlots(bag) or 0
		for slot = 1, slots do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			local itemId = info and info.itemID
			if itemId and (ns.ITEM_TO_COLLECTION[itemId] or configured[itemId] ~= nil) then
				local item = items[itemId]
				if not item then
					local name, _, _, _, minLevel, _, _, maxStack = C_Item.GetItemInfo(itemId)
					item = {
						Id = itemId,
						Name = name,
						Collection = ns.ITEM_TO_COLLECTION[itemId],
						Rank = ns.ITEM_RANK[itemId],
						Level = ns.ITEM_LEVEL[itemId] or minLevel,
						MaxStack = maxStack,
						Slots = {},
					}
					items[itemId] = item
					order[#order + 1] = itemId
				end
				item.Slots[#item.Slots + 1] = {
					Bag = bag,
					Slot = slot,
					Count = info.stackCount or 0,
					Locked = info.isLocked and true or false,
					Bound = info.isBound and true or false,
				}
			end
		end
	end
	table.sort(order)
	return items, order
end

--------------------------------------------------------------------------------
-- Trade & Fill
--------------------------------------------------------------------------------

local function PickScope(trade)
	if trade.Active and trade.Party then
		return IsInRaid() and "Raid" or "Group"
	end
	return "Solo"
end

local function AppendPlayer(lines)
	local _, classToken = UnitClass("player")
	lines[#lines + 1] = string.format("Player: %s level %s", tostring(classToken), tostring(UnitLevel("player")))
	lines[#lines + 1] = "In combat: " .. YesNo(InCombatLockdown())
	local cursorType, cursorId = GetCursorInfo()
	lines[#lines + 1] = "Cursor: "
		.. (cursorType and string.format("%s %s", tostring(cursorType), tostring(cursorId)) or "(empty)")
	local inInstance, instanceType = IsInInstance()
	lines[#lines + 1] = string.format("In instance: %s (%s)", YesNo(inInstance), tostring(instanceType))
	lines[#lines + 1] = string.format(
		"Group: %s, chat channel %s",
		IsInRaid() and "raid" or (IsInGroup() and "party" or "none"),
		tostring(ns.GetGroupChatChannel())
	)
end

local function AppendSettings(lines, trade)
	local db = ns.db and ns.db.profile
	if not db then
		lines[#lines + 1] = "Settings: (database not initialized)"
		return
	end
	lines[#lines + 1] = string.format(
		"Settings: Dispense=%s DispenseSolo=%s DispenseGroup=%s DispenseRaid=%s",
		tostring(db.Dispense),
		tostring(db.DispenseSolo),
		tostring(db.DispenseGroup),
		tostring(db.DispenseRaid)
	)
	lines[#lines + 1] = string.format(
		"Settings: HoldForMasterLoot=%s MissingStackWarnings=%s CombatNotifications=%s",
		tostring(db.HoldForMasterLoot),
		tostring(db.MissingStackWarnings),
		tostring(db.CombatNotifications)
	)

	local okMethod, method, partyIndex, raidIndex = pcall(C_PartyInfo.GetLootMethod)
	if okMethod then
		lines[#lines + 1] = string.format(
			"Loot method: %s (party index %s, raid index %s)",
			tostring(method),
			tostring(partyIndex),
			tostring(raidIndex)
		)
	else
		lines[#lines + 1] = "Loot method: ERROR " .. Plain(method)
	end
	local okLooter, isLooter = pcall(ns.IsPlayerMasterLooter)
	lines[#lines + 1] = "Master looter: " .. (okLooter and YesNo(isLooter) or ("ERROR " .. Plain(isLooter)))
	local inInstance, instanceType = IsInInstance()
	local holds = db.HoldForMasterLoot
		and inInstance
		and (instanceType == "raid" or instanceType == "party")
		and okLooter
		and isLooter
	lines[#lines + 1] = "Master-loot hold would stop the automatic fill now: " .. YesNo(holds)

	local scope = PickScope(trade)
	lines[#lines + 1] = string.format(
		"Automatic fill for scope %s: %s",
		scope,
		YesNo(db.Dispense and db["Dispense" .. scope] and not holds)
	)
	local hasItems = ns.HasItemsForPlayer()
	local panelShown = ns.TradeUI and ns.TradeUI:IsShown()
	-- The panel needs both: its own switch, and an item on for this class.
	lines[#lines + 1] = "Trade Window Panel switch: TradeWindowPanel=" .. tostring(db.TradeWindowPanel)
	lines[#lines + 1] = "An item is on for this class (the trade panel shows): " .. YesNo(hasItems)
	lines[#lines + 1] = "Trade panel shown: " .. YesNo(panelShown)
	-- The panel attaches only at TRADE_SHOW, and its close button hides it, with the conjure buttons, until the next trade.
	if trade.Active and db.TradeWindowPanel and hasItems and not panelShown then
		lines[#lines + 1] = "  hidden mid-trade: closed with its close button, or no item was on when the trade opened"
	end
	-- Clear grays itself while the player's side of the window holds nothing.
	local clearButton = ns.TradeUI and ns.TradeUI.clearButton
	if clearButton then
		lines[#lines + 1] = "Clear button enabled: " .. YesNo(clearButton:IsEnabled())
	end
end

local function AppendTrade(lines, trade)
	if not trade.Active then
		lines[#lines + 1] = "Trade: no active trade window"
		return
	end
	lines[#lines + 1] = string.format(
		"Trade (captured): partner=%s class=%s (%s) level=%s grouped=%s guildmate=%s",
		Plain(trade.Partner),
		tostring(trade.Class),
		Plain(trade.ClassName),
		tostring(trade.Level),
		tostring(trade.Party and true or false),
		tostring(trade.Guild)
	)
	local liveLevel = UnitLevel("NPC")
	local _, liveClass = UnitClass("NPC")
	lines[#lines + 1] = string.format(
		"Trade (live): class=%s level=%s guildmate=%s",
		tostring(liveClass),
		tostring(liveLevel),
		tostring(UnitIsInMyGuild("NPC"))
	)
	if not liveLevel or liveLevel <= 0 then
		lines[#lines + 1] = "  Partner level unknown: the fill uses your level + 10"
	end
	lines[#lines + 1] = "Scope: " .. PickScope(trade) .. ", amount column " .. ns.GetAmountColumn(trade.Party)
	-- The trade-wide reason (automatic fill off, the window just cleared) the status line shows when the window is empty.
	lines[#lines + 1] = "Trade-wide note: " .. Plain(trade.Note or "none")
	lines[#lines + 1] = "Status line: " .. Plain(trade.Status)
	for _, field in ipairs({ "HoldReasons", "ShortNotes" }) do
		local keys = {}
		for key in pairs(trade[field] or {}) do
			keys[#keys + 1] = key
		end
		table.sort(keys, function(a, b)
			return tostring(a) < tostring(b)
		end)
		for _, key in ipairs(keys) do
			lines[#lines + 1] = string.format("  %s %s: %s", field, tostring(key), Plain(trade[field][key]))
		end
	end
	lines[#lines + 1] = "Refill waiting on a bag change (MissingStack): " .. tostring(ns.State.MissingStack)
	-- After a step-aside only Fill Trade Window puts items back; a bag update or a conjure doesn't.
	local gates = ns.GetTradeGates()
	lines[#lines + 1] = string.format(
		"Stepped aside for the partner's item: %s (holding off until Fill: %s)",
		YesNo(gates.StepAsideDone),
		YesNo(gates.SteppedAside)
	)
	lines[#lines + 1] = "Window (your side):"
	local any = false
	for slot = 1, MAX_TRADABLE_ITEMS do
		local link = GetTradePlayerItemLink(slot)
		local _, _, count = GetTradePlayerItemInfo(slot)
		if link then
			any = true
			lines[#lines + 1] = string.format("  slot %d: %s x%s", slot, Plain(link), tostring(count))
		end
	end
	if not any then
		lines[#lines + 1] = "  (empty)"
	end
end

local function AppendFillState(lines)
	local state = ns.GetFillState()
	lines[#lines + 1] = string.format("Fill moves this trade: %d of %d", state.MovesThisTrade, state.MaxMovesPerTrade)
	local keys = {}
	for key in pairs(state.MovesPerItem) do
		keys[#keys + 1] = key
	end
	for key in pairs(state.SettlingSeconds) do
		if not state.MovesPerItem[key] then
			keys[#keys + 1] = key
		end
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	for _, key in ipairs(keys) do
		local settling = state.SettlingSeconds[key]
		lines[#lines + 1] = string.format(
			"  %s: moves %d of %d, last shape %s%s",
			tostring(key),
			state.MovesPerItem[key] or 0,
			state.MaxMovesPerItem,
			tostring(state.LastShape[key] or "none"),
			settling and string.format(", settling %.1fs", settling) or ""
		)
	end
	local placed = {}
	for itemId in pairs(state.Placed) do
		placed[#placed + 1] = itemId
	end
	table.sort(placed)
	for _, itemId in ipairs(placed) do
		local entry = state.Placed[itemId]
		lines[#lines + 1] = string.format("  placed item %d: %d slot(s), %d item(s)", itemId, entry.Slots, entry.Items)
	end
	lines[#lines + 1] = "Conjure waiting to be placed: "
		.. (#state.ConjureWatch > 0 and table.concat(state.ConjureWatch, ", ") or "none")
end

--[[
	The fill's LOCKED test (IsLockedBagItem, Features/Dispenser.lua) on a tooltip of
	its own: the fill reads its lines by global name, so sharing it would redirect them.
]]
local LOCKBOX_SCAN_TOOLTIP_NAME = "WaterDispenserDiagnosticsLockboxTooltip"
local lockboxScanTooltip

local function ReadsLocked(bag, slot)
	if not lockboxScanTooltip then
		lockboxScanTooltip = CreateFrame("GameTooltip", LOCKBOX_SCAN_TOOLTIP_NAME, nil, "GameTooltipTemplate")
	end
	lockboxScanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
	lockboxScanTooltip:ClearLines()
	lockboxScanTooltip:SetBagItem(bag, slot)
	local locked = false
	for index = 2, lockboxScanTooltip:NumLines() do
		local line = _G[LOCKBOX_SCAN_TOOLTIP_NAME .. "TextLeft" .. index]
		if line and line:GetText() == LOCKED then
			locked = true
			break
		end
	end
	lockboxScanTooltip:Hide()
	return locked
end

--[[
	"My rogue friend got no lockbox". The offer runs once per trade inside a fill
	pass, so a stood-down fill offers none until Fill is pressed.
]]
local function AppendLockbox(lines, trade)
	local db = ns.db and ns.db.profile or {}
	lines[#lines + 1] = string.format(
		"Lockbox for rogues: LockboxForRogues=%s Dispense=%s",
		tostring(db.LockboxForRogues),
		tostring(db.Dispense)
	)
	lines[#lines + 1] = "  this trade's lockbox pass already ran: " .. YesNo(ns.GetTradeGates().LockboxDone)
	local slotIndex = TRADE_ENCHANT_SLOT or 7
	if trade.Active then
		lines[#lines + 1] = string.format(
			"  partner is a rogue: %s (captured class %s)",
			YesNo(trade.Class == "ROGUE"),
			tostring(trade.Class)
		)
		local link = GetTradePlayerItemLink(slotIndex)
		lines[#lines + 1] = string.format(
			"  Will not be traded slot %d: %s",
			slotIndex,
			link and (Plain(link) .. " (taken, so no lockbox goes in)") or "(empty)"
		)
	else
		lines[#lines + 1] = string.format("  Will not be traded slot %d: (no active trade window)", slotIndex)
	end
	lines[#lines + 1] = string.format("  Locked tooltip text: %s", Plain(LOCKED or "MISSING"))

	local found = {}
	for bag = BACKPACK_CONTAINER, ns.LAST_BAG_INDEX do
		for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			if info and ReadsLocked(bag, slot) then
				found[#found + 1] = string.format(
					"%d:%d %s %s x%d%s",
					bag,
					slot,
					tostring(info.itemID),
					Plain(C_Item.GetItemInfo(info.itemID) or "(not loaded)"),
					info.stackCount or 0,
					info.isLocked and " (slot locked, skipped)" or ""
				)
			end
		end
	end
	lines[#lines + 1] = "  bag slots reading Locked (the first unlocked one goes in): "
		.. (#found > 0 and table.concat(found, "; ") or "none")
end

--[[
	ns.GetItemCount's answer without its write: that call fills an older item's
	Battleground column into the saved profile, which a report never does. An
	unstored column reads Raid capped at one stack once the stack size is known,
	as the fill would write it, else Raid alone.
]]
local function ReadItemCount(key, itemConfig, column, class)
	if column == "Battleground" and itemConfig.Battleground == nil then
		local raid = tonumber(itemConfig.Raid and itemConfig.Raid[class]) or 0
		local stack = ns.GetItemStackSize(key)
		return stack and math.min(raid, stack) or raid
	end
	local counts = itemConfig[column]
	return (counts and counts[class]) or 0
end

local function BattlegroundColumnState(key, itemConfig)
	if itemConfig.Battleground ~= nil then
		return "stored"
	end
	local stack = ns.GetItemStackSize(key)
	if stack then
		return string.format("not stored yet, the next battleground trade writes Raid capped at %d", stack)
	end
	return "not stored yet, reads Raid until the item's stack size loads"
end

local function AppendItems(lines, trade)
	local items = ns.db and ns.db.profile.Items
	if not items then
		return
	end
	local scope = ns.GetAmountColumn(trade.Active and trade.Party)
	lines[#lines + 1] = "Configured items (amounts from the " .. scope .. " column):"
	for _, key in ipairs(ConfiguredKeys()) do
		local itemConfig = items[key]
		lines[#lines + 1] = string.format(
			"  %s: active=%s distribute=%s (allowed now: %s) guildiesOnly=%s factorLevel=%s reserve=%d sessionCap=%s",
			Plain(ns.GetItemConfigName(key) or key),
			YesNo(ns.IsItemActiveForPlayer(itemConfig)),
			ns.NormalizeDistribute(itemConfig.Distribute),
			YesNo(ns.IsItemDistributableNow(itemConfig)),
			YesNo(itemConfig.GuildiesOnly),
			YesNo(itemConfig.FactorLevel),
			ns.GetItemReserve(itemConfig),
			tostring(ns.GetItemSessionCap(itemConfig) or "off")
		)
		local counts = {}
		for _, class in ipairs(ns.CLASSES) do
			counts[#counts + 1] = class .. "=" .. tostring(ReadItemCount(key, itemConfig, scope, class))
		end
		lines[#lines + 1] = string.format("    %s counts: %s", scope, table.concat(counts, " "))
		lines[#lines + 1] = "    Battleground column: " .. BattlegroundColumnState(key, itemConfig)
		if trade.Active then
			lines[#lines + 1] = string.format(
				"    for this partner: allowed=%s, count for %s=%s",
				YesNo(ns.IsItemAllowedForPartner(itemConfig, trade.Guild)),
				tostring(trade.Class),
				tostring(ReadItemCount(key, itemConfig, scope, trade.Class))
			)
			local cap = ns.GetItemSessionCap(itemConfig)
			if cap and trade.Partner then
				local given = ns.GivenThisSession(key, trade.Partner)
				lines[#lines + 1] =
					string.format("    given this session: %d of %d, %d left", given, cap, math.max(0, cap - given))
			end
		end
	end
end

local function AppendBags(lines, trade)
	lines[#lines + 1] =
		string.format("Bags: carried 0 to %s (NUM_BAG_SLOTS=%s)", tostring(ns.LAST_BAG_INDEX), tostring(NUM_BAG_SLOTS))
	local items, order = ReadTrackedBags()
	if #order == 0 then
		lines[#lines + 1] = "  (no collection or configured items carried)"
	end
	for _, itemId in ipairs(order) do
		local item = items[itemId]
		local slots = {}
		for _, entry in ipairs(item.Slots) do
			slots[#slots + 1] = string.format(
				"%d:%d x%d%s%s",
				entry.Bag,
				entry.Slot,
				entry.Count,
				entry.Locked and " locked" or "",
				entry.Bound and " bound" or ""
			)
		end
		lines[#lines + 1] = string.format(
			"  %d %s: collection=%s rank=%s useLevel=%s maxStack=%s",
			itemId,
			Plain(item.Name or "(not loaded)"),
			tostring(item.Collection or "-"),
			tostring(item.Rank or "-"),
			tostring(item.Level),
			tostring(item.MaxStack or "(uncached)")
		)
		lines[#lines + 1] = "    " .. table.concat(slots, ", ")
	end

	-- Mirrors the fill's rank choice (UsableRankEntries): usable ranks best first, else the lowest held.
	local levelLimit = trade.Active and trade.Level or ((UnitLevel("player") or 0) + 10)
	lines[#lines + 1] = string.format("Ranks for level %d%s:", levelLimit, trade.Active and "" or " (your level + 10)")
	for _, key in ipairs(ns.BUILTIN_ORDER) do
		local held, usable = {}, {}
		local best, lowest
		for _, itemId in ipairs(order) do
			local item = items[itemId]
			if item.Collection == key then
				held[#held + 1] = item
				if not best or (item.Rank or 0) > (best.Rank or 0) then
					best = item
				end
				if not lowest or (item.Level or 0) < (lowest.Level or 0) then
					lowest = item
				end
				if (item.Level or 0) <= levelLimit then
					usable[#usable + 1] = item
				end
			end
		end
		table.sort(usable, function(a, b)
			return (a.Rank or 0) > (b.Rank or 0)
		end)
		local start = usable[1] or lowest
		local usableIds = {}
		for _, item in ipairs(usable) do
			usableIds[#usableIds + 1] = tostring(item.Id)
		end
		lines[#lines + 1] = string.format(
			"  %s: held %d rank(s), best %s, usable %s, fill starts from %s",
			key,
			#held,
			best and tostring(best.Id) or "none",
			#usableIds > 0 and table.concat(usableIds, ", ") or "none",
			start and (tostring(start.Id) .. (usable[1] and "" or " (lowest held, none usable)")) or "nothing held"
		)
	end
end

-- "I opened a trade and nothing went in". Reads only.
function ns:BuildTradeFillReport()
	local lines = { GetClientHeader(), "" }
	local trade = ns.State.Trade
	AppendPlayer(lines)
	lines[#lines + 1] = ""
	AppendSettings(lines, trade)
	lines[#lines + 1] = ""
	AppendTrade(lines, trade)
	lines[#lines + 1] = ""
	AppendFillState(lines)
	lines[#lines + 1] = ""
	AppendLockbox(lines, trade)
	lines[#lines + 1] = ""
	AppendItems(lines, trade)
	lines[#lines + 1] = ""
	AppendBags(lines, trade)
	return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Conjure & Restack
--------------------------------------------------------------------------------

-- By path, not by reference, so a table this client's data never built reports as missing instead of erroring.
local function ResolveTable(path)
	local value = ns
	for key in path:gmatch("[^.]+") do
		if type(value) ~= "table" then
			return nil
		end
		value = value[key]
	end
	return type(value) == "table" and value or nil
end

--[[
	The spell tables the add-on reads, named by their path on ns so no spell ID
	lives in this file: each built-in collection's Spells ([spellId] = rank), then
	the Improved Healthstone talent, an array ranked by position (IdFrom = "value").
]]
ns.DIAGNOSTIC_SPELLS = {}
for _, key in ipairs(ns.BUILTIN_ORDER) do
	ns.DIAGNOSTIC_SPELLS[#ns.DIAGNOSTIC_SPELLS + 1] = { Label = key, Path = "COLLECTIONS." .. key .. ".Spells" }
end
ns.DIAGNOSTIC_SPELLS[#ns.DIAGNOSTIC_SPELLS + 1] =
	{ Label = "Improved Healthstone", Path = "HEALTHSTONE_TALENT_SPELLS", IdFrom = "value" }

local function AppendSpells(lines)
	lines[#lines + 1] = "Spells (known = ns.IsSpellLearned, the add-on's own test):"
	for _, entry in ipairs(ns.DIAGNOSTIC_SPELLS) do
		local spells = ResolveTable(entry.Path)
		if not spells then
			lines[#lines + 1] = string.format("  %s: TABLE MISSING (%s)", entry.Label, entry.Path)
		else
			local rows = {}
			for key, value in pairs(spells) do
				if entry.IdFrom == "value" then
					rows[#rows + 1] = { Id = value, Rank = key }
				else
					rows[#rows + 1] = { Id = key, Rank = value }
				end
			end
			table.sort(rows, function(a, b)
				return a.Rank < b.Rank
			end)
			for _, row in ipairs(rows) do
				local items = ns.SPELL_TO_ITEMS[row.Id]
				local level = items and items[1] and ns.ITEM_LEVEL[items[1]]
				lines[#lines + 1] = string.format(
					"  %s rank %d: %d %s, known=%s%s",
					entry.Label,
					row.Rank,
					row.Id,
					Plain(C_Spell.GetSpellName(row.Id) or "(name not loaded, button hidden)"),
					YesNo(ns.IsSpellLearned(row.Id)),
					level and (", makes level " .. level) or ""
				)
			end
		end
	end
end

local function AppendConjureButtons(lines, trade)
	local db = ns.db and ns.db.profile or {}
	local buttons = ns.GetConjureButtonsState()
	lines[#lines + 1] = string.format(
		"Conjure buttons: ConjureButtons=%s Dispense=%s inCombat=%s tradeOpen=%s tradePanelShown=%s",
		tostring(db.ConjureButtons),
		tostring(db.Dispense),
		YesNo(InCombatLockdown()),
		YesNo(trade.Active),
		YesNo(ns.TradeUI and ns.TradeUI:IsShown())
	)
	lines[#lines + 1] = string.format(
		"  holder created=%s shown=%s, hide waiting for combat to end=%s",
		YesNo(buttons.HolderExists),
		YesNo(buttons.HolderShown),
		YesNo(buttons.PendingHide)
	)
	-- The holder is placed by Fill's screen position, and waits a frame at a time while Fill has none.
	local fill = ns.TradeUI and ns.TradeUI.fillButton
	local fillLeft, fillBottom = fill and fill:GetLeft(), fill and fill:GetBottom()
	lines[#lines + 1] = string.format(
		"  Fill button position: %s",
		(fillLeft and fillBottom) and string.format("%.0f, %.0f", fillLeft, fillBottom)
			or "none (the buttons wait for one before showing)"
	)
	local level = trade.Active and trade.Level or UnitLevel("player")
	lines[#lines + 1] =
		string.format("  rank each would cast for level %s%s:", tostring(level), trade.Active and "" or " (yours)")
	for _, key in ipairs(ns.BUILTIN_ORDER) do
		local row, fallback = ns.GetConjureSpell(key, level or 0)
		local shown = ns.conjureChoices[key]
		lines[#lines + 1] = string.format(
			"    %s: %s%s%s",
			key,
			row and tostring(row.SpellId) or "none known",
			fallback and " (lowest known, no rank fits)" or "",
			trade.Active and (shown and ", button shown" or ", no button") or ""
		)
		if ns.COLLECTION_META[key] and ns.COLLECTION_META[key].Unique then
			local carried = {}
			for itemId in pairs(ns.COLLECTIONS[key] and ns.COLLECTIONS[key].Items or {}) do
				local count = C_Item.GetItemCount(itemId)
				if count > 0 then
					carried[#carried + 1] = string.format("%d x%d", itemId, count)
				end
			end
			table.sort(carried)
			lines[#lines + 1] = "      carried (a carried tier is skipped): "
				.. (#carried > 0 and table.concat(carried, ", ") or "none")
		end
	end
end

local function AppendRestack(lines, trade)
	local db = ns.db and ns.db.profile or {}
	local inCombat = InCombatLockdown()
	local cursor = GetCursorInfo()
	local restack = ns.GetRestackState()
	lines[#lines + 1] = string.format(
		"Restack after a trade: RestackBags=%s Dispense=%s inCombat=%s tradeOpen=%s cursorHolding=%s",
		tostring(db.RestackBags),
		tostring(db.Dispense),
		YesNo(inCombat),
		YesNo(trade.Active),
		YesNo(cursor)
	)
	lines[#lines + 1] = string.format(
		"  would run now=%s, chain pending=%s, passes left=%s",
		YesNo(db.RestackBags and db.Dispense and not inCombat and not trade.Active and not cursor),
		YesNo(restack.TimerPending),
		tostring(restack.PassesLeft)
	)

	local partials = ns.CollectRestackPartials()
	local ids = {}
	for itemId in pairs(partials) do
		ids[#ids + 1] = itemId
	end
	table.sort(ids)
	lines[#lines + 1] = "  partial stacks it would merge:"
	if #ids == 0 then
		lines[#lines + 1] = "    none"
	end
	for _, itemId in ipairs(ids) do
		local slots = {}
		for _, entry in ipairs(partials[itemId]) do
			slots[#slots + 1] = string.format("%d:%d x%d", entry.Bag, entry.Slot, entry.Count)
		end
		local _, _, _, _, _, _, _, maxStack = C_Item.GetItemInfo(itemId)
		lines[#lines + 1] =
			string.format("    %d (stack %s): %s", itemId, tostring(maxStack), table.concat(slots, ", "))
	end

	-- What CollectPartials leaves out, so a stack that stayed loose says why.
	local items, order = ReadTrackedBags()
	local skipped = {}
	for _, itemId in ipairs(order) do
		local item = items[itemId]
		for _, entry in ipairs(item.Slots) do
			if entry.Locked then
				skipped[#skipped + 1] = string.format("%d at %d:%d (locked)", itemId, entry.Bag, entry.Slot)
			elseif not item.MaxStack then
				skipped[#skipped + 1] = string.format("%d at %d:%d (max stack uncached)", itemId, entry.Bag, entry.Slot)
			end
		end
	end
	lines[#lines + 1] = "  skipped: " .. (#skipped > 0 and table.concat(skipped, "; ") or "none")
end

-- "The conjure buttons never show" and "my water never got combined". Reads only.
function ns:BuildConjureRestackReport()
	local lines = { GetClientHeader(), "" }
	local trade = ns.State.Trade
	AppendConjureButtons(lines, trade)
	lines[#lines + 1] = ""
	AppendSpells(lines)
	lines[#lines + 1] = ""
	AppendRestack(lines, trade)
	return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Announcement Macro
--------------------------------------------------------------------------------

--[[
	"The - Dispenser macro is empty, missing or out of date". Building the would-be
	body scans the bags, so it is skipped while a trade is open: the fill compares
	against that scan.
]]
function ns:BuildAnnouncementReport()
	local lines = { GetClientHeader(), "" }
	local db = ns.db and ns.db.profile or {}
	local state = ns.GetAnnouncementState()
	lines[#lines + 1] = string.format(
		"Settings: Announcements.Enabled=%s Dispense=%s (off leaves the body empty)",
		tostring(db.Announcements and db.Announcements.Enabled),
		tostring(db.Dispense)
	)
	local savedClosing = db.Announcements and db.Announcements.Closing
	lines[#lines + 1] = string.format(
		"Send Messages In: %s (saved messageLanguage=%s)",
		ns.GetMessageLanguage(),
		tostring(db.messageLanguage)
	)
	lines[#lines + 1] = string.format("List sentence: %s", Plain(ns.GetAnnouncementLead()))
	lines[#lines + 1] = string.format(
		"Closing line (empty lets the list end the line): %s",
		savedClosing == nil and "nil" or ('"' .. Plain(savedClosing) .. '"')
	)
	lines[#lines + 1] = "  is this language's default: " .. YesNo(savedClosing == ns.GetDefaultClosing())
	lines[#lines + 1] = "In combat (updates wait for combat to end): " .. YesNo(InCombatLockdown())
	lines[#lines + 1] = string.format(
		"Channel: %s, so the body starts %q",
		tostring(ns.GetGroupChatChannel() or "none"),
		state.ChannelSlash
	)
	lines[#lines + 1] = "Raid marker: " .. ns.TARGET_MARKER
	lines[#lines + 1] = string.format(
		"Update: pending=%s heldForCombat=%s slotsFullWarningGiven=%s",
		YesNo(state.UpdatePending),
		YesNo(state.PendingCombatUpdate),
		YesNo(state.MacroFullWarned)
	)

	local _, perCharacter = GetNumMacros()
	lines[#lines + 1] =
		string.format("Character macros: %s of %s", tostring(perCharacter), tostring(MAX_CHARACTER_MACROS))

	lines[#lines + 1] = ""
	if state.Index and state.Index > 0 then
		local _, _, body = GetMacroInfo(state.Index)
		body = body or ""
		lines[#lines + 1] = string.format("Macro %q: slot %d", state.MacroName, state.Index)
		lines[#lines + 1] = string.format("  body (%d of %d bytes): %s", #body, ns.CHAT_MESSAGE_MAX_LENGTH, Plain(body))
		if state.LastMacroBody == nil then
			lines[#lines + 1] = "  matches the last body written: (nothing written this session)"
		else
			lines[#lines + 1] = "  matches the last body written: " .. YesNo(body == state.LastMacroBody)
		end
	else
		lines[#lines + 1] = string.format("Macro %q: does not exist", state.MacroName)
	end

	lines[#lines + 1] = ""
	if ns.State.Trade.Active then
		lines[#lines + 1] = "Would write: (skipped while a trade is open)"
	else
		local parts = ns.BuildAnnouncementParts()
		local body, kept, fullLength = "", 0, 0
		if parts then
			body, kept, fullLength = ns.BuildAnnouncementMacroBody(parts, state.ChannelSlash)
		end
		if body == "" then
			lines[#lines + 1] = "Would write: an empty body (nothing to give)"
		else
			lines[#lines + 1] = string.format(
				"Would write (%d of %d bytes, %d of %d item(s), %d bytes before shortening): %s",
				#body,
				ns.CHAT_MESSAGE_MAX_LENGTH,
				kept,
				#parts,
				fullLength,
				Plain(body)
			)
			lines[#lines + 1] = "  closing line too long even with one item, so the default closing goes out: "
				.. YesNo(ns.IsAnnouncementTooLong(savedClosing, parts, state.ChannelSlash))
		end
	end
	return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Inventory Tooltips
--------------------------------------------------------------------------------

local function ItemCounts(offer)
	local ids = {}
	for itemId in pairs(offer.Items) do
		ids[#ids + 1] = itemId
	end
	table.sort(ids)
	local parts = {}
	for _, itemId in ipairs(ids) do
		local item = offer.Items[itemId]
		parts[#parts + 1] = string.format(
			"%d %s x%d%s",
			itemId,
			Plain(C_Item.GetItemInfo(itemId) or "(not loaded, row skipped)"),
			item.Count,
			item.ShowQuantity and "" or " (quantity hidden)"
		)
	end
	return #parts > 0 and table.concat(parts, "; ") or "nothing"
end

--[[
	"A tooltip isn't listing what I or a groupmate has to give". A sender with no
	roster match arrived under a spelling the tooltip never looks up, which only
	shows side by side, so groupmates' names are printed on purpose.
]]
function ns:BuildInventoryTooltipsReport()
	local lines = { GetClientHeader(), "" }
	local db = ns.db and ns.db.profile or {}
	lines[#lines + 1] = string.format(
		"Settings: ShowInventoryTooltips=%s ShareInventory=%s ShowBagTooltips=%s Dispense=%s",
		tostring(db.ShowInventoryTooltips),
		tostring(db.ShareInventory),
		tostring(db.ShowBagTooltips),
		tostring(db.Dispense)
	)
	lines[#lines + 1] = "In combat (tooltip blocks are skipped): " .. YesNo(InCombatLockdown())
	lines[#lines + 1] = string.format(
		"Hooks: unit tooltip %s, bag tooltip %s, carried bags 0 to %s",
		ns.unitTooltipPath or "not hooked",
		ns.bagTooltipPath or "not hooked",
		tostring(ns.LAST_BAG_INDEX)
	)
	-- The bag tooltip's line needs both switches above, then an item configured and on for this class.
	local earning = {}
	local items = db.Items or {}
	for _, key in ipairs(ConfiguredKeys()) do
		if ns.IsItemActiveForPlayer(items[key]) then
			earning[#earning + 1] = Plain(ns.GetItemConfigName(key) or key)
		end
	end
	lines[#lines + 1] = "Items on for this class (bag tooltip line): "
		.. (#earning > 0 and table.concat(earning, ", ") or "none")

	local registered = "n/a"
	if C_ChatInfo and C_ChatInfo.IsAddonMessagePrefixRegistered then
		registered = YesNo(C_ChatInfo.IsAddonMessagePrefixRegistered(ns.ADDON_MESSAGE_PREFIX))
	end
	lines[#lines + 1] = string.format(
		"Channel: %s, prefix %s registered: %s",
		tostring(ns.GetGroupChatChannel() or "none (not grouped)"),
		ns.ADDON_MESSAGE_PREFIX,
		registered
	)

	local state = ns.GetGroupSparesState()
	lines[#lines + 1] = string.format(
		"Broadcast: pending=%s heldForCombat=%s rosterChangeHeldForCombat=%s",
		YesNo(state.BroadcastPending),
		YesNo(state.HeldForCombat),
		YesNo(state.RosterChangedInCombat)
	)
	lines[#lines + 1] = string.format(
		"Last sent on %s: %s",
		tostring(state.LastChannel or "-"),
		state.LastBroadcast and Plain(state.LastBroadcast:gsub("\n", " / ")) or "(nothing sent this session)"
	)

	local healthstoneRank = ns.HealthstoneTalentRank()
	local talentSpell = ns.HEALTHSTONE_TALENT_SPELLS and ns.HEALTHSTONE_TALENT_SPELLS[1]
	lines[#lines + 1] = string.format(
		"Improved Healthstone: rank sent %s, talent name %s",
		tostring(healthstoneRank or "n/a (not a warlock)"),
		Plain(talentSpell and C_Spell.GetSpellName(talentSpell) or "(not loaded, talent row skipped)")
	)

	lines[#lines + 1] = ""
	lines[#lines + 1] = "Your key: " .. Plain(state.OwnKey or "(unreadable)")
	local onRoster = {}
	lines[#lines + 1] = "Roster:"
	if #state.Roster == 0 then
		lines[#lines + 1] = "  (not grouped)"
	end
	for _, key in ipairs(state.Roster) do
		onRoster[key] = true
		if key ~= state.OwnKey then
			lines[#lines + 1] = string.format("  %s: heard %s", Plain(key), YesNo(state.Received[key]))
		end
	end

	local senders = {}
	for sender in pairs(state.Received) do
		senders[#senders + 1] = sender
	end
	table.sort(senders)
	lines[#lines + 1] = "Heard from:"
	if #senders == 0 then
		lines[#lines + 1] = "  (nobody)"
	end
	for _, sender in ipairs(senders) do
		local offer = state.Received[sender]
		lines[#lines + 1] = string.format(
			"  %s%s: %s%s",
			Plain(sender),
			onRoster[sender] and "" or " (no roster match)",
			ItemCounts(offer),
			offer.Talent and string.format(", healthstone talent %d", offer.Talent) or ""
		)
	end
	if #state.Partial > 0 then
		lines[#lines + 1] = "Still arriving: " .. Plain(table.concat(state.Partial, ", "))
	end
	return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Name Lookups
--------------------------------------------------------------------------------

local function SortedKeys(values)
	local keys = {}
	for key in pairs(values or {}) do
		keys[#keys + 1] = key
	end
	table.sort(keys)
	return keys
end

--[[
	Every game record the add-on names by ID, for the Localization tab's Game
	Names report: { constant, kind, id, lookup, request }. lookup is the exact
	call the add-on's features make and returns the client's name, or nil while
	the client has none; request asks the client for a record that loads late.
	Built from the data, so a new collection or rank is checked with nothing
	added here. The player's own Dispensed Items are named in the Trade & Fill
	report's item list.
]]
ns.DIAGNOSTIC_NAME_LOOKUPS = {}

local function AddLookup(constant, kind, id, lookup, request)
	ns.DIAGNOSTIC_NAME_LOOKUPS[#ns.DIAGNOSTIC_NAME_LOOKUPS + 1] =
		{ constant = constant, kind = kind, id = id, lookup = lookup, request = request }
end

local function AddItem(constant, itemId)
	AddLookup(constant, "item", itemId, function()
		return (C_Item.GetItemInfo(itemId))
	end, function()
		C_Item.RequestLoadItemDataByID(itemId)
	end)
end

local function AddSpell(constant, spellId)
	AddLookup(constant, "spell", spellId, function()
		return C_Spell.GetSpellName(spellId)
	end, function()
		C_Spell.RequestLoadSpellData(spellId)
	end)
end

for _, key in ipairs(ns.BUILTIN_ORDER) do
	local nameItemId = ns.COLLECTION_NAME_ITEM_ID[key]
	if nameItemId then
		-- The collection's label goes through ns.GetItemConfigName, whose Loading placeholder is not a name.
		AddLookup("COLLECTION_NAME_ITEM_ID." .. key, "item", nameItemId, function()
			if not C_Item.GetItemInfo(nameItemId) then
				return nil
			end
			return ns.GetItemConfigName(key)
		end, function()
			C_Item.RequestLoadItemDataByID(nameItemId)
		end)
	end
	local collection = ns.COLLECTIONS[key]
	if collection then
		for _, itemId in ipairs(SortedKeys(collection.Items)) do
			AddItem("COLLECTIONS." .. key .. ".Items", itemId)
		end
		for _, spellId in ipairs(SortedKeys(collection.Spells)) do
			AddSpell("COLLECTIONS." .. key .. ".Spells", spellId)
		end
	end
end
-- Only the first talent rank is ever named: it labels the healthstone row in a warlock's tooltip.
if ns.HEALTHSTONE_TALENT_SPELLS and ns.HEALTHSTONE_TALENT_SPELLS[1] then
	AddSpell("HEALTHSTONE_TALENT_SPELLS[1]", ns.HEALTHSTONE_TALENT_SPELLS[1])
end
-- ns.GetClassName falls back to the class token when the client has no name for it; that fallback reads NIL here.
for _, class in ipairs(ns.CLASSES) do
	AddLookup("CLASSES", "class", class, function()
		local name = ns.GetClassName(class)
		return name ~= class and name or nil
	end)
end

--------------------------------------------------------------------------------
-- Validate Data Sources
--------------------------------------------------------------------------------

--[[
	One entry per data file, and one report row per entry on the Data tab. Each
	entry's label is the table-name part of its file name, so ns.DataSourceFileName
	can name the file this client's folder built. Each source names the static
	table on ns and its kind. Ids are reached through rowId(key, row) over the
	table's pairs, or through collect(tbl) for a table not keyed by the id it
	holds, which returns { id, key, row } entries. dataColumns carries the shipped
	row's own values as { header, getter(key, row) }, so the export sets what the
	file says beside what the client says.

	COLLECTIONS nests its Items and Spells tables, and its label item, per built-in
	collection, so its sources walk the nesting and carry the collection key along.
]]
local function NameItemCollector(collections)
	local entries = {}
	for key, collection in pairs(collections) do
		if type(collection) == "table" and type(collection.NameItemId) == "number" then
			entries[#entries + 1] = { id = collection.NameItemId, key = key, row = collection }
		end
	end
	return entries
end

local function LabelItem()
	return "yes"
end

local function CollectionCollector(field)
	return function(collections)
		local entries = {}
		for key, collection in pairs(collections) do
			if type(collection) == "table" and type(collection[field]) == "table" then
				for id, row in pairs(collection[field]) do
					entries[#entries + 1] = { id = id, key = key, row = row }
				end
			end
		end
		return entries
	end
end

local function KeyValue(key)
	return key
end

local function RowValue(_, row)
	return row
end

local function RowField(position)
	return function(_, row)
		return type(row) == "table" and row[position] or nil
	end
end

ns.DIAGNOSTIC_DATA_SOURCES = {
	-- { label, sources = { { table, kind, rowId or collect, dataColumns } } }
	{
		label = "Collections",
		sources = {
			{
				table = "COLLECTIONS",
				kind = "item",
				collect = CollectionCollector("Items"),
				dataColumns = {
					{ "DATA_COLLECTION", KeyValue },
					{ "DATA_RANK", RowField(1) },
					{ "DATA_USE_LEVEL", RowField(2) },
					{ "DATA_HEAL", RowField(3) },
				},
			},
			{
				table = "COLLECTIONS",
				kind = "item",
				collect = NameItemCollector,
				dataColumns = {
					{ "DATA_COLLECTION", KeyValue },
					{ "DATA_LABEL_ITEM", LabelItem },
				},
			},
			{
				table = "COLLECTIONS",
				kind = "spell",
				collect = CollectionCollector("Spells"),
				dataColumns = {
					{ "DATA_COLLECTION", KeyValue },
					{ "DATA_RANK", RowValue },
				},
			},
			{
				table = "HEALTHSTONE_TALENT_SPELLS",
				kind = "spell",
				rowId = RowValue,
				dataColumns = { { "DATA_TALENT_RANK", KeyValue } },
			},
		},
	},
}

--------------------------------------------------------------------------------
-- Display Context
--------------------------------------------------------------------------------

--[[
	Answers "the mini-map button is gone / off-screen", "hovering the button
	shows nothing" and "the menu's Options row opens nothing" reports: screen size,
	UI scale, the button's saved placement, whether its menu loaded and is wired
	to the button, and whether the options panel registered. Read-only. The
	button is registered with LibDBIcon under ns.LOCALE_NAME, and its placement
	lives in the profile.
]]

-- True when Escape's list of frames to close holds the menu (Features/Minimap-Menu.lua).
local function MenuClosesOnEscape()
	local menuName = ns.LOCALE_NAME .. "Menu"
	for _, name in ipairs(type(UISpecialFrames) == "table" and UISpecialFrames or {}) do
		if name == menuName then
			return true
		end
	end
	return false
end

local function BuildDisplayContextReport()
	local lines = { GetClientHeader(), "" }

	local width, height = GetPhysicalScreenSize()
	lines[#lines + 1] = string.format("Physical screen size: %s x %s", tostring(width), tostring(height))
	lines[#lines + 1] = string.format("UIParent scale: %s", tostring(UIParent and UIParent:GetScale()))
	lines[#lines + 1] = string.format("uiScale CVar: %s", tostring(GetCVar("uiScale")))

	lines[#lines + 1] = ""
	local LDB = LibStub("LibDataBroker-1.1", true)
	local LibDBIcon = LibStub("LibDBIcon-1.0")
	local button = LibDBIcon:GetMinimapButton(ns.LOCALE_NAME)
	local broker = LDB and LDB:GetDataObjectByName(ns.LOCALE_NAME)
	-- Without the data object, login never registers a button.
	lines[#lines + 1] = string.format("Data broker object: %s", broker and "present" or "MISSING")
	lines[#lines + 1] = string.format("Minimap button registered: %s", tostring(LibDBIcon:IsRegistered(ns.LOCALE_NAME)))
	lines[#lines + 1] = string.format("Minimap button created: %s", button and "yes" or "no")
	if button then
		lines[#lines + 1] = string.format(
			"Minimap button shown: %s, visible: %s",
			tostring(button:IsShown() and true or false),
			tostring(button:IsVisible() and true or false)
		)
	end

	local minimap = ns.db and ns.db.profile.minimap
	if type(minimap) == "table" then
		lines[#lines + 1] = string.format("Minimap button hidden: %s", tostring(minimap.hide or false))
		lines[#lines + 1] = string.format("Minimap saved angle: %s", tostring(minimap.minimapPos))
	else
		lines[#lines + 1] = "Minimap saved position: (none yet)"
	end

	--[[
	    The menu opens from the data object's OnEnter through the menu's Show,
	    which returns early until the database is open; a TOC missing the menu's
	    files leaves ns.Menu nil and the hover does nothing. Left-Click opens and
	    closes the same menu, so it needs the menu too; no other click has a job.
	]]
	local menu = ns.Menu
	lines[#lines + 1] = ""
	lines[#lines + 1] = string.format(
		"Menu loaded: %s, database open: %s",
		(type(menu) == "table" and type(menu.Show) == "function") and "yes" or "MISSING",
		ns.db and "yes" or "no"
	)
	lines[#lines + 1] = string.format(
		"Button hover opens menu: %s, click runs menu clicks: %s",
		tostring(type(broker) == "table" and type(broker.OnEnter) == "function"),
		tostring(
			type(broker) == "table"
				and type(broker.OnClick) == "function"
				and type(menu) == "table"
				and type(menu.HandleClick) == "function"
		)
	)
	lines[#lines + 1] = string.format(
		"Menu open now: %s, closes on Escape: %s",
		tostring(type(ns.IsMenuShown) == "function" and ns.IsMenuShown() or false),
		tostring(MenuClosesOnEscape())
	)
	-- Dispense is the menu's own block, so More Features lists every other feature.
	local moreFeatures = 0
	for _, feature in ipairs(ns.FEATURES or {}) do
		if not feature.block then
			moreFeatures = moreFeatures + 1
		end
	end
	lines[#lines + 1] = string.format("More Features rows: %d", moreFeatures)

	-- The menu's Options row and /wd open options by the category captured at login, and are refused in combat.
	local frames = ns.optionsFrames
	lines[#lines + 1] = string.format(
		"Options panel registered: %s, category id: %s, in combat: %s",
		frames and "yes" or "no",
		tostring(frames and frames.categoryID),
		tostring(InCombatLockdown() and true or false)
	)

	--[[
	    Where a dragged position lives, link by link: LibDBIcon's drag handler
	    computes the angle with math.atan2 every frame and writes it into the
	    button's db, which has to be the very table AceDB saves, and the raw
	    SavedVariables value is what the client writes at logout. A profile
	    switch re-points the button at the new profile's table (ns:ApplyProfile).
	]]
	lines[#lines + 1] = ""
	lines[#lines + 1] = string.format("math.atan2 present: %s", tostring(type(math.atan2) == "function"))
	lines[#lines + 1] = string.format("LibDBIcon-1.0 minor: %s", tostring(LibStub.minors["LibDBIcon-1.0"]))
	if button then
		lines[#lines + 1] = string.format("Button db present: %s", tostring(button.db ~= nil))
		lines[#lines + 1] = string.format(
			"Button db is ns.db.profile.minimap: %s",
			tostring(button.db ~= nil and minimap ~= nil and button.db == minimap)
		)
		lines[#lines + 1] = string.format("Button db.minimapPos: %s", tostring(button.db and button.db.minimapPos))
	end
	local profileName = ns.db and ns.db:GetCurrentProfile()
	local saved = _G[ns.SAVED_VARIABLES_NAME]
	local profiles = type(saved) == "table" and saved.profiles
	local savedProfile = type(profiles) == "table" and profileName and profiles[profileName]
	local savedMinimap = type(savedProfile) == "table" and savedProfile.minimap
	lines[#lines + 1] = string.format(
		"%s.profiles[%s].minimap.minimapPos: %s",
		ns.SAVED_VARIABLES_NAME,
		tostring(profileName),
		tostring(type(savedMinimap) == "table" and savedMinimap.minimapPos or nil)
	)

	return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Message Length
--------------------------------------------------------------------------------

--[[
	The announcement macro at its longest on this client: each collection's
	longest-named item and every user item, four-digit counts (what the player
	carries less the reserve, and a stack of arrows runs past 1,000), and the
	longest channel slash, through the add-on's own builders. One line for the
	player's own closing line, and one for the default closing in the language
	messages go out in when the two differ. Builds strings only: nothing is sent and no macro
	is written. An item the client hasn't loaded is left out and listed; running
	Game Names first loads the built-in ones.
]]
local WORST_CASE_COUNT = 9999

local function LongestLink(itemIds, unloaded)
	local bestLink
	for _, itemId in ipairs(itemIds) do
		local _, link = C_Item.GetItemInfo(itemId)
		if link then
			if not bestLink or #link > #bestLink then
				bestLink = link
			end
		else
			unloaded[#unloaded + 1] = itemId
			pcall(C_Item.RequestLoadItemDataByID, itemId)
		end
	end
	return bestLink
end

-- [OVER] when the closing line can't fit even one item, [SHORTENED] when the list was cut to fit.
local function AppendMeasure(lines, label, closing, parts, slash)
	closing = closing or ""
	local over = ns.IsAnnouncementTooLong(closing, parts, slash)
	local body, kept, fullLength = ns.BuildAnnouncementMacroBody(parts, slash, closing)
	local tag = over and "OVER" or (kept < #parts and "SHORTENED" or "OK")
	lines[#lines + 1] = string.format(
		"[%s] %s: %d of %d bytes, keeps %d of %d item(s), %d bytes before shortening%s",
		tag,
		label,
		#body,
		ns.CHAT_MESSAGE_MAX_LENGTH,
		kept,
		#parts,
		fullLength,
		over and " (too long even with one item, so the default closing goes out instead)" or ""
	)
	lines[#lines + 1] = ns.DiagnosticShownText(body)
end

local function BuildMessageLengthReport()
	local lines = { GetClientHeader(), "" }
	local items = ns.db and ns.db.profile.Items or {}
	local parts, unloaded = {}, {}

	local function AddPart(itemIds, itemConfig)
		local link = LongestLink(itemIds, unloaded)
		if link then
			parts[#parts + 1] = ns.BuildAnnouncementPart(link, WORST_CASE_COUNT, ns.GetItemIncludeQuantity(itemConfig))
		end
	end

	for _, key in ipairs(ns.BUILTIN_ORDER) do
		local collection = ns.COLLECTIONS[key]
		local itemIds = {}
		for itemId in pairs(collection and collection.Items or {}) do
			itemIds[#itemIds + 1] = itemId
		end
		table.sort(itemIds)
		AddPart(itemIds, items[key])
	end
	local userIds = {}
	for key in pairs(items) do
		if type(key) == "number" then
			userIds[#userIds + 1] = key
		end
	end
	table.sort(userIds)
	for _, itemId in ipairs(userIds) do
		AddPart({ itemId }, items[itemId])
	end

	local slash = ns.GetAnnouncementState().LongestChannelSlash
	local language = ns.GetMessageLanguage()
	local savedClosing = ns.db and ns.db.profile.Announcements and ns.db.profile.Announcements.Closing
	local defaultClosing = ns.GetDefaultClosing()
	lines[#lines + 1] = string.format("Send Messages In: %s, channel slash %q", language, slash)
	if #parts == 0 then
		lines[#lines + 1] = "No items loaded to build with."
	else
		AppendMeasure(lines, "Your closing line", savedClosing, parts, slash)
		if savedClosing ~= defaultClosing then
			AppendMeasure(lines, "Default closing line (" .. language .. ")", defaultClosing, parts, slash)
		end
	end
	if #unloaded > 0 then
		table.sort(unloaded)
		lines[#lines + 1] = ""
		lines[#lines + 1] = "Not loaded yet, left out (run Game Names, then this again): "
			.. table.concat(unloaded, ", ")
	end
	return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Reports
--------------------------------------------------------------------------------

-- One context report per feature rather than one combined probe, so a player pastes only the one matching their problem.
ns.DIAGNOSTIC_REPORTS_OWN = {
	settings = {
		{
			id = "tradeFill",
			title = "Trade & Fill",
			description = "Shows why a trade window did or didn't fill, or a rogue got no lockbox: your switches, the partner, your bags and the fill's own limits.",
			build = function()
				return ns:BuildTradeFillReport()
			end,
		},
		{
			id = "conjureRestack",
			title = "Conjure & Restack",
			description = "Shows why the conjure buttons are missing or picked a rank, and why stacks weren't combined after a trade.",
			build = function()
				return ns:BuildConjureRestackReport()
			end,
		},
		{
			id = "announcement",
			title = "Announcement Macro",
			description = "Shows whether the - Dispenser macro exists, what it says, the language and wording it uses, and what would change it.",
			build = function()
				return ns:BuildAnnouncementReport()
			end,
		},
		{
			id = "inventoryTooltips",
			title = "Inventory Tooltips",
			description = "Shows why a tooltip isn't listing what you or a groupmate has to give. Lists your groupmates' names.",
			build = function()
				return ns:BuildInventoryTooltipsReport()
			end,
		},
		{
			id = "display",
			title = "Display Context",
			description = "Shows your screen size, UI scale, the mini-map button's saved position and whether its menu and the options panel can open.",
			build = BuildDisplayContextReport,
		},
	},
	localization = {
		{
			id = "messages",
			title = "Message Length",
			description = "Builds the longest announcement macro your wording and this client's item names can produce, and measures it against the 255-byte limit. Writes no macro.",
			build = BuildMessageLengthReport,
			count = { "OVER", ns.DiagnosticsStrings.MESSAGES_ALL_FIT, ns.DiagnosticsStrings.MESSAGES_SOME_OVER },
		},
	},
}

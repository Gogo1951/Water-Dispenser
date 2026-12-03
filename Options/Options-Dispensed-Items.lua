local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor
local CLASS_COLORS = ns.CLASS_COLORS

local AceConfigDialog = LibStub("AceConfigDialog-3.0")

local Kit = ns.OptionsKit
local Header, Desc, Spacer = Kit.Header, Kit.Desc, Kit.Spacer

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

local selectedItemToAdd

-- Item IDs a build labeled with the Loading placeholder; their arrival repaints the tree with the real names.
local pendingNames = {}

local watchingNames = false

-- The panel rebuilds on every repaint, so a name arriving re-sorts the tree too.
local function OnItemInfoReceived(_, itemId)
	if not pendingNames[itemId] then
		return
	end
	pendingNames[itemId] = nil
	if next(pendingNames) == nil then
		ns.UnregisterEvent("GET_ITEM_INFO_RECEIVED", OnItemInfoReceived)
		watchingNames = false
	end
	ns.RefreshSettings()
end

local function WatchName(itemId)
	pendingNames[itemId] = true
	if not watchingNames then
		watchingNames = true
		ns.RegisterEvent("GET_ITEM_INFO_RECEIVED", OnItemInfoReceived)
	end
end

--------------------------------------------------------------------------------
-- Class Ordering (alphabetical by localized name)
--------------------------------------------------------------------------------

local function GetSortedClasses()
	local list = {}
	for _, class in ipairs(ns.CLASSES) do
		table.insert(list, class)
	end
	table.sort(list, function(a, b)
		return ns.GetClassName(a) < ns.GetClassName(b)
	end)
	return list
end

--------------------------------------------------------------------------------
-- Item Key Encoding
--------------------------------------------------------------------------------

-- AceConfig arg keys must be strings, so a user item's numeric ID becomes "item_<id>".
local function EncodeItemKey(dbKey)
	if type(dbKey) == "number" then
		return "item_" .. tostring(dbKey)
	end
	return dbKey
end

local function DecodeItemKey(argKey)
	local numericId = type(argKey) == "string" and argKey:match("^item_(%d+)$")
	if numericId then
		return tonumber(numericId)
	end
	return argKey
end

--------------------------------------------------------------------------------
-- Display Helpers
--------------------------------------------------------------------------------

local function ItemDisplayName(itemKey)
	local nameItemId = ns.GetItemConfigNameItemId(itemKey)
	if nameItemId and not C_Item.GetItemInfo(nameItemId) then
		WatchName(nameItemId)
	end
	local icon = ns.GetItemConfigIcon(itemKey)
	local iconTag = icon and ("|T" .. icon .. ":16|t ") or ""
	return iconTag .. (ns.GetItemConfigName(itemKey) or "?")
end

local function ClassLabel(class)
	local color = CLASS_COLORS[class] or "FFFFFF"
	return "|cff" .. color .. ns.GetClassName(class) .. "|r"
end

local function AllClassesEnabled()
	local classes = {}
	for _, class in ipairs(ns.CLASSES) do
		classes[class] = true
	end
	return classes
end

-- A fresh table per scope: shared, all three scopes would write to one table.
local function ZeroCounts()
	local counts = {}
	for _, class in ipairs(ns.CLASSES) do
		counts[class] = 0
	end
	return counts
end

--------------------------------------------------------------------------------
-- Item Config Accessors
--------------------------------------------------------------------------------

-- info[1] is the item's arg key wherever the control sits on its page.
local function GetItemConfig(info)
	local itemKey = DecodeItemKey(info[1])
	return ns.db.profile.Items[itemKey]
end

-- Clears this session's credit for the item, or a raised limit looks ignored until a reload.
local function AmountChanged(itemKey)
	if itemKey ~= nil and ns.ResetSessionLedger then
		ns.ResetSessionLedger(itemKey)
	end
	ns.RefreshGiveaways()
end

local distributeValues, distributeSorting
local function DistributeChoices()
	if not distributeValues then
		distributeValues, distributeSorting = {}, {}
		for index, mode in ipairs(ns.DISTRIBUTE_MODES) do
			distributeValues[mode] = L["OPTIONS_ITEM_DISTRIBUTE_" .. mode:upper()]
			distributeSorting[index] = mode
		end
	end
	return distributeValues, distributeSorting
end

local function GetDistribute(info)
	local config = GetItemConfig(info)
	-- Normalized: a retired value ("Group") would draw an empty dropdown for an item that runs as Always.
	return ns.NormalizeDistribute(config and config.Distribute)
end

local function SetDistribute(info, value)
	local config = GetItemConfig(info)
	if config then
		config.Distribute = value
	end
	-- The macro and the group's tooltips both hide a gated item, so both need telling.
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

local function GetGuildiesOnly(info)
	local config = GetItemConfig(info)
	return (config and config.GuildiesOnly) and true or false
end

-- No RefreshGiveaways: this gate is about the trade partner, so it never changes what is advertised.
local function SetGuildiesOnly(info, value)
	local config = GetItemConfig(info)
	if config then
		config.GuildiesOnly = value and true or false
	end
	ns.RefreshSettings()
end

--[[
	Names the live guild, which can change with the panel open. Guildless is spelled
	out: nobody qualifies, and an empty trade window would read as the add-on broken.
]]
local function GuildiesOnlyHelp()
	local guild = GetGuildInfo("player")
	if not guild then
		return GetColor("HELP") .. L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] .. "|r"
	end
	return GetColor("HELP") .. format(L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"], guild) .. "|r"
end

local function GetFactorLevel(info)
	local config = GetItemConfig(info)
	return config and config.FactorLevel or false
end

local function SetFactorLevel(info, value)
	local config = GetItemConfig(info)
	if config then
		config.FactorLevel = value and true or false
	end
	ns.RefreshSettings()
end

local function GetIncludeQuantity(info)
	return ns.GetItemIncludeQuantity(GetItemConfig(info))
end

local function SetIncludeQuantity(info, value)
	local config = GetItemConfig(info)
	if config then
		config.IncludeQuantity = value and true or false
	end
	-- Live-update the announcement macro so the change shows without a bag event.
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

-- info[#info] is the class token.
local function GetPlayerClass(info)
	local config = GetItemConfig(info)
	if not config or not config.PlayerClasses then
		return false
	end
	return config.PlayerClasses[info[#info]] == true
end

local function SetPlayerClass(info, value)
	local config = GetItemConfig(info)
	if not config then
		return
	end
	config.PlayerClasses = config.PlayerClasses or {}
	-- Explicit false, never nil: AceDB would re-supply a missing class from the built-in default.
	config.PlayerClasses[info[#info]] = value and true or false
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

--------------------------------------------------------------------------------
-- Panel Grid
--------------------------------------------------------------------------------

--[[
	The tree's content pane is narrower than the options frame, and AceGUI wraps an
	overflowing row, stranding its caption above its control. Use the tree widths.
]]
local PANEL_ROW_WIDTH = Kit.TREE_ROW_WIDTH
local PANEL_LABEL_WIDTH = Kit.TREE_LABEL_WIDTH
local PANEL_CONTROL_WIDTH = Kit.TREE_CONTROL_WIDTH

--------------------------------------------------------------------------------
-- Scope Table
--------------------------------------------------------------------------------

--[[
	AceConfig has no grid: fixed-width cells, one unnamed inline group per row, hold
	the columns. Laid out flat, the cells would pack and the columns drift apart.
]]
local TABLE_SCOPE_WIDTH = 0.55
local TABLE_CLASS_WIDTH = PANEL_ROW_WIDTH - 3 * TABLE_SCOPE_WIDTH

-- Key is the scope's saved field on each item.
local SCOPE_COLUMNS = {
	{ Key = "Solo", LabelKey = "OPTIONS_SCOPE_SOLO" },
	{ Key = "Group", LabelKey = "OPTIONS_SCOPE_GROUP" },
	{ Key = "Raid", LabelKey = "OPTIONS_SCOPE_RAID" },
}

local function TableRow(order, cells)
	return Kit.Row(order, nil, cells)
end

-- Closed over, not read from info: inside the row's inline group the path ends at the group's key.
local function CountCell(itemKey, scopeKey, class, maxCount)
	return {
		type = "input",
		name = "",
		dialogControl = ns.NUMBER_BOX_WIDGET_TYPE,
		width = TABLE_SCOPE_WIDTH,
		validate = function(_, value)
			return ns.OptionsValidateCount(value, maxCount)
		end,
		get = function()
			local config = ns.db.profile.Items[itemKey]
			return tostring((config and config[scopeKey] and config[scopeKey][class]) or 0)
		end,
		set = function(_, value)
			local config = ns.db.profile.Items[itemKey]
			if not config then
				return
			end
			config[scopeKey] = config[scopeKey] or {}
			config[scopeKey][class] = ns.OptionsParseCount(value, maxCount) or 0
			AmountChanged(itemKey)
			ns.RefreshSettings()
		end,
	}
end

-- The box grays rather than hides when off: hiding it would reflow every row below.
local AMOUNT_VALUE_WIDTH = 0.6
local AMOUNT_TOGGLE_WIDTH = PANEL_ROW_WIDTH - AMOUNT_VALUE_WIDTH

local function AmountRow(order, enabledField, amountField, nameKey, descKey)
	local function IsArmed(info)
		local config = GetItemConfig(info)
		return (config and config[enabledField]) and true or false
	end

	local function Refresh(info)
		-- Moving the cap clears this session's credit, which is measured against it.
		if amountField == "SessionCap" then
			AmountChanged(DecodeItemKey(info[1]))
		else
			ns.RefreshGiveaways()
		end
		ns.RefreshSettings()
	end

	return TableRow(order, {
		{
			type = "toggle",
			name = L[nameKey],
			desc = L[descKey],
			width = AMOUNT_TOGGLE_WIDTH,
			get = IsArmed,
			set = function(info, value)
				local config = GetItemConfig(info)
				if config then
					config[enabledField] = value and true or false
					if value then
						-- Falls back to 1 only when nothing numeric is stored; a stored 0 stays 0.
						config[amountField] = ns.OptionsParseCount(config[amountField]) or 1
					end
				end
				Refresh(info)
			end,
		},
		{
			type = "input",
			name = "",
			desc = L[descKey],
			dialogControl = ns.NUMBER_BOX_WIDGET_TYPE,
			width = AMOUNT_VALUE_WIDTH,
			disabled = function(info)
				return not IsArmed(info)
			end,
			validate = function(_, value)
				return ns.OptionsValidateCount(value)
			end,
			get = function(info)
				local config = GetItemConfig(info)
				return tostring(ns.OptionsParseCount(config and config[amountField]) or 0)
			end,
			set = function(info, value)
				local config = GetItemConfig(info)
				if config then
					config[amountField] = ns.OptionsParseCount(value) or 0
				end
				Refresh(info)
			end,
		},
	})
end

--[[
	Each Everyone box writes every class in its own set. AceConfigDialog commits an
	input only on Enter, so a button gathering the boxes would see only committed ones.
]]
local function CommonScopeValue(config, scopeKey)
	local counts = config and config[scopeKey]
	if not counts then
		return nil
	end
	local shared
	for _, class in ipairs(ns.CLASSES) do
		local value = counts[class] or 0
		if shared == nil then
			shared = value
		elseif shared ~= value then
			return nil
		end
	end
	return shared
end

local function ApplyToEveryClass(itemKey, scopeKey, count)
	local config = ns.db.profile.Items[itemKey]
	if not config or not count then
		return false
	end
	config[scopeKey] = config[scopeKey] or {}
	for _, class in ipairs(ns.CLASSES) do
		config[scopeKey][class] = count
	end
	AmountChanged(itemKey)
	return true
end

local function RefreshItemPanel()
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

local function EveryoneCell(itemKey, scopeKey, maxCount)
	return {
		type = "input",
		name = "",
		desc = L["OPTIONS_ITEM_EVERYONE_DESC"],
		dialogControl = ns.NUMBER_BOX_WIDGET_TYPE,
		width = TABLE_SCOPE_WIDTH,
		validate = function(_, value)
			return ns.OptionsValidateCount(value, maxCount)
		end,
		get = function()
			local shared = CommonScopeValue(ns.db.profile.Items[itemKey], scopeKey)
			return shared and tostring(shared) or ""
		end,
		set = function(_, value)
			if ApplyToEveryClass(itemKey, scopeKey, ns.OptionsParseCount(value, maxCount)) then
				RefreshItemPanel()
			end
		end,
	}
end

-- Opens with its own header and a sentence naming both axes: bare, the grid is numbers with no units.
local function BuildScopeTable(itemKey, maxCount)
	local args = {
		headerDistribution = Header(L["OPTIONS_ITEM_AMOUNTS"], 1),
		spaceDistribution0 = Spacer(2),
		descDistribution = Desc(L["OPTIONS_ITEM_AMOUNTS_DESC"], 3),
		spaceDistribution1 = Spacer(4),
	}

	local heading = { Kit.Label(" ", nil, TABLE_CLASS_WIDTH) }
	for _, column in ipairs(SCOPE_COLUMNS) do
		heading[#heading + 1] = Kit.Label(GetColor("TITLE") .. L[column.LabelKey] .. "|r", nil, TABLE_SCOPE_WIDTH)
	end
	args.headings = TableRow(5, heading)

	-- No apply button of its own: each box's own Apply button is what commits it.
	local everyone = { Kit.Label(GetColor("TITLE") .. L["OPTIONS_ITEM_EVERYONE"] .. "|r", nil, TABLE_CLASS_WIDTH) }
	for _, column in ipairs(SCOPE_COLUMNS) do
		everyone[#everyone + 1] = EveryoneCell(itemKey, column.Key, maxCount)
	end
	args.rowEveryone = TableRow(6, everyone)
	-- Sets Everyone apart from the classes it writes to, rather than reading as the first of them.
	args.spaceEveryone = Spacer(7)

	for index, class in ipairs(GetSortedClasses()) do
		local cells = { Kit.Label(ClassLabel(class), nil, TABLE_CLASS_WIDTH) }
		for _, column in ipairs(SCOPE_COLUMNS) do
			cells[#cells + 1] = CountCell(itemKey, column.Key, class, maxCount)
		end
		args["row" .. class] = TableRow(index + 7, cells)
	end

	-- The reserve decides what leaves the bags, so it sits with the counts, not under Item Settings.
	args.spaceReserve = Spacer(19)
	args.rowReserve =
		AmountRow(20, "KeepAtLeastEnabled", "KeepAtLeast", "OPTIONS_ITEM_RESERVE", "OPTIONS_ITEM_RESERVE_DESC")

	return args
end

--------------------------------------------------------------------------------
-- Per-Item Settings
--------------------------------------------------------------------------------

local function AddItemSettings(args, itemKey, itemConfig)
	-- Built-ins always dispense the best rank the partner can use, so the level toggle is for user items only.
	local isBuiltIn = ns.COLLECTION_META[itemKey] ~= nil

	args.spaceSettings0 = Spacer(30)
	args.headerSettings = Header(L["OPTIONS_ITEM_SETTINGS"], 31)
	args.spaceSettings1 = Spacer(32)

	--[[
		First, with the class picker under it: the two decide whether any of the rest
		applies. Caption and dropdown are flat args, not an inline group: a group's
		content is narrower than the tree pane, so the pair would wrap inside it.
	]]
	local distributeChoices, distributeOrder = DistributeChoices()
	args.labelDistribute = Kit.Label(L["OPTIONS_ITEM_DISTRIBUTE"], 33, PANEL_LABEL_WIDTH)
	args.Distribute = {
		type = "select",
		name = "",
		desc = L["OPTIONS_ITEM_DISTRIBUTE_DESC"],
		width = PANEL_CONTROL_WIDTH,
		order = 34,
		values = distributeChoices,
		sorting = distributeOrder,
		get = GetDistribute,
		set = SetDistribute,
	}
	args.spaceDistribute = Spacer(35)

	args.descClasses = Desc(L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"], 36)
	args.spaceClasses = Spacer(37)

	local classArgs = {}
	for index, class in ipairs(GetSortedClasses()) do
		classArgs[class] = {
			type = "toggle",
			name = ClassLabel(class),
			order = index,
			get = GetPlayerClass,
			set = SetPlayerClass,
		}
	end
	args.playerClasses = {
		type = "group",
		name = L["OPTIONS_ITEM_PLAYER_CLASSES"],
		inline = true,
		order = 38,
		args = classArgs,
	}
	args.spacePlayerClasses = Spacer(39)

	-- Beside Distribute: that gate is about where the player is, this one about who they trade with.
	args.GuildiesOnly = {
		type = "toggle",
		width = "full",
		name = L["OPTIONS_ITEM_GUILDIES_ONLY"],
		desc = L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"],
		order = 40,
		get = GetGuildiesOnly,
		set = SetGuildiesOnly,
	}
	-- Shown whether or not the toggle is on: the guild reads before opting in, and rows below never reflow.
	args.descGuildiesOnly = { type = "description", name = GuildiesOnlyHelp, fontSize = "medium", order = 41 }
	args.spaceGuildiesOnly = Spacer(42)

	-- Another rule about who is in front of the player, and it ships off, so it sits here rather than with the amounts.
	args.rowPlayerCap =
		AmountRow(43, "SessionCapEnabled", "SessionCap", "OPTIONS_ITEM_PLAYER_CAP", "OPTIONS_ITEM_PLAYER_CAP_DESC")
	args.spacePlayerCap = Spacer(44)

	args.FactorLevel = {
		type = "toggle",
		width = "full",
		name = L["OPTIONS_ITEM_FACTOR_LEVEL"],
		desc = L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"],
		order = 45,
		hidden = isBuiltIn,
		get = GetFactorLevel,
		set = SetFactorLevel,
	}

	args.spaceFactorLevel = Spacer(46, isBuiltIn)

	args.IncludeQuantity = {
		type = "toggle",
		width = "full",
		name = L["OPTIONS_ITEM_INCLUDE_QUANTITY"],
		desc = L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"],
		order = 47,
		get = GetIncludeQuantity,
		set = SetIncludeQuantity,
	}

	if not itemConfig.NoRemove then
		args.spaceRemove = Spacer(48)
		args.remove = {
			type = "execute",
			name = L["OPTIONS_ITEM_REMOVE"],
			order = 49,
			confirm = true,
			confirmText = L["OPTIONS_ITEM_REMOVE_CONFIRM"],
			func = function()
				--[[
					No print: the item leaving the sidebar confirms it. Opens Add an Item, or
					the tree falls back to its first entry.
				]]
				ns.db.profile.Items[itemKey] = nil
				ns.RefreshGiveaways()
				ns.RefreshSettings()
				AceConfigDialog:SelectGroup(ns.OPTIONS_REGISTRY.DispensedItems, "addItem")
			end,
		}
	end
end

--------------------------------------------------------------------------------
-- Item Status Line
--------------------------------------------------------------------------------

--[[
	Why nothing of this item would go out, or nil. Only the two cases this page can
	fix: off for the class being played, or every amount 0 (how a new item starts).
]]
local function ItemStatus(itemKey)
	local config = ns.db.profile.Items[itemKey]
	if not config then
		return nil
	end
	if not ns.IsItemActiveForPlayer(config) then
		local className = UnitClass("player")
		return format(L["OPTIONS_ITEM_STATUS_OTHER_CLASS"], className, className, L["OPTIONS_ITEM_PLAYER_CLASSES"])
	end
	for _, column in ipairs(SCOPE_COLUMNS) do
		local counts = config[column.Key]
		for _, class in ipairs(ns.CLASSES) do
			if counts and (counts[class] or 0) > 0 then
				return nil
			end
		end
	end
	return format(L["OPTIONS_ITEM_STATUS_ALL_ZERO"], L["OPTIONS_ITEM_EVERYONE"])
end

--------------------------------------------------------------------------------
-- Item Panel Builder
--------------------------------------------------------------------------------

-- One flat page per item, nothing nested under it, so no item draws an expand toggle.
local function BuildItemPanel(itemKey, itemConfig, order)
	-- Unique items (healthstones) trade 0 or 1, so their boxes cap at 1.
	local meta = ns.COLLECTION_META[itemKey]
	local maxCount = (meta and meta.Unique) and 1 or nil

	local args = BuildScopeTable(itemKey, maxCount)
	AddItemSettings(args, itemKey, itemConfig)

	local function NoStatus()
		return ItemStatus(itemKey) == nil
	end
	args.status = Kit.StatusLine(function()
		return ItemStatus(itemKey)
	end, 0)
	args.spaceStatus = Spacer(0.5, NoStatus)

	return {
		type = "group",
		name = ItemDisplayName(itemKey),
		order = order,
		args = args,
	}
end

--------------------------------------------------------------------------------
-- Add Item Panel
--------------------------------------------------------------------------------

local function BuildAddableValues()
	local values = {}
	for _, entry in ipairs(ns.GetAvailableItemsToAdd()) do
		local icon = entry.Icon and ("|T" .. entry.Icon .. ":16|t ") or ""
		values[tostring(entry.Id)] = icon .. entry.Name
	end
	return values
end

--[[
	Without `sorting`, AceGUI orders numeric-looking keys as numbers, so by item ID.
	ns.GetAvailableItemsToAdd already sorts by name.
]]
local function BuildAddableSorting()
	local sorting = {}
	for _, entry in ipairs(ns.GetAvailableItemsToAdd()) do
		sorting[#sorting + 1] = tostring(entry.Id)
	end
	return sorting
end

local function HasAddableItems()
	return next(BuildAddableValues()) ~= nil
end

local function NoAddableItems()
	return not HasAddableItems()
end

local function HiddenWhen(arg, hidden)
	arg.hidden = hidden
	return arg
end

local function BuildAddItemPanel(order)
	return {
		type = "group",
		name = L["OPTIONS_ADD_ITEM"],
		order = order,
		args = {
			desc = Desc(L["OPTIONS_ADD_DESC"], 1),
			spaceSelect = Spacer(2, NoAddableItems),
			selectItemLabel = HiddenWhen(Kit.Label(L["OPTIONS_ADD_SELECT"], 3, PANEL_LABEL_WIDTH), NoAddableItems),
			selectItem = {
				type = "select",
				style = "dropdown",
				name = "",
				width = PANEL_CONTROL_WIDTH,
				order = 4,
				values = BuildAddableValues,
				sorting = BuildAddableSorting,
				hidden = NoAddableItems,
				get = function()
					return selectedItemToAdd
				end,
				set = function(_, value)
					selectedItemToAdd = value
				end,
			},
			spaceAdd = Spacer(5, NoAddableItems),
			-- Row width: AceConfig's default single column truncates this caption.
			addButton = {
				type = "execute",
				name = L["OPTIONS_ADD_BUTTON"],
				width = PANEL_ROW_WIDTH,
				order = 6,
				hidden = NoAddableItems,
				disabled = function()
					return not selectedItemToAdd
				end,
				func = function()
					local id = tonumber(selectedItemToAdd)
					if not id then
						return
					end

					ns.db.profile.Items[id] = {
						Distribute = "Always",
						GuildiesOnly = false,
						FactorLevel = false,
						KeepAtLeastEnabled = false,
						KeepAtLeast = 1,
						SessionCapEnabled = false,
						SessionCap = 2,
						IncludeQuantity = true,
						PlayerClasses = AllClassesEnabled(),
						Solo = ZeroCounts(),
						Group = ZeroCounts(),
						Raid = ZeroCounts(),
					}
					--[[
						No print: the new page opening confirms it. Selected after RefreshSettings,
						which is what puts the page in the tree.
					]]
					selectedItemToAdd = nil
					ns.RefreshGiveaways()
					ns.RefreshSettings()
					AceConfigDialog:SelectGroup(ns.OPTIONS_REGISTRY.DispensedItems, EncodeItemKey(id))
				end,
			},
			spaceEmpty = Spacer(7, HasAddableItems),
			emptyNotice = {
				type = "description",
				fontSize = "medium",
				order = 8,
				name = GetColor("BODY") .. L["OPTIONS_ADD_EMPTY"] .. "|r",
				hidden = HasAddableItems,
			},
		},
	}
end

--------------------------------------------------------------------------------
-- Root Items Options Table
--------------------------------------------------------------------------------

local function BuildItemList()
	local list = {}

	for _, key in ipairs(ns.BUILTIN_ORDER) do
		if ns.db.profile.Items[key] then
			table.insert(list, {
				ArgKey = EncodeItemKey(key),
				DBKey = key,
				Config = ns.db.profile.Items[key],
				IsBuiltin = true,
			})
		end
	end

	local custom = {}
	for key, config in pairs(ns.db.profile.Items) do
		if not ns.COLLECTION_META[key] then
			table.insert(custom, {
				ArgKey = EncodeItemKey(key),
				DBKey = key,
				Config = config,
			})
		end
	end
	table.sort(custom, function(a, b)
		return (ns.GetItemConfigName(a.DBKey) or "") < (ns.GetItemConfigName(b.DBKey) or "")
	end)
	for _, entry in ipairs(custom) do
		table.insert(list, entry)
	end

	return list
end

--[[
	AceGUI's tree has no line spacing, so a blank entry is the gap. Disabled, it can
	never be hovered or selected; with no args it draws no expand toggle.
]]
local function TreeSpacer(order)
	return {
		type = "group",
		name = " ",
		order = order,
		disabled = true,
		args = {},
	}
end

function ns.BuildDispensedItemsOptions()
	local args = {
		intro = Desc(L["OPTIONS_ITEMS_DESC"], 1),
		introSpacer = Spacer(2),
	}

	local list = BuildItemList()

	if #list == 0 then
		args.emptyNotice = Desc(GetColor("BODY") .. L["OPTIONS_ITEMS_EMPTY"] .. "|r", 3)
	end

	local order = 10
	for index, entry in ipairs(list) do
		if index > 1 then
			args["spacer" .. index] = TreeSpacer(order)
			order = order + 1
		end
		args[entry.ArgKey] = BuildItemPanel(entry.DBKey, entry.Config, order)
		order = order + 1
	end

	args.spacerAddItem = TreeSpacer(order)
	args.addItem = BuildAddItemPanel(order + 1)

	return {
		type = "group",
		name = Kit.SubPanelTitle(L["TAB_DISPENSE"], L["TAB_DISPENSED_ITEMS"]),
		childGroups = "tree",
		args = args,
	}
end

-- The page the tree opens on, and goes back to whenever the panel closes: the first item in the list.
function ns.DispensedItemsHome()
	local first = BuildItemList()[1]
	return first and first.ArgKey or "addItem"
end

--------------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------------

-- Whether the tree is waiting on this item's name; the Diagnostic Tools event log keeps these firings and counts the rest.
function ns.IsItemNamePending(itemId)
	return pendingNames[itemId] ~= nil
end

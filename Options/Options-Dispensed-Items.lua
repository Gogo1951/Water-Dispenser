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

-- Whether GET_ITEM_INFO_RECEIVED is registered; it is only while a name is pending.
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

-- Classes sorted alphabetically by localized name so the grid rows read naturally top-to-bottom.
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

--[[
	AceConfig arg keys must be strings. Built-in keys already are; user items are
	keyed by numeric ID in the DB, so prefix them "item_" and strip it back off.
]]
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

-- Fresh table with every class token set to true: a new item dispenses on every class until told otherwise.
local function AllClassesEnabled()
	local classes = {}
	for _, class in ipairs(ns.CLASSES) do
		classes[class] = true
	end
	return classes
end

-- Fresh per-class count table, all zero. One per scope, never shared, or every scope would write to one table.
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

--[[
	Any change to how much of an item goes out clears what has already been credited
	for it this session, so the new number is measured from now. Leaving the old
	credit in place makes a raised limit look ignored until the next reload.
]]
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
	--[[
		Normalized rather than read raw. No stored value is no gate, and so is a value
		this build no longer has -- a profile still holding the retired "Group" would
		otherwise ask the dropdown to select an entry it does not list, which AceGUI
		draws as an empty box, and the item would read as unconfigured when the gate
		it actually runs under is Always.
	]]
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

--[[
	No RefreshGiveaways: this gate is about the person on the other side of the
	trade window, so unlike Distribute it cannot change what the announcement macro
	or the player tooltip should be showing right now. It is read again at the next
	fill, which is the only place it applies.
]]
local function SetGuildiesOnly(info, value)
	local config = GetItemConfig(info)
	if config then
		config.GuildiesOnly = value and true or false
	end
	ns.RefreshSettings()
end

--[[
	Names the guild the gate would actually hold the item for, because "Guildies
	Only" alone does not say which guild, and the player's answer changes under the
	add-on without the panel being reopened.

	Guildless is spelled out rather than left as an unfilled blank: switching this
	on with no guild of your own means nobody qualifies, and a player who is not
	told that reads the empty trade window as the add-on being broken.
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

-- Player-class filter accessors; info[#info] is the class token.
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
	--[[
		Store explicit false, never nil: AceDB re-supplies a missing key from the
		built-in default (e.g. MageWater's MAGE = true), so an unchecked class must
		be a concrete false or it would reappear on the next login.
	]]
	config.PlayerClasses[info[#info]] = value and true or false
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

--------------------------------------------------------------------------------
-- Panel Grid
--------------------------------------------------------------------------------

--[[
	This is the add-on's one childGroups = "tree" panel, so its rows are laid out
	inside the tree's content pane rather than across the whole options frame, and
	Kit.ROW_WIDTH does not fit there. A label and control totalling it overflows the
	pane, and AceGUI's flow layout does not clip an overflowing row, it wraps it --
	which is the caption stranded on a line above its own dropdown.

	So the pane takes the kit's tree widths, named here once so every row on the
	panel is built to the same number and they all still end in the same column.
]]
local PANEL_ROW_WIDTH = Kit.TREE_ROW_WIDTH
local PANEL_LABEL_WIDTH = Kit.TREE_LABEL_WIDTH
local PANEL_CONTROL_WIDTH = Kit.TREE_CONTROL_WIDTH

--------------------------------------------------------------------------------
-- Scope Table
--------------------------------------------------------------------------------

--[[
	The three scopes read as a table: a class per row, a scope per column. AceConfig
	has no grid, so the columns are held by giving every cell a fixed width and
	pinning each row in its own unnamed inline group. Laid out flat the cells would
	pack onto whatever space is left on the line and the columns would drift apart.

	The cells total PANEL_ROW_WIDTH, the pane's row rather than the add-on's. Each
	amount column is as wide as its heading needs, and its box (the kit's number
	field, Kit.NUMBER_WIDTH) sits at the column's left under the
	heading, a blank cell filling the rest. The class column takes what's left.
	Battleground's column is wider than the rest:
	its heading is one long word that can't wrap, and in game it was cut off at
	0.5 and at 0.45. The headings ask for a size smaller font (HEADING_FONT_SIZE),
	which didn't show smaller in game, so the width is what makes it fit.
]]
local TABLE_SCOPE_WIDTH = 0.45
local TABLE_WIDE_SCOPE_WIDTH = 0.6
local TABLE_INPUT_WIDTH = Kit.NUMBER_WIDTH
local HEADING_FONT_SIZE = "small"

-- Column order, left to right. Key is the scope's saved-variable field.
local SCOPE_COLUMNS = {
	{ Key = "Solo", LabelKey = "OPTIONS_SCOPE_SOLO", Width = TABLE_SCOPE_WIDTH },
	{ Key = "Group", LabelKey = "OPTIONS_SCOPE_GROUP", Width = TABLE_SCOPE_WIDTH },
	{ Key = "Raid", LabelKey = "OPTIONS_SCOPE_RAID", Width = TABLE_SCOPE_WIDTH },
	{ Key = "Battleground", LabelKey = "OPTIONS_SCOPE_BATTLEGROUND", Width = TABLE_WIDE_SCOPE_WIDTH },
}

local TABLE_CLASS_WIDTH = PANEL_ROW_WIDTH
for _, column in ipairs(SCOPE_COLUMNS) do
	TABLE_CLASS_WIDTH = TABLE_CLASS_WIDTH - column.Width
end

local function TableRow(order, cells)
	return Kit.Row(order, nil, cells)
end

-- Adds a column's box and the blank cell after it that fills the column out to its heading's width.
local function AddColumnCell(cells, column, cell)
	cells[#cells + 1] = cell
	cells[#cells + 1] = Kit.Label(" ", nil, column.Width - TABLE_INPUT_WIDTH)
end

--[[
	One cell. The item, scope and class are closed over rather than read back out of
	the info path: inside the row's inline group the path ends at the group's own arg
	key, so it no longer carries either of them.
]]
local function CountCell(itemKey, scopeKey, class, maxCount)
	return {
		type = "input",
		name = "",
		dialogControl = Kit.NUMBER_BOX_WIDGET,
		width = TABLE_INPUT_WIDTH,
		validate = function(_, value)
			return ns.OptionsValidateCount(value, maxCount)
		end,
		get = function()
			return tostring(ns.GetItemCount(itemKey, ns.db.profile.Items[itemKey], scopeKey, class))
		end,
		set = function(_, value)
			local config = ns.db.profile.Items[itemKey]
			if not config then
				return
			end
			-- An unfilled Battleground column is made whole first, so editing one class keeps the others as shown.
			if scopeKey == "Battleground" then
				ns.FillBattlegroundCounts(itemKey, config, true)
			end
			config[scopeKey] = config[scopeKey] or {}
			config[scopeKey][class] = ns.OptionsParseCount(value, maxCount) or 0
			AmountChanged(itemKey)
			ns.RefreshSettings()
		end,
	}
end

--[[
	The reserve and the per-player maximum are the same shape: a toggle that arms the
	feature and the amount it applies. One builder for both, so the two rows cannot
	drift apart, and the amount survives being switched off and comes back as the
	player left it.

	The number box hides while its toggle is off. It sits on the toggle's own row,
	so hiding it moves nothing below it.
]]
local AMOUNT_VALUE_WIDTH = TABLE_INPUT_WIDTH
local AMOUNT_TOGGLE_WIDTH = PANEL_ROW_WIDTH - AMOUNT_VALUE_WIDTH

local function AmountRow(order, enabledField, amountField, nameKey, descKey)
	local function IsArmed(info)
		local config = GetItemConfig(info)
		return (config and config[enabledField]) and true or false
	end

	local function Refresh(info)
		--[[
			Live-update the announcement macro so the change shows without a bag event,
			and forget credited giving when the limit it is measured against moves.
		]]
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
			dialogControl = Kit.NUMBER_BOX_WIDGET,
			width = AMOUNT_VALUE_WIDTH,
			hidden = function(info)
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
	The Everyone row writes straight through to every class, never staging values for
	a button to pick up later. AceConfigDialog commits an input on OnEnterPressed and
	nothing else, so text the player typed but did not Enter is invisible to us: a
	button gathering the three boxes on click would see only whichever ones happened
	to be committed, filling one column and silently leaving the other two. Each box
	does its own work in its own set, and the only button involved is the one inside
	the box, which is what commits it.
]]

-- The value every class shares in this column, or nil when they differ.
local function CommonScopeValue(itemKey, config, scopeKey)
	if not config then
		return nil
	end
	local shared
	for _, class in ipairs(ns.CLASSES) do
		local value = ns.GetItemCount(itemKey, config, scopeKey, class)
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

--[[
	One Everyone box. Shows what the column already agrees on, blank when the
	classes differ, and on commit sets every class.
]]
local function EveryoneCell(itemKey, scopeKey, maxCount)
	return {
		type = "input",
		name = "",
		desc = L["OPTIONS_ITEM_EVERYONE_DESC"],
		dialogControl = Kit.NUMBER_BOX_WIDGET,
		width = TABLE_INPUT_WIDTH,
		validate = function(_, value)
			return ns.OptionsValidateCount(value, maxCount)
		end,
		get = function()
			local shared = CommonScopeValue(itemKey, ns.db.profile.Items[itemKey], scopeKey)
			return shared and tostring(shared) or ""
		end,
		set = function(_, value)
			if ApplyToEveryClass(itemKey, scopeKey, ns.OptionsParseCount(value, maxCount)) then
				RefreshItemPanel()
			end
		end,
	}
end

--[[
	The table's args, for the item group's own page. maxCount caps every box
	(1 for unique items, uncapped otherwise).

	The grid reads as numbers with no units until something says what they are, so
	it opens with its own header and a sentence naming both axes, matching the
	headers further down the page.
]]
local function BuildScopeTable(itemKey, maxCount)
	local args = {
		headerDistribution = Header(L["OPTIONS_ITEM_AMOUNTS"], 1),
		spaceDistribution0 = Spacer(2),
		descDistribution = Desc(L["OPTIONS_ITEM_AMOUNTS_DESC"], 3),
		spaceDistribution1 = Spacer(4),
	}

	-- Column headings sit over a blank cell the width of the class column.
	local heading = { Kit.Label(" ", nil, TABLE_CLASS_WIDTH) }
	for _, column in ipairs(SCOPE_COLUMNS) do
		local label = Kit.Label(GetColor("TITLE") .. L[column.LabelKey] .. "|r", nil, column.Width)
		label.fontSize = HEADING_FONT_SIZE
		heading[#heading + 1] = label
	end
	args.headings = TableRow(5, heading)

	--[[
		Everyone sits directly under the headings, above the classes it writes to, and
		its boxes line up with the grid's columns. No apply button of its own: each box
		carries its own check mark, which is the thing that commits it.
	]]
	local everyone = { Kit.Label(GetColor("TITLE") .. L["OPTIONS_ITEM_EVERYONE"] .. "|r", nil, TABLE_CLASS_WIDTH) }
	for _, column in ipairs(SCOPE_COLUMNS) do
		AddColumnCell(everyone, column, EveryoneCell(itemKey, column.Key, maxCount))
	end
	args.rowEveryone = TableRow(6, everyone)
	-- Sets Everyone apart from the classes it writes to, rather than reading as the first of them.
	args.spaceEveryone = Spacer(7)

	for index, class in ipairs(GetSortedClasses()) do
		local cells = { Kit.Label(ClassLabel(class), nil, TABLE_CLASS_WIDTH) }
		for _, column in ipairs(SCOPE_COLUMNS) do
			AddColumnCell(cells, column, CountCell(itemKey, column.Key, class, maxCount))
		end
		args["row" .. class] = TableRow(index + 7, cells)
	end

	--[[
		The reserve and the per-player maximum both cap how many go out, so they sit
		with the counts they trim rather than with the rules about when and to whom.
	]]
	args.spaceReserve = Spacer(19)
	args.rowReserve =
		AmountRow(20, "KeepAtLeastEnabled", "KeepAtLeast", "OPTIONS_ITEM_RESERVE", "OPTIONS_ITEM_RESERVE_DESC")
	args.spacePlayerCap = Spacer(21)
	args.rowPlayerCap =
		AmountRow(22, "SessionCapEnabled", "SessionCap", "OPTIONS_ITEM_PLAYER_CAP", "OPTIONS_ITEM_PLAYER_CAP_DESC")

	return args
end

--------------------------------------------------------------------------------
-- Per-Item Settings
--------------------------------------------------------------------------------

--[[
	The rest of the item's rules, under the question each answers: When to Dispense,
	Who Gets It, then Tooltip & Macro. Written straight onto the item's own page
	rather than into a child node, so no item draws an expand toggle and the sidebar
	stays a flat list.

	Orders start above the table's rows. The info path opens with the item's arg
	key, so the shared GetItemConfig accessors work here too.
]]
-- Three to a row inside the inline group.
local CLASS_TOGGLE_WIDTH = 0.7

local function AddItemSettings(args, itemKey, itemConfig)
	-- Built-ins always dispense the best rank the partner can use, so the level toggle is for user items only.
	local isBuiltIn = ns.COLLECTION_META[itemKey] ~= nil

	args.spaceSettings0 = Spacer(30)
	args.headerSettings = Header(L["OPTIONS_ITEM_WHEN"], 31)
	args.spaceSettings1 = Spacer(32)

	--[[
		First, with the class picker under it, because the two decide whether any of
		the rest applies: an item gated to instances is not dispensed, announced or
		shown on a tooltip out in the world, whatever its per-class amounts say.

		The caption and the dropdown are two flat args rather than one inline group.
		A group would be the natural way to pin them to a line, and it is exactly
		what breaks the row here: the group's own content is narrower again than the
		tree pane holding it, so the pair wraps inside it. Laid out flat they are
		measured against the pane itself, and PANEL_ROW_WIDTH is the width that fits.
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
			width = CLASS_TOGGLE_WIDTH,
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

	--[[
		Distribute and the class picker are about the player; these are about who is in
		front of them.
	]]
	args.headerWho = Header(L["OPTIONS_ITEM_WHO"], 39.1)
	args.spaceWho = Spacer(39.2)
	args.GuildiesOnly = {
		type = "toggle",
		width = "full",
		name = L["OPTIONS_ITEM_GUILDIES_ONLY"],
		desc = L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"],
		order = 40,
		get = GetGuildiesOnly,
		set = SetGuildiesOnly,
	}
	--[[
		Shown whether or not the toggle is on, so the player can read which guild
		this would mean before committing to it, and so clicking the box does not
		reflow every row beneath it.
	]]
	args.descGuildiesOnly = { type = "description", name = GuildiesOnlyHelp, fontSize = "medium", order = 41 }
	args.spaceGuildiesOnly = Spacer(42, isBuiltIn)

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

	args.spaceShown0 = Spacer(46)
	args.headerShown = Header(L["OPTIONS_ITEM_SHOWN"], 46.1)
	args.spaceShown1 = Spacer(46.2)

	args.IncludeQuantity = {
		type = "toggle",
		width = "full",
		name = L["OPTIONS_ITEM_INCLUDE_QUANTITY"],
		desc = L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"],
		order = 47,
		get = GetIncludeQuantity,
		set = SetIncludeQuantity,
	}

	-- Built-in collections can't be removed (NoRemove), so they carry no button.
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
					No print: the item vanishing from the sidebar is the confirmation. The page
					it stood on is gone, so open Add an Item, the mirror of Add opening the new
					item's page; left alone, the tree falls back to its first entry.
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
	Why nothing of this item would go out, or nil when something would. Only the two
	cases the page itself can fix: the item is off for the class being played, or
	every amount is 0, which is how a newly added item starts.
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

--[[
	Each item is one flat page in the sidebar: its scope table, then its settings.
	A tree node's own non-group args are fed into the content pane, and nothing is
	nested underneath, so an item draws no expand toggle.
]]
local function BuildItemPanel(itemKey, itemConfig, order)
	-- Unique items (healthstones) trade 0 or 1, so their boxes cap at 1.
	local meta = ns.COLLECTION_META[itemKey]
	local maxCount = (meta and meta.Unique) and 1 or nil

	-- Writes the Battleground column for an item set up before it existed, once the item's stack size is known.
	ns.FillBattlegroundCounts(itemKey, itemConfig)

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
	The order the picker lists in. A select carrying no `sorting` reaches AceGUI
	unordered, and AceGUI orders the keys itself, reading a numeric-looking key as
	a number -- so item-ID keys list the dropdown by item ID, which is no order at
	all to someone hunting for a name. ns.GetAvailableItemsToAdd already sorts by
	name, so listing its walk order is the alphabetical order.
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
	-- The picker is hidden when nothing qualifies, showing the empty notice instead.
	return {
		type = "group",
		name = L["OPTIONS_ADD_ITEM"],
		order = order,
		args = {
			desc = Desc(L["OPTIONS_ADD_DESC"], 1),
			spaceSelect = Spacer(2, NoAddableItems),
			-- Same label-beside-control row as Distribute, and the same pane width.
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
			--[[
				A whole row wide. An execute with no width gets AceConfig's single
				column, which is narrower than this button's own caption -- the label
				truncated to "Add to Dispensed I...". At the row width it fits with room
				over, and its right edge lands under the dropdown's.
			]]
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
						Battleground = ZeroCounts(),
					}
					--[[
						No print: the item's own page opening is the confirmation. Selected after
						RefreshSettings, which is what puts the page in the tree; every amount
						starts at 0, so that page is where the player goes next anyway.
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

	-- Built-in collections first, in stable display order.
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

	-- Then user-added items, sorted by name.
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

local function DispenseOn()
	return ns.db and ns.db.profile.Dispense
end

-- Nil while Dispense is on, which hides the line. ns.SetDispense repaints the page when it flips.
local function DispenseOffText()
	if DispenseOn() then
		return nil
	end
	return format(L["OPTIONS_ITEMS_DISPENSE_OFF"], GetColor("TITLE") .. L["TAB_DISPENSE"] .. "|r", L["TAB_DISPENSE"])
end

function ns.BuildDispensedItemsOptions()
	local args = {
		dispenseOff = Kit.StatusLine(DispenseOffText, 0),
		dispenseOffSpacer = Spacer(0.5, DispenseOn),
		intro = Desc(L["OPTIONS_ITEMS_DESC"], 1),
		introSpacer = Spacer(2),
	}

	local list = BuildItemList()

	if #list == 0 then
		args.emptyNotice = Desc(GetColor("BODY") .. L["OPTIONS_ITEMS_EMPTY"] .. "|r", 3)
	end

	-- The sidebar stacks its lines tight, as every other add-on's tree does.
	local order = 10
	for _, entry in ipairs(list) do
		args[entry.ArgKey] = BuildItemPanel(entry.DBKey, entry.Config, order)
		order = order + 1
	end

	args.addItem = BuildAddItemPanel(order)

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

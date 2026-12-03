local _, ns = ...

local L = ns.L

--------------------------------------------------------------------------------
-- Combat Guard
--------------------------------------------------------------------------------

function ns.IsInCombat()
	return InCombatLockdown()
end

-- Forever hides some values in combat, and comparing, indexing or concatenating one throws.
local isSecretValue = issecretvalue

function ns.IsSecretValue(value)
	return isSecretValue ~= nil and isSecretValue(value) == true
end

--------------------------------------------------------------------------------
-- Item Stats
--------------------------------------------------------------------------------

-- Era and TBC have only the legacy global, which returns the same table.
ns.GetItemStats = C_Item.GetItemStats or GetItemStats

--------------------------------------------------------------------------------
-- Tooltip Text
--------------------------------------------------------------------------------

--[[
	Plain lines, a right column after " >> ": C_TooltipInfo where it has both
	getters (Forever), else a hidden scan tooltip. A read can throw on an odd id,
	so callers protect it.
]]
local SCAN_TOOLTIP_NAME = "WaterDispenserScanTooltip"
local TOOLTIP_DATA_GETTERS = C_TooltipInfo
	and C_TooltipInfo.GetItemByID
	and C_TooltipInfo.GetSpellByID
	and { item = C_TooltipInfo.GetItemByID, spell = C_TooltipInfo.GetSpellByID }
local scanTooltip

local function PlainText(text)
	if type(text) ~= "string" then
		return nil
	end
	return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", ""))
end

local function JoinTooltipLine(left, right)
	left = PlainText(left) or ""
	right = PlainText(right)
	if right and right ~= "" then
		return left .. " >> " .. right
	end
	return left
end

local function ReadTooltipData(kind, id)
	local lines = {}
	local data = TOOLTIP_DATA_GETTERS[kind](id)
	for _, line in ipairs(data and data.lines or {}) do
		lines[#lines + 1] = JoinTooltipLine(line.leftText, line.rightText)
	end
	return lines
end

local function ReadScanTooltip(kind, id)
	if not scanTooltip then
		scanTooltip = CreateFrame("GameTooltip", SCAN_TOOLTIP_NAME, nil, "GameTooltipTemplate")
	end
	scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
	scanTooltip:ClearLines()
	scanTooltip:SetHyperlink(kind .. ":" .. id)
	local lines = {}
	for index = 1, scanTooltip:NumLines() do
		local left = _G[SCAN_TOOLTIP_NAME .. "TextLeft" .. index]
		local right = _G[SCAN_TOOLTIP_NAME .. "TextRight" .. index]
		lines[#lines + 1] = JoinTooltipLine(left and left:GetText(), right and right:IsShown() and right:GetText())
	end
	scanTooltip:Hide()
	return lines
end

ns.GetTooltipLines = TOOLTIP_DATA_GETTERS and ReadTooltipData or ReadScanTooltip

--------------------------------------------------------------------------------
-- Formatting
--------------------------------------------------------------------------------

function ns:FormatCommaNumber(number)
	return (tostring(number):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

--------------------------------------------------------------------------------
-- Colors
--------------------------------------------------------------------------------

-- Escape codes derived from ns.PALETTE. GetColor returns the prefix; callers append "|r" themselves.
local COLOR_PREFIX = "|cff"
local COLORS = {}
for key, hex in pairs(ns.PALETTE) do
	COLORS[key] = COLOR_PREFIX .. hex
end

function ns.GetColor(key)
	return COLORS[key] or COLORS.TEXT
end

--------------------------------------------------------------------------------
-- Collection Lookups
--------------------------------------------------------------------------------

-- Built at file scope, so the flavor data loads first. SPELL_TO_ITEMS includes a rank's horizontal variants.
ns.ITEM_TO_COLLECTION = {}
ns.SPELL_TO_COLLECTION = {}
ns.SPELL_TO_ITEMS = {}
ns.ITEM_RANK = {}
ns.ITEM_LEVEL = {}
for key, collection in pairs(ns.COLLECTIONS) do
	for itemId, meta in pairs(collection.Items) do
		ns.ITEM_TO_COLLECTION[itemId] = key
		ns.ITEM_RANK[itemId] = meta[1]
		ns.ITEM_LEVEL[itemId] = meta[2]
	end
	for spellId, rank in pairs(collection.Spells) do
		ns.SPELL_TO_COLLECTION[spellId] = key
		local items = {}
		for itemId, meta in pairs(collection.Items) do
			if meta[1] == rank then
				items[#items + 1] = itemId
			end
		end
		ns.SPELL_TO_ITEMS[spellId] = items
	end
end

-- The item whose client name labels each collection: none when COLLECTION_META gives a NameKey, the collection's NameItemId when it holds that item, else its rank-1 item, the lowest ID when several share the rank.
ns.COLLECTION_NAME_ITEM_ID = {}
for key, collection in pairs(ns.COLLECTIONS) do
	local collectionMeta = ns.COLLECTION_META[key]
	local nameItemId = collection.NameItemId
	if collectionMeta and collectionMeta.NameKey then
		nameItemId = nil
	elseif not (nameItemId and collection.Items[nameItemId]) then
		nameItemId = nil
		for itemId, meta in pairs(collection.Items) do
			if meta[1] == 1 and (not nameItemId or itemId < nameItemId) then
				nameItemId = itemId
			end
		end
	end
	ns.COLLECTION_NAME_ITEM_ID[key] = nameItemId
end

--------------------------------------------------------------------------------
-- Item Amounts
--------------------------------------------------------------------------------

-- An amount outlives its toggle being off: read it only through these getters, or a disabled reserve still guards.
function ns.GetItemReserve(itemConfig)
	if not (itemConfig and itemConfig.KeepAtLeastEnabled) then
		return 0
	end
	return tonumber(itemConfig.KeepAtLeast) or 0
end

-- Only an explicit false: an item configured before the setting existed carries none.
function ns.GetItemIncludeQuantity(itemConfig)
	return not itemConfig or itemConfig.IncludeQuantity ~= false
end

function ns.GetItemSessionCap(itemConfig)
	if not (itemConfig and itemConfig.SessionCapEnabled) then
		return nil
	end
	local cap = tonumber(itemConfig.SessionCap)
	if not cap or cap < 1 then
		return nil
	end
	return cap
end

--------------------------------------------------------------------------------
-- Giveaway Refresh
--------------------------------------------------------------------------------

-- The macro and the group's tooltips refresh together, so no call site updates one and forgets the other.
function ns.RefreshGiveaways()
	if ns.RefreshAnnouncementMacro then
		ns.RefreshAnnouncementMacro()
	end
	if ns.RefreshGroupSpares then
		ns.RefreshGroupSpares()
	end
end

--------------------------------------------------------------------------------
-- Spells
--------------------------------------------------------------------------------

-- IsSpellKnown misses some trained ranks on Classic Era, so IsPlayerSpell backs it up; either true counts as known.
function ns.IsSpellLearned(spellId)
	return (IsSpellKnown(spellId) or IsPlayerSpell(spellId)) and true or false
end

--------------------------------------------------------------------------------
-- Class Name Helpers
--------------------------------------------------------------------------------

function ns.GetClassName(class)
	local names = LOCALIZED_CLASS_NAMES_MALE
	return (names and names[class]) or class
end

-- Retired or unknown values fold to Always: for a withholding rule, erring toward giving is the safe side.
function ns.NormalizeDistribute(value)
	for _, mode in ipairs(ns.DISTRIBUTE_MODES) do
		if value == mode then
			return value
		end
	end
	return "Always"
end

-- About where the player is, never the partner. It gates the fill, the tooltip and the macro alike, so nothing is advertised that can't go out.
function ns.IsItemDistributableNow(itemConfig)
	local mode = ns.NormalizeDistribute(itemConfig and itemConfig.Distribute)
	if mode == "Instance" then
		return IsInInstance() and true or false
	end
	return true
end

-- About the partner, so it only ever empties one trade window, never an advertisement. inMyGuild is read at TRADE_SHOW.
function ns.IsItemAllowedForPartner(itemConfig, inMyGuild)
	if not (itemConfig and itemConfig.GuildiesOnly) then
		return true
	end
	return inMyGuild and true or false
end

-- The collection key for a built-in, the ID for a user item, nil when unconfigured.
function ns.GetItemConfigKey(itemId)
	local key = ns.ITEM_TO_COLLECTION[itemId]
	if not key and ns.db and ns.db.profile.Items[itemId] ~= nil then
		key = itemId
	end
	return key
end

-- True if the item's PlayerClasses includes the player's class; missing PlayerClasses counts as all classes.
function ns.IsItemActiveForPlayer(itemConfig)
	if not itemConfig or not itemConfig.PlayerClasses then
		return true
	end
	local _, playerClass = UnitClass("player")
	return itemConfig.PlayerClasses[playerClass] == true
end

-- GetLootMethod gives the looter's party slot (0 is the player) or raid slot.
function ns.IsPlayerMasterLooter()
	local method, partyIndex, raidIndex = C_PartyInfo.GetLootMethod()
	if method ~= Enum.LootMethod.Masterlooter then
		return false
	end
	if raidIndex then
		return UnitIsUnit("raid" .. raidIndex, "player")
	end
	return partyIndex == 0
end

-- True if any configured item is switched on for the player's class, which is what earns the trade panel a place.
function ns.HasItemsForPlayer()
	if not ns.db then
		return false
	end
	for _, itemConfig in pairs(ns.db.profile.Items) do
		if ns.IsItemActiveForPlayer(itemConfig) then
			return true
		end
	end
	return false
end

--------------------------------------------------------------------------------
-- Lists
--------------------------------------------------------------------------------

-- Joins parts with commas and a localized "and" before the last: "A", "A and B", "A, B, and C".
function ns.JoinList(parts)
	local n = #parts
	if n == 0 then
		return ""
	end
	if n == 1 then
		return parts[1]
	end
	local andWord = L["ANNOUNCEMENTS_AND"]
	if n == 2 then
		return parts[1] .. " " .. andWord .. " " .. parts[2]
	end
	local last = parts[n]
	local head = table.concat(parts, ", ", 1, n - 1)
	return head .. ", " .. andWord .. " " .. last
end

--------------------------------------------------------------------------------
-- Item Presentation
--------------------------------------------------------------------------------

-- Names are read fresh, never stored, so they follow the client's language. The options panel watches this ID for a loading name.
function ns.GetItemConfigNameItemId(key)
	if type(key) == "number" then
		return key
	end
	return ns.COLLECTION_NAME_ITEM_ID[key]
end

-- The client's name, or the Loading placeholder while the item is uncached; never a stored name, and translated only for a collection with a NameKey.
function ns.GetItemConfigName(key)
	local meta = ns.COLLECTION_META[key]
	if meta and meta.NameKey then
		return L[meta.NameKey]
	end
	local itemId = ns.GetItemConfigNameItemId(key)
	if not itemId then
		return nil
	end
	local name = C_Item.GetItemInfo(itemId)
	if name then
		return name
	end
	C_Item.RequestLoadItemDataByID(itemId)
	return format(L["LOADING_ITEM"], itemId)
end

function ns.GetItemConfigIcon(key)
	local meta = ns.COLLECTION_META[key]
	if meta then
		return meta.Icon
	end
	if type(key) ~= "number" then
		return nil
	end
	local _, _, _, _, icon = C_Item.GetItemInfoInstant(key)
	return icon
end

--------------------------------------------------------------------------------
-- Collection Metadata Refresh
--------------------------------------------------------------------------------

-- Reading Items[key] materializes the AceDB default, which is what puts the built-ins in FillTrade's pairs() walk.
function ns.RefreshCollectionMeta()
	if not ns.db then
		return
	end
	local items = ns.db.profile.Items
	for key in pairs(ns.COLLECTION_META) do
		local item = items[key]
		if item then
			item.NoRemove = true
		end
	end
end

local ADDON_NAME, ns = ...

ns.LOCALE_NAME = "WaterDispenser"
ns.L = LibStub("AceLocale-3.0"):GetLocale(ns.LOCALE_NAME)
ns.ADDON_TITLE = ns.L["ADDON_TITLE"]
ns.SAVED_VARIABLES_NAME = "WaterDispenserDB"

--------------------------------------------------------------------------------
-- AceConfig Registry Names
--------------------------------------------------------------------------------

-- Registry IDs derived from the add-on name so they never drift.
ns.OPTIONS_REGISTRY = {
	General = ADDON_NAME,
	Dispenser = ADDON_NAME .. "_Dispenser",
	DispensedItems = ADDON_NAME .. "_DispensedItems",
	Announcements = ADDON_NAME .. "_Announcements",
	GroupSpares = ADDON_NAME .. "_GroupSpares",
	Profiles = ADDON_NAME .. "_Profiles",
	FeedbackSupport = ADDON_NAME .. "_FeedbackSupport",
	Diagnostics = ADDON_NAME .. "_Diagnostics",
}

--------------------------------------------------------------------------------
-- Distribution Gate
--------------------------------------------------------------------------------

--[[
	When an item may be handed out at all, on top of the per-class amounts. Stored
	verbatim in the profile, so these strings are part of the saved format; the
	dropdown's labels are separate locale keys. Order is the order they list in.

	There is no Group or Raid mode: the Party and Raid columns already say "none of
	this to a party" with a zero. What no column can say is *where* -- a five-man
	out in the world and a five-man in a dungeon are both the Party column -- so
	Instance is the one gate that earns its place, for an item worth handing out
	inside a dungeon or raid and nowhere else.

	A stored profile may still carry "Group" or "Raid". Nothing migrates the file;
	ns.NormalizeDistribute folds an unrecognized value back to Always on read, so
	the same profile still opens on an older client.
]]
ns.DISTRIBUTE_MODES = { "Always", "Instance" }

--------------------------------------------------------------------------------
-- Bags
--------------------------------------------------------------------------------

-- Highest carried bag index. Bank bags start above it, so a bag argument in this range is one the player is carrying.
ns.LAST_BAG_INDEX = NUM_BAG_SLOTS or 4

--------------------------------------------------------------------------------
-- Message Length
--------------------------------------------------------------------------------

--[[
	SendChatMessage rejects anything past 255 bytes. The macro edit box caps at 255
	too but may be counting characters, so the two units are not known to match.
	Measure both with #body regardless: a byte count is never smaller than a
	character count, so it cannot overflow either unit. Never convert one of those
	checks to a character count.
]]
ns.CHAT_MESSAGE_MAX_LENGTH = 255

--------------------------------------------------------------------------------
-- Addon Messages
--------------------------------------------------------------------------------

-- Also read by the event log's filter. The client caps prefixes at 16 characters.
ns.ADDON_MESSAGE_PREFIX = "WaterDispenser"

--------------------------------------------------------------------------------
-- Target Marker
--------------------------------------------------------------------------------

--[[
	{rt1} Star, {rt2} Circle, {rt3} Diamond, {rt4} Triangle,
	{rt5} Moon, {rt6} Square, {rt7} Cross, {rt8} Skull
]]
ns.TARGET_MARKER = "{rt6}" -- Square
-- The same mark as a texture, for panels that draw a sent line: they don't parse {rtN}.
ns.TARGET_MARKER_TEXTURE = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_6:0|t"

--------------------------------------------------------------------------------
-- Colors
--------------------------------------------------------------------------------

-- Raw hex palette. ns.GetColor (Features/Utilities.lua) turns these into escape codes.
ns.PALETTE = {
	TITLE = "FFD100", -- Gold: Titles, Headers, Section Names
	INFO = "00BBFF", -- Blue: Interactions, Toggles, Links, Keybinds, Slash Commands
	BODY = "FFFFFF", -- White: Descriptions, Options Body Text
	HELP = "CCCCCC", -- Silver: Pro Tips, Helper Text
	TEXT = "FFFFFF", -- White: Messages, Values, Item Names
	ON = "33CC33", -- Green: On
	OFF = "CC3333", -- Red: Off
	SEPARATOR = "AAAAAA", -- Gray: Separators, Dividers
	MUTED = "808080", -- Dark Gray: Meta-data, Version Numbers
	VALUE = "FFFF99", -- Light Yellow: What a Setting Is Set To, in a Menu
}

ns.CLASS_COLORS = {
	DEATHKNIGHT = "C41E3A",
	DRUID = "FF7C0A",
	HUNTER = "AAD372",
	MAGE = "3FC7EB",
	MONK = "00FF98",
	PALADIN = "F48CBA",
	PRIEST = "FFFFFF",
	ROGUE = "FFF468",
	SHAMAN = "0070DD",
	WARLOCK = "8788EE",
	WARRIOR = "C69B6D",
}

--------------------------------------------------------------------------------
-- Item Quality Colors
--------------------------------------------------------------------------------

-- Indexed by the quality GetItemInfo returns. Poor through Heirloom.
ns.ITEM_QUALITY_COLORS = {
	[0] = "9D9D9D",
	[1] = "FFFFFF",
	[2] = "1EFF00",
	[3] = "0070DD",
	[4] = "A335EE",
	[5] = "FF8000",
	[6] = "E6CC80",
	[7] = "00CCFF",
}

--------------------------------------------------------------------------------
-- URLs
--------------------------------------------------------------------------------

ns.LINKS = {
	CURSEFORGE = "https://www.curseforge.com/wow/addons/water-dispenser-revisited",
	GITHUB = "https://github.com/Gogo1951/Water-Dispenser",
	DISCORD = "https://discord.gg/eh8hKq992Q",
	WAGO = "https://addons.wago.io/addons/water-dispenser",
}

--------------------------------------------------------------------------------
-- Classes
--------------------------------------------------------------------------------

--[[
	Ordered class list, holding only the classes this flavor has. Death Knights
	join from Wrath and Monks from Mists, so the amounts grid and the class picker
	never show a class the client can't make.
]]
ns.CLASSES = {
	"DRUID",
	"HUNTER",
	"MAGE",
	"PALADIN",
	"PRIEST",
	"ROGUE",
	"SHAMAN",
	"WARLOCK",
	"WARRIOR",
}

-- The classes later expansions added, and the expansion each arrived in.
local LATER_CLASSES = {
	{ Class = "DEATHKNIGHT", Expansion = 3 },
	{ Class = "MONK", Expansion = 5 },
}

for _, entry in ipairs(LATER_CLASSES) do
	if ns.EXPANSION >= entry.Expansion then
		table.insert(ns.CLASSES, entry.Class)
	end
end

--------------------------------------------------------------------------------
-- Built-in Collection Metadata
--------------------------------------------------------------------------------

-- Shared display order (trade fill, announcement, options sidebar).
ns.BUILTIN_ORDER = { "MageWater", "MageFood", "WarlockHealthstone" }

--[[
	Virtual items the user configures in options; they resolve to a real item ID
	at trade time from the partner's level. Keys match ns.COLLECTIONS, which each
	flavor's Data/<Folder>/Collections-<Folder>.lua declares. Their names come from
	the client (ns.GetItemConfigName), so only the icon lives here, plus NameKey
	when no item's name fits the whole collection.
]]
ns.COLLECTION_META = {
	MageWater = {
		Icon = "Interface\\ICONS\\INV_Drink_18",
	},
	MageFood = {
		Icon = "Interface\\ICONS\\INV_Misc_Food_09",
		-- No game item names every rank, so the label is a translated string rather than the rank-1 Conjured Muffin.
		NameKey = "COLLECTION_NAME_MAGE_FOOD",
	},
	WarlockHealthstone = {
		Icon = "Interface\\ICONS\\INV_Stone_04",
		-- Healthstones are unique, so a trade can only ever carry 0 or 1.
		Unique = true,
	},
}

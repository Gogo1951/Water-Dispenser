local _, ns = ...

local L = ns.L

local AceGUI = LibStub("AceGUI-3.0")

--------------------------------------------------------------------------------
-- Options Kit
--------------------------------------------------------------------------------

-- Every string the shared kit draws, handed over once at load. No panel here has a sound preview.
ns.OptionsKit.SetText({
	example = L["SAMPLE_EXAMPLE"],
	loading = L["LOADING_ITEM"],
	inCombat = L["CHAT_OPTIONS_IN_COMBAT"],
	reset = L["OPTIONS_RESET"],
})

--------------------------------------------------------------------------------
-- Features
--------------------------------------------------------------------------------

--[[
	The root panel's Features section and the mini-map menu are one list: Dispense
	is the menu's block, the rest its More Features rows, in this order on both.
	setting is a path under ns.db[store]; apply writes it with any side effects.
]]
ns.FEATURES = {
	{
		store = "profile",
		setting = "Dispense",
		name = "TAB_DISPENSE",
		caption = "OPTIONS_DISPENSE_MASTER",
		desc = "OPTIONS_DISPENSE_MASTER_DESC",
		block = true,
		apply = function(value)
			ns.SetDispense(value)
		end,
	},
	{
		store = "profile",
		setting = "TradeWindowPanel",
		name = "FEATURE_TRADE_WINDOW_PANEL",
		caption = "OPTIONS_TRADE_WINDOW_PANEL",
		desc = "OPTIONS_TRADE_WINDOW_PANEL_DESC",
		apply = function(value)
			ns.SetTradeWindowPanel(value)
		end,
	},
	{
		store = "profile",
		setting = "Announcements.Enabled",
		name = "FEATURE_ANNOUNCEMENT_MACRO",
		caption = "OPTIONS_ANNOUNCEMENTS_ENABLE",
		desc = "OPTIONS_ANNOUNCEMENTS_ENABLE_DESC",
		apply = function(value)
			ns.SetAnnouncementsEnabled(value)
		end,
	},
	{
		store = "profile",
		setting = "ShowInventoryTooltips",
		name = "FEATURE_OPEN_TRADE_TOOLTIPS",
		caption = "OPTIONS_SHOW_INVENTORY",
		desc = "OPTIONS_SHOW_INVENTORY_DESC",
		apply = function(value)
			ns.db.profile.ShowInventoryTooltips = value
			-- It gates sharing too, so the group needs telling either way.
			ns.RefreshGiveaways()
		end,
	},
	{
		store = "profile",
		setting = "ShowBagTooltips",
		name = "FEATURE_BAG_ITEM_TOOLTIPS",
		caption = "OPTIONS_BAG_TOOLTIPS",
		desc = "OPTIONS_BAG_TOOLTIPS_DESC",
		apply = function(value)
			ns.db.profile.ShowBagTooltips = value
		end,
	},
}

--------------------------------------------------------------------------------
-- Number Entry
--------------------------------------------------------------------------------

--[[
	AceGUI's EditBox grows a small accept button once you start typing, labeled
	with Blizzard's OKAY. "Okay" says nothing about what it will do, so the button
	says Apply.

	Registered as our own widget type rather than patched into the library: AceGUI
	is an external, re-fetched at package time, so an edit there would not survive
	a build -- and the label is Blizzard's global string, which is not ours to
	change for every other add-on in the client.

	Building on AceGUI.WidgetRegistry's EditBox constructor rather than
	AceGUI:Create("EditBox") keeps the widget out of the EditBox pool: it is created
	fresh, and only ever recycled under this type. Guarded throughout, so a future
	AceGUI that renames its internals costs the label and nothing else.
]]
ns.NUMBER_BOX_WIDGET_TYPE = ns.LOCALE_NAME .. "_NumberBox"
if AceGUI and AceGUI.WidgetRegistry and AceGUI.WidgetRegistry.EditBox then
	AceGUI:RegisterWidgetType(ns.NUMBER_BOX_WIDGET_TYPE, function()
		local widget = AceGUI.WidgetRegistry.EditBox()
		widget.type = ns.NUMBER_BOX_WIDGET_TYPE
		if widget.button then
			widget.button:SetText(L["OPTIONS_ITEM_APPLY"])
			-- "Apply" is wider than "Okay"; the stock 40 clips it. 48: past 32, a multiple of 16.
			widget.button:SetWidth(48)
		end
		return widget
	end, 1)
end

--[[
	Every amount on the Dispensed Items panel is a free-typed count of individual
	items, from "1 potion" to "120 water", a range no dropdown short enough to pick
	from covers.

	Blank reads as zero so clearing a field is a way to say "never", and anything
	that is not a number at all is rejected by Validate rather than silently
	becoming one.
]]
local NUMBER_MAX = 1000

function ns.OptionsParseCount(value, maxCount)
	local number = tonumber(value)
	if not number then
		return nil
	end
	number = math.floor(number + 0.5)
	if number < 0 then
		number = 0
	end
	local ceiling = maxCount or NUMBER_MAX
	if number > ceiling then
		number = ceiling
	end
	return number
end

--[[
	AceConfig shows the returned string and refuses the edit, leaving the old value
	in place. maxCount is the per-item cap: 1 for unique items, nothing otherwise.
]]
function ns.OptionsValidateCount(value, maxCount)
	if value == nil or value == "" then
		return true
	end
	if not tonumber(value) then
		return L["OPTIONS_ITEM_COUNT_INVALID"]
	end
	if maxCount and (tonumber(value) or 0) > maxCount then
		return format(L["OPTIONS_ITEM_COUNT_TOO_HIGH"], maxCount)
	end
	return true
end

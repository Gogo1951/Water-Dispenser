local _, ns = ...

local L = ns.L

local AceGUI = LibStub("AceGUI-3.0")

--------------------------------------------------------------------------------
-- Options Kit
--------------------------------------------------------------------------------

-- Every string the shared kit draws, handed over once at load. No panel here has a sound preview or a Reset row.
ns.OptionsKit.SetText({
	example = L["SAMPLE_EXAMPLE"],
	loading = L["LOADING_ITEM"],
	inCombat = L["CHAT_OPTIONS_IN_COMBAT"],
})

--------------------------------------------------------------------------------
-- Features
--------------------------------------------------------------------------------

-- One list for the root panel's Features section and the mini-map menu, in this order on both.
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
		name = "TAB_INVENTORY_TOOLTIPS",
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
	The EditBox's accept button says Apply, not OKAY. Its own widget type, never a
	library patch (AceGUI is re-fetched at package time); built off WidgetRegistry
	so it stays out of the EditBox pool, and guarded so an AceGUI rename costs only
	the label.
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

-- Counts of individual items. Blank reads as zero ("never"); a non-number is rejected by Validate, never coerced.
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

-- maxCount is 1 for a Unique collection, nil otherwise.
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

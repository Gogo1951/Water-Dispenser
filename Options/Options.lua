local _, ns = ...

local L = ns.L

local Kit = ns.OptionsKit

--------------------------------------------------------------------------------
-- Slash Commands
--------------------------------------------------------------------------------

-- /wd opens the options panel. No subcommands. The kit's ns:OpenOptionsPanel refuses in combat.
local function SlashHandler()
	ns:OpenOptionsPanel()
end

SLASH_WATERDISPENSER1 = "/wd"
SlashCmdList["WATERDISPENSER"] = SlashHandler

--------------------------------------------------------------------------------
-- Registration
--------------------------------------------------------------------------------

--[[
	Each panel registers its builder, so every repaint rebuilds it. Runs at PLAYER_LOGIN:
	Profiles needs ns.db. Child order is fixed: General (root) -> Dispense (Dispensed
	Items nested under it) -> Announcements -> Inventory Tooltips -> Profiles ->
	Feedback & Support -> Diagnostic Tools (last).
]]
function ns.RegisterOptionsPanels()
	local mainPanel, mainCategoryID = Kit.RegisterPanel("General", ns.BuildGeneralOptions, L["ADDON_TITLE"])
	-- Read by the Diagnostic Tools mini-map report.
	ns.optionsFrames = { main = mainPanel, categoryID = mainCategoryID }

	Kit.RegisterPanel("Dispenser", ns.BuildDispenserOptions, L["TAB_DISPENSE"])
	Kit.RegisterPanel("DispensedItems", ns.BuildDispensedItemsOptions, L["TAB_DISPENSED_ITEMS"], "Dispenser")
	Kit.PrepareTree("DispensedItems", ns.DispensedItemsHome)
	Kit.RegisterPanel("Announcements", ns.BuildAnnouncementsOptions, L["TAB_ANNOUNCEMENTS"])
	Kit.RegisterPanel("GroupSpares", ns.BuildGroupSparesOptions, L["TAB_INVENTORY_TOOLTIPS"])
	Kit.RegisterPanel("Profiles", ns.BuildProfilesOptions, ns.BuildProfilesOptions().name)
	Kit.RegisterPanel("FeedbackSupport", ns.BuildFeedbackSupportOptions, L["OPTIONS_FEEDBACK"])
	-- The tabs come and go with the enable toggle (see Diagnostics/Diagnostics-Kit.lua).
	Kit.RegisterPanel("Diagnostics", ns.BuildDiagnosticsOptions, ns.DiagnosticsStrings.TAB)
end

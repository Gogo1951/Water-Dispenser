local _, ns = ...

local L = ns.L

local Kit = ns.OptionsKit
local Desc, Spacer = Kit.Desc, Kit.Spacer

--------------------------------------------------------------------------------
-- Tooltip Sharing
--------------------------------------------------------------------------------

-- Sharing is only a question once the tooltips themselves are switched on.
local function TooltipsOff()
	return not (ns.db and ns.db.profile.ShowInventoryTooltips)
end

function ns.BuildGroupSparesOptions()
	return {
		type = "group",
		name = L["TAB_INVENTORY_TOOLTIPS"],
		args = {
			intro = Desc(L["OPTIONS_TOOLTIPS_DESC"], 1),
			spaceIntro = Spacer(2),
			-- The front page and the mini-map menu carry the same switch (ns.FEATURES).
			ShowInventoryTooltips = Kit.FeatureSwitch("ShowInventoryTooltips", 3),
			-- Its own control rather than a sub-option of the player tooltips above, so it needs the gap to read as separate.
			spaceBagTooltips = Spacer(5),
			ShowBagTooltips = Kit.FeatureSwitch("ShowBagTooltips", 6),
			rowShareInventory = Kit.SubToggleRow(4, TooltipsOff, {
				type = "toggle",
				name = L["OPTIONS_SHARE_INVENTORY"],
				desc = L["OPTIONS_SHARE_INVENTORY_DESC"],
				get = Kit.Get("profile", "ShareInventory"),
				set = Kit.Set("profile", "ShareInventory", function()
					ns.RefreshGiveaways()
				end),
			}),
		},
	}
end

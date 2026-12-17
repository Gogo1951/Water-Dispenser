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

--[[
	A tooltip block as one string, each row its left text then its right text, the
	rows a single newline apart so they read as tight as the tooltip draws them.
]]
local function JoinRows(rows)
	local lines = {}
	for _, row in ipairs(rows) do
		lines[#lines + 1] = (row[2] ~= "" and (row[1] .. "  " .. row[2])) or row[1]
	end
	return table.concat(lines, "\n")
end

-- The top rank of a built-in collection carried in the bags, or nil when none is.
local function CarriedTopRank(collectionKey)
	local bestId, bestRank
	for itemId, key in pairs(ns.ITEM_TO_COLLECTION) do
		local rank = ns.ITEM_RANK[itemId] or 0
		if key == collectionKey and (not bestRank or rank > bestRank) and C_Item.GetItemCount(itemId) > 0 then
			bestId, bestRank = itemId, rank
		end
	end
	return bestId
end

-- The bag tooltip block for the first built-in item the player carries and gives out, or nil.
local function BagExampleRows()
	for _, key in ipairs(ns.BUILTIN_ORDER) do
		local rows = ns.BuildBagTooltipRows(CarriedTopRank(key))
		if rows then
			return rows
		end
	end
	return nil
end

local function OpenTradeExampleHidden()
	return TooltipsOff() or not ns.BuildOwnOpenTradeRows()
end

local function BagExampleHidden()
	return not (ns.db and ns.db.profile.ShowBagTooltips) or not BagExampleRows()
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
			exampleOpenTrade = Kit.Example(4.5, OpenTradeExampleHidden, function()
				local rows = ns.BuildOwnOpenTradeRows()
				return rows and JoinRows(rows) or ""
			end),
			exampleBagTooltips = Kit.Example(7, BagExampleHidden, function()
				local rows = BagExampleRows()
				return rows and JoinRows(rows) or ""
			end),
		},
	}
end

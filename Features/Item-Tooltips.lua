local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

--[[
	Pick the path by GameTooltip:HasScript("OnTooltipSetItem"), never by
	TooltipDataProcessor's presence: TBC ships it, but its GameTooltip ignores it.
	Hooking the setter, not OnTooltipSetItem, keeps the line when a tooltip add-on
	clears and refills.
]]

-- Only the post-call path needs this: it fires for merchant, bank and chat-link tooltips too.
local function GetCarriedBagSlot(tooltip)
	local owner = tooltip:GetOwner()
	if not owner then
		return nil
	end

	local slot = owner.GetID and owner:GetID()
	if type(slot) ~= "number" then
		return nil
	end

	local getBagID = owner.GetBagID
	if type(getBagID) ~= "function" then
		return nil
	end
	local ok, bag = pcall(getBagID, owner)
	if ok and type(bag) == "number" and bag >= 0 and bag <= ns.LAST_BAG_INDEX then
		return bag, slot
	end
	return nil
end

-- The fill's own gates, so the line never promises what the fill would refuse.
local function BuildLine(itemId)
	if not itemId then
		return nil
	end
	if not (ns.db and ns.db.profile.ShowBagTooltips and ns.db.profile.Dispense) then
		return nil
	end

	local configKey = ns.GetItemConfigKey(itemId)
	if not configKey then
		return nil
	end
	if not ns.IsItemActiveForPlayer(ns.db.profile.Items[configKey]) then
		return nil
	end

	return ns.BuildTooltipBrandedLine(GetColor("TEXT") .. L["TOOLTIP_WILL_DISPENSE"] .. "|r")
end

local function AddDispenseLine(tooltip, itemId)
	local line = BuildLine(itemId)
	if not line then
		return false
	end
	tooltip:AddLine(" ")
	tooltip:AddLine(line)
	return true
end

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

-- ns.bagTooltipPath is read by the Diagnostic Tools context report.
function ns.SetupItemTooltips()
	if not GameTooltip:HasScript("OnTooltipSetItem") then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
			if GetCarriedBagSlot(tooltip) then
				AddDispenseLine(tooltip, data and data.id)
			end
		end)
		ns.bagTooltipPath = "TooltipDataProcessor"
		return
	end

	--[[
		Bag-scoped by its own arguments, so it survives replacement bag add-ons. It
		runs after the tooltip was sized, so re-Show it or the line draws outside.
	]]
	hooksecurefunc(GameTooltip, "SetBagItem", function(tooltip, bag, slot)
		if type(bag) ~= "number" or bag < 0 or bag > ns.LAST_BAG_INDEX then
			return
		end
		local info = C_Container.GetContainerItemInfo(bag, slot)
		if AddDispenseLine(tooltip, info and info.itemID) then
			tooltip:Show()
		end
	end)
	ns.bagTooltipPath = "SetBagItem"
end

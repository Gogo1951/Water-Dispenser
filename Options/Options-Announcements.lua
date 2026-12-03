local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

local Kit = ns.OptionsKit
local Desc, Spacer = Kit.Desc, Kit.Spacer

--------------------------------------------------------------------------------
-- Live Preview
--------------------------------------------------------------------------------

local function GetPreviewText()
	-- Its own notice: the empty one would tell the player to restock bags that are fine.
	if not (ns.db and ns.db.profile.Dispense) then
		return GetColor("MUTED") .. L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] .. "|r"
	end
	if ns.BuildAnnouncementMessage then
		local message = ns.BuildAnnouncementMessage()
		if message then
			-- HELP, not TEXT: in white it reads as the panel's own copy. The tint re-opens after each link's |r.
			local help = GetColor("HELP")
			message = message:gsub(ns.TARGET_MARKER:gsub("%p", "%%%0"), ns.TARGET_MARKER_TEXTURE, 1)
			return help .. message:gsub("|r", "|r" .. help) .. "|r"
		end
	end
	return GetColor("MUTED") .. L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] .. "|r"
end

--------------------------------------------------------------------------------
-- Options Table
--------------------------------------------------------------------------------

function ns.BuildAnnouncementsOptions()
	return {
		type = "group",
		name = L["TAB_ANNOUNCEMENTS"],
		args = {
			intro = Desc(L["OPTIONS_ANNOUNCEMENTS_DESC"], 1),
			spaceIntro = Spacer(2),
			enable = Kit.FeatureSwitch("Announcements.Enabled", 3),
			-- Unlabeled, without the channel slash and untruncated, so a long list previews in full.
			spacePreview0 = Spacer(20),
			previewBody = {
				type = "description",
				fontSize = "medium",
				order = 21,
				name = function()
					return GetPreviewText()
				end,
			},
		},
	}
end

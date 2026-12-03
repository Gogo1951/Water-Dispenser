local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

local Kit = ns.OptionsKit
local Header, Desc, Spacer = Kit.Header, Kit.Desc, Kit.Spacer

--------------------------------------------------------------------------------
-- General Settings Table
--------------------------------------------------------------------------------

function ns.BuildGeneralOptions()
	return {
		type = "group",
		name = L["ADDON_TITLE"],
		args = {
			descIntro = Desc(L["OPTIONS_DESCRIPTION"], 1),
			space0 = Spacer(2),
			showWelcome = {
				type = "toggle",
				width = "full",
				name = L["OPTIONS_WELCOME_MESSAGE"],
				desc = L["OPTIONS_WELCOME_MESSAGE_DESC"],
				order = 4,
				get = Kit.Get("profile", "showWelcome"),
				set = Kit.Set("profile", "showWelcome"),
			},
			MinimapButton = {
				type = "toggle",
				width = "full",
				name = L["OPTIONS_MINIMAP"],
				desc = L["OPTIONS_MINIMAP_DESC"],
				order = 5,
				-- Reads/writes the LibDBIcon hide flag; the label reads "Enable", so the stored value is inverted.
				get = function()
					return not ns.db.profile.minimap.hide
				end,
				set = function(_, value)
					ns.db.profile.minimap.hide = not value
					ns:ApplyMinimapButton()
					ns.RefreshSettings()
				end,
			},
			spaceFeatures0 = Spacer(10),
			headerFeatures = Header(L["OPTIONS_FEATURES_HEADER"], 11),
			spaceFeatures1 = Spacer(12),
			-- Built from ns.FEATURES, the same list as the mini-map menu, in its order.
			features = Kit.FeatureSwitches(13),
			spaceCommands0 = Spacer(20),
			headerCommands = Header(L["OPTIONS_COMMANDS_HEADER"], 21),
			spaceCommands1 = Spacer(22),
			descCommands = Desc(
				GetColor("INFO") .. L["OPTIONS_COMMAND"] .. "|r" .. "  " .. L["OPTIONS_COMMAND_DESCRIPTION"],
				23
			),
		},
	}
end

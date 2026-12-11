local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

local Kit = ns.OptionsKit
local Desc, Spacer = Kit.Desc, Kit.Spacer

--------------------------------------------------------------------------------
-- Message Composer
--------------------------------------------------------------------------------

-- The message row's cells total Kit.ROW_WIDTH: caption, marker, box, sign-off.
local MESSAGE_LABEL_WIDTH = 0.9
local MESSAGE_MARKER_WIDTH = 0.15
-- Wide enough for "// Water Dispenser", the Short Name in full.
local MESSAGE_SIGN_OFF_WIDTH = 0.75
local MESSAGE_INPUT_WIDTH = Kit.ROW_WIDTH - MESSAGE_LABEL_WIDTH - MESSAGE_MARKER_WIDTH - MESSAGE_SIGN_OFF_WIDTH
-- The lines under the box start under it, held clear of the caption and the marker.
local HINT_INDENT = MESSAGE_LABEL_WIDTH + MESSAGE_MARKER_WIDTH

local function Settings()
	return ns.db.profile.Announcements
end

local function SwitchedOff()
	return not Settings().Enabled
end

local function Trim(value)
	return (value or ""):match("^%s*(.-)%s*$")
end

local languageValues, languageSorting

local function LanguageChoices()
	if not languageValues then
		languageValues, languageSorting = {}, {}
		for _, language in ipairs(ns.MESSAGE_LANGUAGES) do
			languageValues[language.locale] = language.name
			languageSorting[#languageSorting + 1] = language.locale
		end
	end
	return languageValues, languageSorting
end

local function HintRow(order, hidden, line)
	line.width = Kit.ROW_WIDTH - HINT_INDENT
	return Kit.Row(order, hidden, { Kit.Label(" ", nil, HINT_INDENT), line })
end

local function MessageRow(order)
	return Kit.Row(order, SwitchedOff, {
		Kit.Label(
			L["OPTIONS_ANNOUNCEMENTS_MESSAGE"],
			nil,
			MESSAGE_LABEL_WIDTH,
			L["OPTIONS_ANNOUNCEMENTS_MESSAGE_DESC"]
		),
		Kit.Label(ns.TARGET_MARKER_TEXTURE, nil, MESSAGE_MARKER_WIDTH, L["OPTIONS_ANNOUNCEMENTS_SIGN_OFF_DESC"]),
		{
			type = "input",
			name = "",
			desc = L["OPTIONS_ANNOUNCEMENTS_MESSAGE_DESC"],
			width = MESSAGE_INPUT_WIDTH,
			get = function()
				return Settings().Message
			end,
			set = function(_, value)
				Settings().Message = Trim(value)
				ns.RefreshGiveaways()
				ns.RefreshSettings()
			end,
		},
		Kit.Label(
			GetColor("SEPARATOR") .. "// " .. L["ADDON_SHORT_NAME"] .. "|r",
			nil,
			MESSAGE_SIGN_OFF_WIDTH,
			L["OPTIONS_ANNOUNCEMENTS_SIGN_OFF_DESC"]
		),
	})
end

local function TokensText()
	local info, help = GetColor("INFO"), GetColor("HELP")
	return help
		.. L["OPTIONS_ANNOUNCEMENTS_TOKENS"]:format(
			info .. "{items}" .. help,
			info .. "{water}" .. help,
			info .. "{food}" .. help
		)
		.. "|r"
end

-- Measured with what the bags hold now and the channel the macro would use, as the macro itself is.
local function TooLong()
	if SwitchedOff() then
		return false
	end
	local parts, counts = ns.BuildAnnouncementParts()
	return ns.IsAnnouncementTooLong(Settings().Message, parts, counts)
end

--------------------------------------------------------------------------------
-- Example
--------------------------------------------------------------------------------

-- Gone with the switch, and with empty text, which leaves the macro empty.
local function ExampleHidden()
	return SwitchedOff() or (Settings().Message or "") == ""
end

-- The macro as the group reads it: "[Party] [You]: ...", the list untruncated so a long one previews in full.
local function ExampleLine()
	--[[
		Dispense off is its own notice: the generic empty one tells the player to
		restock bags that are fine, when the cause is one toggle on another panel.
	]]
	if not ns.db.profile.Dispense then
		return GetColor("MUTED") .. L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] .. "|r"
	end
	local message = ns.BuildAnnouncementMessage()
	if not message then
		return GetColor("MUTED") .. L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] .. "|r"
	end
	return Kit.SentLine("PARTY", message)
end

--------------------------------------------------------------------------------
-- Options Table
--------------------------------------------------------------------------------

function ns.BuildAnnouncementsOptions()
	local values, sorting = LanguageChoices()
	return {
		type = "group",
		name = L["TAB_ANNOUNCEMENTS"],
		args = {
			intro = Desc(L["OPTIONS_ANNOUNCEMENTS_DESC"], 1),
			spaceIntro = Spacer(2),
			enable = Kit.FeatureSwitch("Announcements.Enabled", 3),
			spaceComposer = Spacer(4, SwitchedOff),
			messageLanguage = Kit.LabelRow(5, SwitchedOff, L["SEND_MESSAGES_IN"], {
				type = "select",
				desc = L["SEND_MESSAGES_IN_DESC"],
				values = values,
				sorting = sorting,
				get = function()
					return ns.GetMessageLanguage()
				end,
				set = function(_, value)
					ns.SetMessageLanguage(value)
				end,
			}),
			spaceMessage = Spacer(6, SwitchedOff),
			message = MessageRow(7),
			tokens = HintRow(8, SwitchedOff, {
				type = "description",
				name = TokensText,
				fontSize = "medium",
			}),
			tooLong = HintRow(9, function()
				return not TooLong()
			end, Kit.WarningLine(L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"], TooLong)),
			reset = Kit.ResetRow(10, SwitchedOff, " ", L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"], function()
				return Settings().Message == ns.GetDefaultAnnouncement()
			end, function()
				Settings().Message = ns.GetDefaultAnnouncement()
				ns.RefreshGiveaways()
			end),
			example = Kit.Example(20, ExampleHidden, ExampleLine),
		},
	}
end

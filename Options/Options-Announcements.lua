local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

local Kit = ns.OptionsKit
local Desc, Spacer = Kit.Desc, Kit.Spacer

--------------------------------------------------------------------------------
-- Closing Line
--------------------------------------------------------------------------------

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

-- Measured with what the bags hold now and the channel the macro would use, as the macro itself is.
local function TooLong()
	if SwitchedOff() then
		return false
	end
	return ns.IsAnnouncementTooLong(Settings().Closing, ns.BuildAnnouncementParts())
end

-- The warning sits under the box, held clear of the caption column.
local function WarningRow(order)
	local warning = Kit.WarningLine(L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"], TooLong)
	warning.width = Kit.CONTROL_WIDTH
	return Kit.Row(order, function()
		return not TooLong()
	end, { Kit.Label(" ", nil, Kit.LABEL_WIDTH), warning })
end

--------------------------------------------------------------------------------
-- Example
--------------------------------------------------------------------------------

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
			spaceClosing = Spacer(6, SwitchedOff),
			closing = Kit.LabelRow(7, SwitchedOff, L["OPTIONS_ANNOUNCEMENTS_CLOSING"], {
				type = "input",
				desc = L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"],
				get = function()
					return Settings().Closing
				end,
				set = function(_, value)
					Settings().Closing = Trim(value)
					ns.RefreshGiveaways()
					ns.RefreshSettings()
				end,
			}),
			tooLong = WarningRow(8),
			reset = Kit.ResetRow(10, SwitchedOff, " ", L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"], function()
				return Settings().Closing == ns.GetDefaultClosing()
			end, function()
				Settings().Closing = ns.GetDefaultClosing()
				ns.RefreshGiveaways()
			end),
			example = Kit.Example(20, SwitchedOff, ExampleLine),
		},
	}
end

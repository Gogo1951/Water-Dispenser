local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

--[[
	Water Dispenser never calls SendChatMessage: the player fires the "- Dispenser"
	macro, so this file has no send path, only ns.PrintMessage.
]]

--------------------------------------------------------------------------------
-- Chat Output
--------------------------------------------------------------------------------

--[[
	The add-on's one branded line: |cff[INFO]Name|r |cff[SEPARATOR]//|r
	|cff[TEXT]Message|r, so prints and tooltip blocks can never brand the add-on
	differently, and a locale body stays the body alone. Prints lead with the Full
	Name; a block added to another tooltip leads with the Short Name.
]]
local function BrandedLine(name, message)
	return GetColor("INFO")
		.. name
		.. "|r "
		.. GetColor("SEPARATOR")
		.. "//"
		.. "|r "
		.. GetColor("TEXT")
		.. tostring(message)
		.. "|r"
end

function ns.BuildBrandedLine(message)
	return BrandedLine(L["ADDON_TITLE"], message)
end

-- Heads the blocks Features/Group-Spares.lua and Features/Item-Tooltips.lua add to other tooltips.
function ns.BuildTooltipBrandedLine(message)
	return BrandedLine(L["ADDON_SHORT_NAME"], message)
end

-- The chat print's full line, title // message [detail]; the options panel's Example lines show exactly this.
function ns.BuildPrintLine(message, detail)
	local line = ns.BuildBrandedLine(message)
	if detail then
		line = line .. " " .. GetColor("MUTED") .. tostring(detail) .. "|r"
	end
	return line
end

function ns:PrintMessage(message, detail)
	print(ns.BuildPrintLine(message, detail))
end

--------------------------------------------------------------------------------
-- Constants
--------------------------------------------------------------------------------

-- Leading "- " sorts it to the top of the macro list; under 16 chars because WoW truncates longer names.
local MACRO_NAME = "- Dispenser"

-- Matches the add-on branding.
local MACRO_ICON = "INV_Drink_18"

-- Blizzard's macro body limit; bodies are truncated to fit, so an update never fails.
local MACRO_BODY_LIMIT = ns.CHAT_MESSAGE_MAX_LENGTH

-- Debounce window: coalesces bursts of BAG_UPDATE_DELAYED into one update.
local UPDATE_DEBOUNCE = 0.25

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

-- A macro update was deferred by combat; replayed on PLAYER_REGEN_ENABLED.
local pendingCombatUpdate = false

local updateTimer

-- Latches the "macro slots full" warning to once until a slot frees up.
local macroFullWarned = false

--[[
	Body last written to the macro. Bags settle far more often than the giveaway
	list actually changes, so an unchanged body skips the write entirely.
]]
local lastMacroBody = nil

--------------------------------------------------------------------------------
-- Channel Resolution
--------------------------------------------------------------------------------

--[[
	The add-on's one group-channel resolver, shared with Features/Group-Spares.lua so
	a chat body and an addon message can never disagree about where the player is.
	Instance chat comes first: a battleground raid is an instance group, and RAID
	there routes to a home raid the player is not in.
]]
function ns.GetGroupChatChannel()
	if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
		return "INSTANCE_CHAT"
	end
	if IsInRaid() then
		return "RAID"
	end
	if IsInGroup() then
		return "PARTY"
	end
	return nil
end

-- The macro body's leading channel slash; ungrouped falls through to /s.
local CHANNEL_SLASH = {
	INSTANCE_CHAT = "/i ",
	RAID = "/raid ",
	PARTY = "/p ",
}

local function ChannelSlash()
	return CHANNEL_SLASH[ns.GetGroupChatChannel()] or "/s "
end

--------------------------------------------------------------------------------
-- Message Builder
--------------------------------------------------------------------------------

function ns.BuildAnnouncementPart(label, count, includeQuantity)
	if includeQuantity then
		return format(L["FORMAT_ITEM_COUNT"], label, count)
	end
	return label
end

--[[
	From the bags: the list's parts for {items}, and how many of each collection are
	on offer, keyed by collection, for {water} and {food}. nil when there is nothing
	to announce.
]]
local function BuildAnnouncementParts()
	if not ns.BuildAnnouncementSnapshot then
		return nil
	end

	local entries = ns.BuildAnnouncementSnapshot()
	if not entries or #entries == 0 then
		return nil
	end

	local parts, counts = {}, {}
	for _, entry in ipairs(entries) do
		local label = entry.Link or ("[" .. (entry.Name or "?") .. "]")
		parts[#parts + 1] = ns.BuildAnnouncementPart(label, entry.Count, entry.IncludeQuantity)
		if entry.Collection then
			counts[entry.Collection] = entry.Count
		end
	end
	return parts, counts
end

-- The options panel's Example and Too Long check measure with the same parts the macro uses.
ns.BuildAnnouncementParts = BuildAnnouncementParts

--[[
	The sent format, "{rtN} Message // Short Name", is assembled here rather than per
	locale: the marker leads and the Short Name trails on every client.
]]
local function AnnouncementPrefix()
	return ns.TARGET_MARKER .. " "
end

local function AnnouncementSuffix()
	return " // " .. L["ADDON_SHORT_NAME"]
end

-- The player's saved wording, which never holds the marker or the sign-off.
local function SavedText()
	local announcements = ns.db and ns.db.profile.Announcements
	return announcements and announcements.Message or ""
end

--[[
	Tokens are {word} placeholders, each replaced through a function, so a stray % in
	the player's text can never break the fill. {items} is the item list, {water} and
	{food} how many conjured water and food are on offer.
]]
local function FillTokens(text, list, counts)
	counts = counts or {}
	local body = text:gsub("{items}", function()
		return list
	end)
	body = body:gsub("{water}", function()
		return tostring(counts.MageWater or 0)
	end)
	body = body:gsub("{food}", function()
		return tostring(counts.MageFood or 0)
	end)
	return body
end

local function WrapMessage(body)
	return AnnouncementPrefix() .. body .. AnnouncementSuffix()
end

-- The announcement as typed, however long, untruncated and without the channel slash.
function ns.FillAnnouncement(text, parts, counts)
	return WrapMessage(FillTokens(text, ns.JoinList(parts, ns.GetAnnouncementAndWord()), counts))
end

--------------------------------------------------------------------------------
-- Macro Body
--------------------------------------------------------------------------------

local TRUNCATION_SUFFIX = " ..."

--[[
	The macro line for `text`, the list cut at part boundaries until it fits:
	SendChatMessage rejects a broken item link, and item names can contain commas.
	nil when even one item leaves it too long, which only the player's own words can do.
	A period right after {items} is dropped when the list is cut, so the line doesn't end up with four dots.
]]
local function FitMacroBody(text, parts, counts, channelSlash)
	local full = channelSlash .. ns.FillAnnouncement(text, parts, counts)
	if #full <= MACRO_BODY_LIMIT then
		return full, #parts, #full
	end
	local cutText = (text:gsub("{items}%.", "{items}"))
	for kept = #parts - 1, 1, -1 do
		local list = table.concat(parts, ", ", 1, kept) .. TRUNCATION_SUFFIX
		local body = channelSlash .. WrapMessage(FillTokens(cutText, list, counts))
		if #body <= MACRO_BODY_LIMIT then
			return body, kept, #full
		end
	end
	return nil, 0, #full
end

--[[
	Pure, so the Message Length report measures with it. text and counts default to
	the saved wording and none. Empty text leaves the body empty; wording too long to
	fit even with one item gives way to the default text in the chosen language, and
	what the player typed is kept. Returns the body, the parts kept, and the
	untruncated length in bytes.
]]
function ns.BuildAnnouncementMacroBody(parts, channelSlash, counts, text)
	text = text or SavedText()
	if text == "" then
		return "", 0, 0
	end
	local body, kept, fullLength = FitMacroBody(text, parts, counts, channelSlash)
	if body then
		return body, kept, fullLength
	end
	body, kept = FitMacroBody(ns.GetDefaultAnnouncement(), parts, counts, channelSlash)
	return body or "", kept, fullLength
end

-- True while `text` can't fit the macro even with the list cut to one item, so the default goes out instead.
function ns.IsAnnouncementTooLong(text, parts, counts, channelSlash)
	if not text or text == "" then
		return false
	end
	return FitMacroBody(text, parts or {}, counts, channelSlash or ChannelSlash()) == nil
end

--[[
	The macro's message without the channel slash or truncation, so a long list
	previews in full: for the options panel's Example and Diagnostics. nil when
	there is nothing to announce or the saved text is empty.
]]
function ns.BuildAnnouncementMessage()
	local parts, counts = BuildAnnouncementParts()
	local text = SavedText()
	if not parts or text == "" then
		return nil
	end
	if ns.IsAnnouncementTooLong(text, parts, counts) then
		text = ns.GetDefaultAnnouncement()
	end
	return ns.FillAnnouncement(text, parts, counts)
end

local function BuildMacroBody()
	local parts, counts = BuildAnnouncementParts()
	if not parts then
		-- An empty body, so firing the macro does nothing.
		return ""
	end
	return (ns.BuildAnnouncementMacroBody(parts, ChannelSlash(), counts))
end

--------------------------------------------------------------------------------
-- Macro Slot Management
--------------------------------------------------------------------------------

local function GetAnnouncementMacroIndex()
	return GetMacroIndexByName(MACRO_NAME) or 0
end

local function HasAnnouncementMacro()
	return GetAnnouncementMacroIndex() ~= 0
end

--[[
	Reconciles the per-character macro to ns.db.profile.Announcements.Enabled:
	create on first enable, edit when the body changes, delete when disabled. Chat
	output only on delete and slots-full; creation and routine refreshes stay silent.
]]
local function SyncMacroState()
	if not ns.db or not ns.db.profile.Announcements then
		return
	end

	local enabled = ns.db.profile.Announcements.Enabled
	local exists = HasAnnouncementMacro()

	if enabled then
		local body = BuildMacroBody()
		if exists then
			if body ~= lastMacroBody then
				EditMacro(GetAnnouncementMacroIndex(), MACRO_NAME, MACRO_ICON, body)
				lastMacroBody = body
			end
			macroFullWarned = false
		else
			-- 1 = per-character macro slot, so each alt gets its own body.
			local newIndex = CreateMacro(MACRO_NAME, MACRO_ICON, body, 1)
			if not newIndex or newIndex == 0 then
				lastMacroBody = nil
				if not macroFullWarned then
					macroFullWarned = true
					ns:PrintMessage(L["CHAT_MACRO_FULL"])
				end
				return
			end
			lastMacroBody = body
			macroFullWarned = false
		end
	elseif exists then
		DeleteMacro(GetAnnouncementMacroIndex())
		lastMacroBody = nil
		ns:PrintMessage(L["CHAT_MACRO_DELETED"])
	end
end

--------------------------------------------------------------------------------
-- Auto-Update Plumbing
--------------------------------------------------------------------------------

-- Debounced sync; triggers inside the window collapse to a single SyncMacroState call.
local function ScheduleUpdate()
	if updateTimer then
		return
	end
	updateTimer = C_Timer.NewTimer(UPDATE_DEBOUNCE, function()
		updateTimer = nil
		if ns.IsInCombat() then
			pendingCombatUpdate = true
			return
		end
		SyncMacroState()
	end)
end

-- Public so ns.RefreshGiveaways can refresh the macro after a settings change.
ns.RefreshAnnouncementMacro = ScheduleUpdate

--[[
	The only place the macro switch is written. The Announcements panel, the front
	page's Features switch and the mini-map menu's More Features row all route
	through here, so each repaints the others. The macro is auto-managed: enabling
	creates it, disabling deletes it.
]]
function ns.SetAnnouncementsEnabled(value)
	local announcements = ns.db and ns.db.profile.Announcements
	if not announcements then
		return
	end
	announcements.Enabled = value and true or false
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

-- Swaps in the new language's default only while the text still equals the old one's, so the player's own wording is never replaced.
function ns.SetMessageLanguage(value)
	local announcements = ns.db and ns.db.profile.Announcements
	if not announcements then
		return
	end
	if announcements.Message == ns.GetDefaultAnnouncement(ns.GetMessageLanguage()) then
		announcements.Message = ns.GetDefaultAnnouncement(value)
	end
	ns.db.profile.messageLanguage = value
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

--------------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------------

-- The macro's bookkeeping, copied for the Diagnostic Tools Announcement Macro and Message Length reports. Builds nothing.
function ns.GetAnnouncementState()
	-- Ungrouped falls through to /s, so it is a candidate beside every channel's own slash.
	local longest = "/s "
	for _, slash in pairs(CHANNEL_SLASH) do
		if #slash > #longest then
			longest = slash
		end
	end
	return {
		MacroName = MACRO_NAME,
		Index = GetAnnouncementMacroIndex(),
		ChannelSlash = ChannelSlash(),
		LongestChannelSlash = longest,
		LastMacroBody = lastMacroBody,
		UpdatePending = updateTimer ~= nil,
		PendingCombatUpdate = pendingCombatUpdate,
		MacroFullWarned = macroFullWarned,
	}
end

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

function ns.InitAnnouncements()
	-- Bag changes. BAG_UPDATE_DELAYED fires once after a batch settles.
	ns.RegisterEvent("BAG_UPDATE_DELAYED", function()
		ScheduleUpdate()
	end)

	-- The channel slash may change.
	ns.RegisterEvent("GROUP_ROSTER_UPDATE", function()
		ScheduleUpdate()
	end)

	-- Item names are cached by now.
	ns.RegisterEvent("PLAYER_ENTERING_WORLD", function()
		ScheduleUpdate()
	end)

	ns.RegisterEvent("PLAYER_REGEN_ENABLED", function()
		if pendingCombatUpdate then
			pendingCombatUpdate = false
			ScheduleUpdate()
		end
	end)
end

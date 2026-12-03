local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

-- Never calls SendChatMessage: the player fires the macro, so there is no send path.

--------------------------------------------------------------------------------
-- Chat Output
--------------------------------------------------------------------------------

--[[
	The one branded line, so prints and tooltip blocks never brand the add-on differently.
	Prints lead with the Full Name; tooltip blocks with the Short Name.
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

-- The options panel's Example lines show exactly this.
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

-- Bodies are truncated to fit, so an update never fails.
local MACRO_BODY_LIMIT = ns.CHAT_MESSAGE_MAX_LENGTH

local UPDATE_DEBOUNCE = 0.25

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

local pendingCombatUpdate = false

local updateTimer

local macroFullWarned = false

local lastMacroBody = nil

--------------------------------------------------------------------------------
-- Channel Resolution
--------------------------------------------------------------------------------

--[[
	Shared with Features/Group-Spares.lua. Instance chat first: in a battleground raid,
	RAID routes to a home raid the player isn't in.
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

local function BuildAnnouncementParts()
	if not ns.BuildAnnouncementSnapshot then
		return nil
	end

	local entries = ns.BuildAnnouncementSnapshot()
	if not entries or #entries == 0 then
		return nil
	end

	local parts = {}
	for _, entry in ipairs(entries) do
		local label = entry.Link or ("[" .. (entry.Name or "?") .. "]")
		parts[#parts + 1] = ns.BuildAnnouncementPart(label, entry.Count, entry.IncludeQuantity)
	end
	return parts
end

-- Assembled here, not per locale: the marker leads and the Short Name trails on every client.
local function AnnouncementPrefix()
	return ns.TARGET_MARKER .. " "
end

local function AnnouncementSuffix()
	return " // " .. L["ADDON_SHORT_NAME"]
end

--[[
	Two pieces, not one format, so the macro builder can lay the lead once and truncate
	at part boundaries. A sent body drops its closing period, ASCII or full-width.
]]
local function BodyTemplateParts()
	local template = L["ANNOUNCEMENTS_BODY"]
	local head, tail = template:match("^(.-)%%s(.*)$")
	if not head then
		head, tail = template, ""
	end
	tail = tail:gsub("%s*%.$", ""):gsub("\227\128\130$", "")
	return head, tail
end

-- No channel slash, no truncation: for the live preview and Diagnostics.
function ns.BuildAnnouncementMessage()
	local parts = BuildAnnouncementParts()
	if not parts then
		return nil
	end
	local head, tail = BodyTemplateParts()
	return AnnouncementPrefix() .. head .. ns.JoinList(parts) .. tail .. AnnouncementSuffix()
end

--------------------------------------------------------------------------------
-- Macro Body
--------------------------------------------------------------------------------

local TRUNCATION_SUFFIX = " ..."

--[[
	Truncates only at part boundaries: SendChatMessage rejects a broken item link, and
	item names can contain commas. Pure, so the Message Length report measures with it.
	Returns the body, the parts kept, and the untruncated length in bytes.
]]
function ns.BuildAnnouncementMacroBody(parts, channelSlash)
	local head, tail = BodyTemplateParts()
	local lead = channelSlash .. AnnouncementPrefix() .. head
	local suffix = AnnouncementSuffix()
	local full = lead .. ns.JoinList(parts) .. tail .. suffix
	if #full <= MACRO_BODY_LIMIT then
		return full, #parts, #full
	end

	local budget = MACRO_BODY_LIMIT - #TRUNCATION_SUFFIX - #suffix
	local body = lead
	local appended = 0
	for _, part in ipairs(parts) do
		local piece = (appended == 0) and part or (", " .. part)
		if #body + #piece > budget then
			break
		end
		body = body .. piece
		appended = appended + 1
	end
	return body .. TRUNCATION_SUFFIX .. suffix, appended, #full
end

local function BuildMacroBody()
	local parts = BuildAnnouncementParts()
	if not parts then
		-- An empty body, so firing the macro does nothing.
		return ""
	end
	return (ns.BuildAnnouncementMacroBody(parts, ChannelSlash()))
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

-- Prints only on delete and slots-full; creating and refreshing stay silent.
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

ns.RefreshAnnouncementMacro = ScheduleUpdate

-- The only writer of the macro switch; every copy of it routes here, so each repaints the others.
function ns.SetAnnouncementsEnabled(value)
	local announcements = ns.db and ns.db.profile.Announcements
	if not announcements then
		return
	end
	announcements.Enabled = value and true or false
	ns.RefreshGiveaways()
	ns.RefreshSettings()
end

--------------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------------

-- For the Announcement Macro and Message Length reports. Builds nothing.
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

local ADDON_NAME, ns = ...

local L = ns.L

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

ns.State = {
	Trade = {
		Active = false,
		Class = nil,
		-- The partner's class as the client names it, gendered for them, for display.
		ClassName = nil,
		Level = nil,
		Party = false,
		-- Whether the partner shares the player's guild, for items gated to guildies.
		Guild = false,
		-- Captured at TRADE_SHOW: UnitName("NPC") is gone by the time the trade closes.
		Partner = nil,
		--[[
			Feed the trade panel's status line. Note is a trade-wide reason (dispensing
			off, the window just cleared); HoldReasons and ShortNotes are the last fill
			pass's per-item hold-backs, keyed by config key; Status is the line shown.
		]]
		Note = nil,
		HoldReasons = {},
		ShortNotes = {},
		Status = nil,
	},
	MissingStack = false,
}

--------------------------------------------------------------------------------
-- Version
--------------------------------------------------------------------------------

local function GetVersion()
	-- No legacy fallback: GetAddOnMetadata is gone on every supported client.
	local version = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")
	if not version or version:find("@") then
		return "Dev"
	end
	return version
end

ns.Version = GetVersion()

--------------------------------------------------------------------------------
-- Event Dispatcher
--------------------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
local eventHandlers = {}

-- Registered events, deduped in first-seen order; the Diagnostics probe reads this so its list can't drift.
ns.EVENT_NAMES = {}
local seenEvents = {}

-- Trailing unit tokens filter the event to those units; the first registration of an event fixes its filter, since RegisterUnitEvent binds per frame-and-event and every module shares this frame.
function ns.RegisterEvent(event, handler, ...)
	if not seenEvents[event] then
		seenEvents[event] = true
		ns.EVENT_NAMES[#ns.EVENT_NAMES + 1] = event
	end
	if not eventHandlers[event] then
		-- pcall-guarded: RegisterEvent errors on a name invalid for this client, so skip it cleanly.
		local ok
		if select("#", ...) > 0 then
			ok = pcall(eventFrame.RegisterUnitEvent, eventFrame, event, ...)
		else
			ok = pcall(eventFrame.RegisterEvent, eventFrame, event)
		end
		if not ok then
			return
		end
		eventHandlers[event] = {}
	end
	table.insert(eventHandlers[event], handler)
end

-- Drops one handler, and the frame's registration once the event has none left. ns.EVENT_NAMES keeps the name.
function ns.UnregisterEvent(event, handler)
	local handlers = eventHandlers[event]
	if not handlers then
		return
	end
	for index = #handlers, 1, -1 do
		if handlers[index] == handler then
			table.remove(handlers, index)
		end
	end
	if #handlers == 0 then
		eventFrame:UnregisterEvent(event)
		eventHandlers[event] = nil
	end
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
	-- The boolean first, so the tap costs nothing while logging is off.
	if ns.diagnostics.logging then
		ns:LogEvent(event, ...)
	end
	local handlers = eventHandlers[event]
	if not handlers then
		return
	end
	for _, handler in ipairs(handlers) do
		handler(event, ...)
	end
end)

--------------------------------------------------------------------------------
-- Addon Lifecycle
--------------------------------------------------------------------------------

--[[
    Characters from another game version, dropped without a word. AceDB keys
    a character "Name - Realm" on realm clients and "First Last" on the
    realm-free ones (WoW Forever), so a saved key shaped the other way from
    the one being played came from a copied WTF folder: its char section,
    its profile choice and, unless someone still uses it, its own profile go.
]]
local REALM_KEY_SEPARATOR = " - "

---@param characterKey any
---@param realmClient boolean
---@return boolean
local function IsOtherClientKey(characterKey, realmClient)
	if type(characterKey) ~= "string" then
		return true
	end
	return (characterKey:find(REALM_KEY_SEPARATOR, 1, true) ~= nil) ~= realmClient
end

---@param sv table # the saved table, or one of its namespaces
---@param realmClient boolean
---@param profilesInUse table<string, boolean>
---@return nil
local function PruneSavedTable(sv, realmClient, profilesInUse)
	local pruned = {}
	for _, section in ipairs({ "char", "profileKeys" }) do
		local characters = sv[section]
		if type(characters) == "table" then
			for characterKey in pairs(characters) do
				if IsOtherClientKey(characterKey, realmClient) then
					characters[characterKey] = nil
					pruned[characterKey] = true
				end
			end
		end
	end
	if type(sv.profiles) == "table" then
		for characterKey in pairs(pruned) do
			if not profilesInUse[characterKey] then
				sv.profiles[characterKey] = nil
			end
		end
	end
end

---@return nil
local function PruneOtherClientCharacters()
	local currentKey = ns.db.keys and ns.db.keys.char
	local sv = ns.db.sv
	if type(currentKey) ~= "string" or type(sv) ~= "table" then
		return
	end
	local realmClient = currentKey:find(REALM_KEY_SEPARATOR, 1, true) ~= nil
	local profilesInUse = { [ns.db.keys.profile or ""] = true }
	for characterKey, profileName in pairs(sv.profileKeys or {}) do
		if not IsOtherClientKey(characterKey, realmClient) then
			profilesInUse[profileName] = true
		end
	end
	PruneSavedTable(sv, realmClient, profilesInUse)
	for _, namespace in pairs(sv.namespaces or {}) do
		if type(namespace) == "table" then
			PruneSavedTable(namespace, realmClient, profilesInUse)
		end
	end
end

--[[
	MIGRATION (remove after 2027-01-10): before Send Messages In, the announcement
	macro always spoke the client's language. A profile with the macro on keeps
	announcing in that language: it gets the client's locale as its message language
	and, where no closing line was saved, that language's default. Reads the raw saved table
	before AceDB fills in defaults; runs once per account, so a later pick of English sticks.
]]
local function MigrateMessageLanguage()
	local sv = _G[ns.SAVED_VARIABLES_NAME]
	if type(sv) ~= "table" or sv.messageLanguageMigrated then
		return
	end
	local locale = GetLocale()
	if locale == ns.DEFAULT_MESSAGE_LANGUAGE or not ns.GetMessageLanguageInfo(locale) then
		return
	end
	for _, profile in pairs(type(sv.profiles) == "table" and sv.profiles or {}) do
		if type(profile) == "table" and profile.messageLanguage == nil then
			local announcements = profile.Announcements
			if type(announcements) ~= "table" then
				announcements = {}
				profile.Announcements = announcements
			end
			-- The macro ships on, so an unsaved switch is on.
			if announcements.Enabled ~= false then
				profile.messageLanguage = locale
				if announcements.Closing == nil then
					announcements.Closing = ns.GetDefaultClosing(locale)
				end
			end
		end
	end
end

--[[
	MIGRATION (remove after 2027-03-13): the announcement's Message box, with its
	{items}, {water} and {food} tokens, gave way to a closing line after a list
	sentence the add-on writes. Old wording can't be split reliably, so it is
	cleared. A profile that sends in another language gets that language's
	default closing line; an English one falls back to the built-in default.
	Reads the raw saved table before AceDB fills in defaults.
]]
local function MigrateAnnouncementClosing()
	local sv = _G[ns.SAVED_VARIABLES_NAME]
	if type(sv) ~= "table" then
		return
	end
	for _, profile in pairs(type(sv.profiles) == "table" and sv.profiles or {}) do
		local announcements = type(profile) == "table" and profile.Announcements
		if type(announcements) == "table" and announcements.Message ~= nil then
			announcements.Message = nil
			local language = profile.messageLanguage
			if
				announcements.Closing == nil
				and language ~= ns.DEFAULT_MESSAGE_LANGUAGE
				and ns.GetMessageLanguageInfo(language)
			then
				announcements.Closing = ns.GetDefaultClosing(language)
			end
		end
	end
end

local function SetupDatabase()
	MigrateAnnouncementClosing()
	MigrateMessageLanguage()
	ns.db = LibStub("AceDB-3.0"):New(ns.SAVED_VARIABLES_NAME, ns.DATABASE_DEFAULTS, true)
	PruneOtherClientCharacters()
	-- MIGRATION (remove after 2027-01-10): stamps the account so MigrateMessageLanguage runs once, fresh installs included.
	ns.db.sv.messageLanguageMigrated = true

	ns.RefreshCollectionMeta()

	for _, msg in ipairs({ "OnProfileChanged", "OnProfileReset", "OnProfileCopied" }) do
		ns.db.RegisterCallback(ns, msg, "ApplyProfile")
	end
end

function ns:ApplyProfile()
	ns.RefreshCollectionMeta()
	ns.RefreshGiveaways()
	-- The conjure buttons are shown and hidden imperatively, so they would keep the old profile's switches mid-trade.
	ns.RefreshConjureButtons()

	--[[
		The button's table moved with the profile, so re-point LibDBIcon at the new
		one; without this it keeps writing to the old profile's table until a reload.
	]]
	ns:ApplyMinimapButton()

	-- Every panel and the open menu read the profile; they would otherwise show the old profile's values.
	ns.RefreshSettings()
end

local function PrintWelcome()
	if not ns.db.profile.showWelcome then
		return
	end
	ns:PrintMessage(format(L["CHAT_LOADED"], ns.Version))
end

-- PLAYER_LOGIN: saved variables are loaded and caches are warm enough for a first-pass scan.
ns.RegisterEvent("PLAYER_LOGIN", function()
	SetupDatabase()
	if ns.RegisterOptionsPanels then
		ns.RegisterOptionsPanels()
	end
	if ns.InitDispenser then
		ns.InitDispenser()
	end
	-- After InitDispenser: its TRADE_SHOW handler attaches the panel the buttons anchor to.
	if ns.InitConjureButtons then
		ns.InitConjureButtons()
	end
	if ns.InitAnnouncements then
		ns.InitAnnouncements()
	end
	if ns.InitGroupSpares then
		ns.InitGroupSpares()
	end
	if ns.InitMinimap then
		ns.InitMinimap()
	end
	-- After InitDispenser: both claim TRADE_CLOSED, and the restack pass reads the Active flag the dispenser's handler clears.
	if ns.InitRestacker then
		ns.InitRestacker()
	end
	--[[
		Tooltip hooks last, and a frame later still. PLAYER_LOGIN means every add-on is
		loaded; the extra tick lets their own login setup finish, so our secure hook
		wraps the outermost layer they installed and our line is added after theirs.
	]]
	if ns.SetupItemTooltips then
		C_Timer.After(0, ns.SetupItemTooltips)
	end
	PrintWelcome()
end)

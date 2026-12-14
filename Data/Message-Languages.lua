local _, ns = ...

--------------------------------------------------------------------------------
-- Message Languages
--------------------------------------------------------------------------------

--[[
	The languages the announcement macro can be written in, for the Send Messages
	In dropdown: the language other players read, apart from the player's own UI.
	AceLocale loads only the client's own Locales file, so every language's default
	lives here, where all of them load: an English client announcing in German
	still needs the German default.

	One row per supported locale, in the master list's order (the dropdown's too):
	the locale code, the language's name in that language (never translated), the
	list sentence the add-on always writes, the default closing line the player can
	change, and the word before the last item in the list.

	TRANSLATORS: keep {items} exactly as written; it becomes the item list.
]]
ns.MESSAGE_LANGUAGES = {
	{ locale = "enUS", name = "English", lead = "I have {items}.", closing = "Open trade!", andWord = "and" },
	{ locale = "deDE", name = "Deutsch", lead = "Ich habe {items}.", closing = "Handel öffnen!", andWord = "und" },
	{ locale = "esES", name = "Español (EU)", lead = "Tengo {items}.", closing = "¡Abre comercio!", andWord = "y" },
	{ locale = "esMX", name = "Español (AL)", lead = "Tengo {items}.", closing = "¡Abre comercio!", andWord = "y" },
	{ locale = "frFR", name = "Français", lead = "J'ai {items}.", closing = "Lancez l'échange !", andWord = "et" },
	{ locale = "itIT", name = "Italiano", lead = "Ho {items}.", closing = "Apri lo scambio!", andWord = "e" },
	{
		locale = "koKR",
		name = "한국어",
		lead = "{items} 보유 중입니다.",
		closing = "거래를 거세요!",
		andWord = "및",
	},
	{ locale = "ptBR", name = "Português (BR)", lead = "Eu tenho {items}.", closing = "Abra troca!", andWord = "e" },
	{
		locale = "ruRU",
		name = "Русский",
		lead = "У меня есть {items}.",
		closing = "Кидайте обмен!",
		andWord = "и",
	},
	{
		locale = "zhCN",
		name = "简体中文",
		lead = "我有 {items}。",
		closing = "点我交易！",
		andWord = "和",
	},
	{
		locale = "zhTW",
		name = "繁體中文",
		lead = "我有 {items}。",
		closing = "點我交易！",
		andWord = "和",
	},
}

-- English unless the player picks another, whatever the client's own language.
ns.DEFAULT_MESSAGE_LANGUAGE = "enUS"

local languageByLocale = {}
for _, language in ipairs(ns.MESSAGE_LANGUAGES) do
	languageByLocale[language.locale] = language
end

-- The row for a locale code, or nil when there are no messages in it (enGB, for one).
function ns.GetMessageLanguageInfo(locale)
	return locale and languageByLocale[locale] or nil
end

-- A saved code no longer listed reads as English, so a stale value never leaves the macro without text.
function ns.GetMessageLanguage()
	local saved = ns.db and ns.db.profile.messageLanguage
	if languageByLocale[saved] then
		return saved
	end
	return ns.DEFAULT_MESSAGE_LANGUAGE
end

local function LanguageRow(locale)
	return languageByLocale[locale or ns.GetMessageLanguage()] or languageByLocale[ns.DEFAULT_MESSAGE_LANGUAGE]
end

-- The list sentence in `locale`, or in the language messages go out in now; {items} marks the list.
function ns.GetAnnouncementLead(locale)
	return LanguageRow(locale).lead
end

-- The default closing line in `locale`, or in the language messages go out in now.
function ns.GetDefaultClosing(locale)
	return LanguageRow(locale).closing
end

-- The word before the last item of the announcement's list, in the language messages go out in.
function ns.GetAnnouncementAndWord()
	return LanguageRow().andWord
end

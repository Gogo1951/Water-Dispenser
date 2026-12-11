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
	default announcement, and the word before the last item in the list.

	TRANSLATORS: keep {items} exactly as written; it becomes the item list.
]]
ns.MESSAGE_LANGUAGES = {
	{ locale = "enUS", name = "English", announcement = "I have {items}. Open trade!", andWord = "and" },
	{ locale = "deDE", name = "Deutsch", announcement = "Ich habe {items}. Handel öffnen!", andWord = "und" },
	{ locale = "esES", name = "Español (EU)", announcement = "Tengo {items}. ¡Abre comercio!", andWord = "y" },
	{ locale = "esMX", name = "Español (AL)", announcement = "Tengo {items}. ¡Abre comercio!", andWord = "y" },
	{ locale = "frFR", name = "Français", announcement = "J'ai {items}. Lancez l'échange !", andWord = "et" },
	{ locale = "itIT", name = "Italiano", announcement = "Ho {items}. Apri lo scambio!", andWord = "e" },
	{
		locale = "koKR",
		name = "한국어",
		announcement = "{items} 보유 중입니다. 거래를 거세요!",
		andWord = "및",
	},
	{ locale = "ptBR", name = "Português (BR)", announcement = "Eu tenho {items}. Abra troca!", andWord = "e" },
	{
		locale = "ruRU",
		name = "Русский",
		announcement = "У меня есть {items}. Кидайте обмен!",
		andWord = "и",
	},
	{ locale = "zhCN", name = "简体中文", announcement = "我有 {items}。点我交易！", andWord = "和" },
	{ locale = "zhTW", name = "繁體中文", announcement = "我有 {items}。點我交易！", andWord = "和" },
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

-- The default announcement in `locale`, or in the language messages go out in now.
function ns.GetDefaultAnnouncement(locale)
	return LanguageRow(locale).announcement
end

-- The word before the last item of the announcement's list, in the language messages go out in.
function ns.GetAnnouncementAndWord()
	return LanguageRow().andWord
end

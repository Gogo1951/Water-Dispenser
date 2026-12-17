local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "ruRU")
if not L then
	return
end

--------------------------------------------------------------------------------
-- Add-on Identity
--------------------------------------------------------------------------------

L["ADDON_TITLE"] = "Water Dispenser"
L["ADDON_SHORT_NAME"] = "Water Dispenser"

--------------------------------------------------------------------------------
-- Shared Formats
--------------------------------------------------------------------------------

-- %s is the item's name or link, %d how many of it. Used by the trade status line and the announcement macro.
L["FORMAT_ITEM_COUNT"] = "%s x%d"
-- Stands in for an item's name until the client has loaded it. %d is the item ID.
L["LOADING_ITEM"] = "Загрузка ID: %d"

--------------------------------------------------------------------------------
-- Chat Messages
--------------------------------------------------------------------------------

--[[
	The player-facing chat prints, regardless of which feature emits them. The one
	exception is the run-short print, which reuses the trade panel's TRADE_STATUS_SHORT.
	In CHAT_LOADED, %s is the add-on version and the menu path is the game client's
	own labels.
]]
L["CHAT_LOADED"] =
	"Версия %s. Настройки (включая отключение этого сообщения) находятся в Настройки > Модификации > Water Dispenser. Нравится аддон? Расскажите другу, добавьте его в избранное на CurseForge или поставьте Star на GitHub. (="
L["CHAT_NO_TRADE"] = "Нет активного окна обмена."
L["CHAT_COMBAT_BLOCKED"] = "WoW блокирует автоматический обмен во время боя."
L["CHAT_OPTIONS_IN_COMBAT"] =
	"В целях безопасности окно настроек нельзя открыть во время боя."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s не добавлено. Игрок %s уже получил от вас %d. Счет начинается заново, когда вы выходите из игры или перезагружаете интерфейс."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s не добавлено. Игра не смогла отделить %d от стопки. Укажите количество, равное полной стопке (%d), чтобы передать предмет."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"Нет предметов для раздачи, пока вы играете за класс %s. Откройте Настройки > Модификации > Water Dispenser > Раздаваемые предметы, чтобы включить предметы для этого класса."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = 'Макрос анонса "- Dispenser" удален.'
L["CHAT_MACRO_FULL"] =
	"Не удалось создать макрос анонса. Все персональные слоты для макросов заняты."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "Кидайте обмен"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "Раздается при обмене"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "Можно отдать"
L["TOOLTIP_RESERVE"] = "Резерв"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "Очистить окно обмена"
L["BUTTON_FILL"] = "Заполнить окно обмена"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "Добавлено %s."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "Не хватает %d шт. (%s). В сумках недостаточно."
L["TRADE_STATUS_SHORT_RESERVE"] =
	"Не хватает %d шт. (%s). Остальное держит ваш резерв."
L["TRADE_STATUS_DISPENSE_OFF"] =
	"Раздача отключена. Заполнить окно обмена по-прежнему добавляет ваши обычные количества."
L["TRADE_STATUS_OFF_STRANGERS"] =
	"Раздача отключена для незнакомцев. Заполнить окно обмена по-прежнему добавляет ваши обычные количества."
L["TRADE_STATUS_OFF_PARTY"] =
	"Раздача отключена для участников группы. Заполнить окно обмена по-прежнему добавляет ваши обычные количества."
L["TRADE_STATUS_OFF_RAID"] =
	"Раздача отключена для участников рейда. Заполнить окно обмена по-прежнему добавляет ваши обычные количества."
L["TRADE_STATUS_MASTER_LOOT"] =
	"Отложено, пока вы ответственный за добычу. Заполнить окно обмена по-прежнему добавляет ваши обычные количества."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "Для класса %s задано 0, поэтому %s не выдается."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s выдается только в подземельях."
L["TRADE_STATUS_GUILD_ONLY"] = "%s выдается только вашей гильдии."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s не может использовать %s до %d-го уровня."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "У игрока %s слишком низкий уровень для %s."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "Игрок %s уже получил от вас максимум для %s."
L["TRADE_STATUS_NONE_HELD"] = "Нечего раздать (%s)."
L["TRADE_STATUS_CLEARED"] = "Очищено."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "Столбец %s, строка %s."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"Игрок %s добавил предмет, поэтому ваши предметы убраны из обмена. Заполнить окно обмена вернет их обратно."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] =
	"Создает %s, лучшее, что может использовать %s (уровень %d)."
L["TRADE_CONJURE_MAKES_LOWEST"] = "Создает %s, самый низкий известный вам ранг."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "Вкл."
L["MENU_OFF"] = "Выкл."
L["MENU_TOGGLE"] = "Переключить"
L["MENU_OPTIONS"] = "Настройки Water Dispenser"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "Еще %d"
L["MENU_MORE_FEATURES"] = "Другие функции"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d вкл."
L["MENU_FEATURE_COUNT_OFF"] = "%d выкл."
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "Макрос анонса"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = '"Кидайте обмен" в подсказках игроков'
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "Подсказки предметов в сумках"
L["FEATURE_TRADE_WINDOW_PANEL"] = "Панель окна обмена"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "Включить панель окна обмена"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"Показывает рядом с окном обмена окно с кнопками для очистки или заполнения обмена, кнопками сотворения и тем, что лежит в обмене. Если выключено, обмен по-прежнему заполняется автоматически."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "Отчет о раздаче"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"Раздача расходников без усилий для магов и чернокнижников. Автоматически заполняет окна обмена сотворенной водой, едой и камнями здоровья нужного ранга и в нужном количестве для каждого игрока. Добавьте любой предмет, от песка из песочных часов до зелий, и снабдите весь рейд за считанные секунды."

L["OPTIONS_WELCOME_MESSAGE"] = "Включить приветственное сообщение"
L["OPTIONS_WELCOME_MESSAGE_DESC"] =
	"Выводит однострочное приветствие в чат при загрузке Water Dispenser."
L["OPTIONS_MINIMAP"] = "Включить кнопку у миникарты"
L["OPTIONS_MINIMAP_DESC"] = "Показывает кнопку Water Dispenser у миникарты."
L["OPTIONS_RESET"] = "Сбросить"

L["OPTIONS_FEATURES_HEADER"] = "Возможности"

L["OPTIONS_COMMANDS_HEADER"] = "/Команды"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "Открывает окно настроек этого аддона."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "Раздача"
L["OPTIONS_DISPENSE_MASTER"] = "Включить раздачу"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] =
	"Автоматически заполняет окно обмена при его открытии на основе ваших настроек."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] =
	"Кто что получает и как это попадает к ним в сумки."
L["OPTIONS_DISPENSE_SOLO"] = "Включить для незнакомцев"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"Автоматически заполняет окно обмена при обмене с игроком не из вашей группы или рейда."
L["OPTIONS_DISPENSE_GROUP"] = "Включить для группы"
L["OPTIONS_DISPENSE_GROUP_DESC"] =
	"Автоматически заполняет окно обмена при обмене с членом вашей группы."
L["OPTIONS_DISPENSE_RAID"] = "Включить для рейда"
L["OPTIONS_DISPENSE_RAID_DESC"] =
	"Автоматически заполняет окно обмена при обмене с членом вашего рейда."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "Объединять неполные стопки после обмена"
L["OPTIONS_RESTACK_DESC"] =
	"Сотворенные вода и еда каждый раз попадают в новую ячейку сумки, и игра никогда не складывает их обратно, поэтому Water Dispenser объединяет их один раз, сразу после закрытия окна обмена. Ни в какое другое время, ни в бою, ни пока вы держите что-то на курсоре, он их не объединяет."
L["OPTIONS_HOLD_MASTER_LOOT"] = "Откладывать, пока вы ответственный за добычу"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"Оставляет окно обмена пустым, пока вы ответственный за добычу в подземелье, ведь такие обмены нужны для раздачи добычи. Заполнить окно обмена по-прежнему добавляет ваши обычные количества."
L["OPTIONS_CONJURE_BUTTONS"] = "Показывать кнопки сотворения рядом с обменом"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"Добавляет под кнопкой Заполнить окно обмена кнопки, которые сотворяют воду, еду или камень здоровья, подходящие по уровню вашему партнеру по обмену. Созданное сразу попадает в открытый обмен."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "Предлагать сейфы разбойникам"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	'Кладет запертый сейф из ваших сумок в ячейку "Не будет передано", когда вы обмениваетесь с разбойником, чтобы он мог вскрыть его во время обмена. Сейф никогда не покидает ваших сумок.'
L["OPTIONS_MISSING_STACK_WARNINGS"] =
	"Включить уведомления, когда запасы на исходе"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"Выводит заметку в чат, когда в сумках не хватает предмета, который вы настроили, чтобы выдать заданное количество."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "Пример"

L["OPTIONS_COMBAT_HEADER"] = "Бой"
L["OPTIONS_COMBAT_DESC"] =
	"WoW запрещает аддонам перемещать предметы в окно обмена во время боя."
L["OPTIONS_COMBAT_NOTIFY"] =
	"Включить уведомления, когда раздача заблокирована"
L["OPTIONS_COMBAT_NOTIFY_DESC"] =
	"Выводит заметку в чат, когда бой мешает заполнить обмен."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "Подсказки с запасами"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Показывает в подсказках игроков, что участники вашей группы с установленным Water Dispenser настроили для раздачи, и отмечает в ваших собственных сумках предметы, которые раздаете вы."
L["OPTIONS_SHOW_INVENTORY"] = 'Включить "Кидайте обмен" в подсказках игроков'
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"Добавляет блок Water Dispenser в подсказки игроков со списком того, что они настроили для раздачи, и сколько они готовы отдать. Ваш собственный список показывается всегда, в группе вы или нет."
L["OPTIONS_BAG_TOOLTIPS"] = "Включить подсказки предметов в сумках"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"Добавляет строку Water Dispenser в подсказку предмета в сумке, когда этот предмет настроен для раздачи, чтобы вы сразу видели, что аддон отдаст."
L["OPTIONS_SHARE_INVENTORY"] = "Делиться своими запасами"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"Сообщает вашей группе или рейду, что вы можете раздать, чтобы это было видно при наведении на вас. Никогда не пишет в чат и не доходит ни до кого вне вашей группы. Если отключить, вы по-прежнему видите их запасы."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "Сотворенная еда"

L["TAB_DISPENSED_ITEMS"] = "Раздаваемые предметы"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] =
	"%s отключена, поэтому эти настройки не используются. Ее переключатель находится на странице %s."
L["OPTIONS_ITEMS_DESC"] =
	"Укажите, сколько каждого предмета раздавать. Количество считается в отдельных предметах, поэтому 20 воды означают 20 воды, а 1 зелье означает 1 зелье. При необходимости стопка делится до точного количества."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"Пока нет настроенных предметов. Выберите Добавить предмет в списке, чтобы добавить любой передаваемый предмет из ваших сумок."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] =
	"Не раздается, пока вы играете за класс %s. Отметьте %s в разделе %s."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"Пока ничего не раздается. Все количества равны 0. Введите число в поле %s, чтобы начать."

L["OPTIONS_ITEM_AMOUNTS"] = "Количество"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"Выберите, сколько получает каждый класс при обмене, в зависимости от того, незнакомец это, участник вашей группы, рейда или поля боя. Ноль означает, что этот предмет им никогда не достанется."
L["OPTIONS_ITEM_EVERYONE"] = "Все"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Задает это количество сразу для всех классов, когда вы нажимаете Enter или галочку, и остается пустым, когда классы ниже не совпадают."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] =
	"Это больше, чем вы можете дать этого предмета. Максимум %d."
L["OPTIONS_ITEM_COUNT_INVALID"] = "Введите количество предметов."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "Когда выдавать"
L["OPTIONS_ITEM_WHO"] = "Кто получает"
L["OPTIONS_ITEM_SHOWN"] = "Подсказка и макрос"
L["OPTIONS_ITEM_DISTRIBUTE"] = "Выдавать"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"Определяет, где раздается этот предмет. В подземельях охватывает подземелья, рейды, поля боя и арены. В любом другом месте предмет никогда не передается, не анонсируется и не показывается в вашей подсказке."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "Всегда"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "В подземельях"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "Только согильдийцам"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] =
	"Пропускает этот предмет, если ваш партнер по обмену не состоит в вашей гильдии."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "Отдает этот предмет только участникам <%s>."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] =
	"Вы не состоите в гильдии, поэтому так этот предмет не достанется никому."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "Учитывать требуемый уровень предмета"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] =
	"Пропускает этот предмет, если уровень вашего партнера по обмену ниже требуемого для предмета."
L["OPTIONS_ITEM_RESERVE"] = "Включить резерв"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"Оставляет в сумках хотя бы столько. Раздается, показывается в вашей подсказке игрока и попадает в макрос анонса только то, что сверх этого числа."
L["OPTIONS_ITEM_PLAYER_CAP"] = "Включить максимум на игрока"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"Перестает давать этот предмет игроку, как только он получил от вас столько. Счет начинается заново, когда вы выходите из игры, перезагружаете интерфейс или меняете количества этого предмета."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] =
	"Показывать количество в подсказке игрока и макросе анонса"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"В отключенном виде предмет называется без числа рядом, что лучше читается для того, чего у вас всегда только один, вроде камня здоровья."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "Раздавать, только играя этими классами"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"Заполняет обмен, добавляет этот предмет в макрос анонса и показывает его в вашей подсказке игрока только тогда, когда класс вашего персонажа выбран ниже."
L["OPTIONS_ITEM_REMOVE"] = "Удалить предмет"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] =
	"Убрать этот предмет из ваших раздаваемых предметов?"

L["OPTIONS_SCOPE_SOLO"] = "Незнакомцы"
L["OPTIONS_SCOPE_GROUP"] = "Группа"
L["OPTIONS_SCOPE_RAID"] = "Рейд"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "Поле боя"

L["OPTIONS_ADD_ITEM"] = "Добавить предмет"
L["OPTIONS_ADD_DESC"] =
	"Выберите любой передаваемый предмет из ваших сумок, чтобы добавить его к вашим раздаваемым предметам. Уже настроенные или персональные предметы не отображаются."
L["OPTIONS_ADD_SELECT"] = "Доступные предметы"
L["OPTIONS_ADD_BUTTON"] = "Добавить к раздаваемым предметам"
L["OPTIONS_ADD_EMPTY"] = "В ваших сумках не найдено передаваемых предметов."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "Анонсы"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser может создать макрос, объявляющий, что у вас осталось для раздачи. Макрос сам выбирает нужный канал (Сказать вне группы, Группа в группе, Рейд в рейде, Подземелье в группе подземелья или на поле боя) и берет самые свежие количества прямо из ваших сумок."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "Включить макрос анонса"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'Поддерживает персональный макрос "- Dispenser" в актуальном состоянии в соответствии с вашими текущими раздаваемыми предметами и удаляет макрос, когда вы это отключаете.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"Нечего анонсировать. Настройте предметы, пополните сумки или уменьшите резерв в разделе Включить резерв."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"Нечего анонсировать, пока Включить раздачу отключено. Включите это в Water Dispenser > Раздача."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "Язык сообщений"
L["SEND_MESSAGES_IN_DESC"] =
	"Задает язык, на котором написан макрос анонса. При выборе другого языка подставляется его завершающая фраза по умолчанию, если вы не написали свою."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "Завершающая фраза"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"Задает, что говорит анонс после списка того, что вы раздаете. Оставьте пустым, и строка закончится списком."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] =
	"Слишком длинно, поэтому вместо этого отправляется завершающая фраза по умолчанию."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] =
	"Сбрасывает завершающую фразу на текст по умолчанию."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "и"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Помогите Water Dispenser повысить уровень"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"Этот аддон создали игроки, которые любят эту игру и хотят сделать ее как можно интереснее для всех. Мы никогда не будем просить пожертвований. Настоящее удовлетворение приносит знание того, что наша работа делает игру для вас чуточку лучше. Если это так, мы будем рады об этом услышать!"
L["OPTIONS_LEVEL_UP_WAYS"] =
	"Вот несколько способов помочь нам охватить больше игроков."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• Поделитесь отзывом: Нашли ошибку или есть идея? Сообщите нам в Discord. Ваши отзывы помогают нам улучшать аддон, а пул-реквесты всегда приветствуются."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• Расскажите другу: Знаете кого-то, кому может понравиться этот аддон? Расскажите ему. Сарафанное радио помогает большему числу игроков находить отличные аддоны."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• Добавьте в избранное на CurseForge: Откройте ссылку на CurseForge ниже, войдите в аккаунт и нажмите на звездочку под кнопкой Download. Избранное помогает большему числу игроков найти аддон."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• Поставьте Star на GitHub: Откройте ссылку на GitHub ниже, войдите в аккаунт и нажмите Star в правом верхнем углу. Звезды помогают проекту получить доступ к большему числу бесплатных инструментов для разработчиков."
L["OPTIONS_LEVEL_UP_THANKS"] = "Спасибо, что выбрали Water Dispenser!"

L["OPTIONS_FEEDBACK"] = "Отзывы и поддержка"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "Ссылки для отзывов и поддержки"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] =
	"Чтобы скопировать ссылку, щелкните по ее полю, затем нажмите Ctrl+A и Ctrl+C."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "Версия %s"

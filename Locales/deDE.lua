local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "deDE")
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
L["LOADING_ITEM"] = "Wird geladen: ID %d"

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
	"Version %s. Die Einstellungen (inklusive der Option, diese Nachricht zu deaktivieren) findest du unter Optionen > AddOns > Water Dispenser. Gefällt dir dieses Add-on? Erzähl einem Freund davon, setze es auf CurseForge auf deine Favoriten oder gib ihm auf GitHub einen Star. (="
L["CHAT_NO_TRADE"] = "Kein aktives Handelsfenster."
L["CHAT_COMBAT_BLOCKED"] = "WoW blockiert automatische Handelsvorgänge im Kampf."
L["CHAT_OPTIONS_IN_COMBAT"] =
	"Aus Sicherheitsgründen kann das Optionsfenster während des Kampfes nicht geöffnet werden."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s nicht hinzugefügt. %s hat von dir bereits %d bekommen. Die Zählung beginnt neu, wenn du dich ausloggst oder neu lädst."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s nicht hinzugefügt. Das Spiel wollte %d nicht von einem Stapel abteilen. Setze die Menge auf einen vollen Stapel (%d), um ihn zu übergeben."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"Es sind keine Gegenstände zur Ausgabe eingestellt, während du einen %s spielst. Öffne Optionen > AddOns > Water Dispenser > Ausgegebene Gegenstände, um Gegenstände für diese Klasse zu aktivieren."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = 'Ankündigungs-Makro "- Dispenser" gelöscht.'
L["CHAT_MACRO_FULL"] = "Das Ankündigungs-Makro konnte nicht erstellt werden. Alle Charakter-Makroplätze sind belegt."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "Handel öffnen"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "Beim Handeln ausgegeben"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "Abzugeben"
L["TOOLTIP_RESERVE"] = "Reserve"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "Handelsfenster leeren"
L["BUTTON_FILL"] = "Handelsfenster füllen"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "%s hinzugefügt."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "%d %s zu wenig. Nicht genug in deinen Taschen."
L["TRADE_STATUS_SHORT_RESERVE"] = "%d %s zu wenig. Deine Reserve behält den Rest."
L["TRADE_STATUS_DISPENSE_OFF"] =
	"Ausgabe ist ausgeschaltet. Handelsfenster füllen fügt weiterhin deine üblichen Mengen hinzu."
L["TRADE_STATUS_OFF_STRANGERS"] =
	"Ausgabe ist für Fremde ausgeschaltet. Handelsfenster füllen fügt weiterhin deine üblichen Mengen hinzu."
L["TRADE_STATUS_OFF_PARTY"] =
	"Ausgabe ist für Gruppenmitglieder ausgeschaltet. Handelsfenster füllen fügt weiterhin deine üblichen Mengen hinzu."
L["TRADE_STATUS_OFF_RAID"] =
	"Ausgabe ist für Schlachtzugsmitglieder ausgeschaltet. Handelsfenster füllen fügt weiterhin deine üblichen Mengen hinzu."
L["TRADE_STATUS_MASTER_LOOT"] =
	"Zurückgehalten, solange du Plündermeister bist. Handelsfenster füllen fügt weiterhin deine üblichen Mengen hinzu."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "Für %s auf 0 gesetzt, daher wird nichts von %s ausgegeben."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s wird nur in Instanzen ausgegeben."
L["TRADE_STATUS_GUILD_ONLY"] = "%s geht nur an deine Gilde."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s kann %s erst ab Stufe %d benutzen."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s hat eine zu niedrige Stufe für %s."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s hat dein Maximum pro Spieler an %s erreicht."
L["TRADE_STATUS_NONE_HELD"] = "Du hast keinen Vorrat an %s zum Abgeben."
L["TRADE_STATUS_CLEARED"] = "Geleert."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "Spalte %s, Zeile %s."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"%s hat einen Gegenstand hinzugefügt, daher wurden deine Gegenstände wieder herausgenommen. Handelsfenster füllen legt sie zurück."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "Erzeugt %s, das Beste, was %s (Stufe %d) benutzen kann."
L["TRADE_CONJURE_MAKES_LOWEST"] = "Erzeugt %s, den niedrigsten Rang, den du kennst."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "An"
L["MENU_OFF"] = "Aus"
L["MENU_TOGGLE"] = "Umschalten"
L["MENU_OPTIONS"] = "Water Dispenser-Optionen"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "%d weitere"
L["MENU_MORE_FEATURES"] = "Weitere Funktionen"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d an"
L["MENU_FEATURE_COUNT_OFF"] = "%d aus"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "Ankündigungs-Makro"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = '"Handel öffnen" in Spieler-Tooltips'
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "Tooltips für Taschengegenstände"
L["FEATURE_TRADE_WINDOW_PANEL"] = "Handelsfenster-Leiste"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "Handelsfenster-Leiste aktivieren"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"Zeigt neben dem Handelsfenster ein Fenster mit Schaltflächen zum Leeren oder Füllen des Handels, den Herbeizauberungs-Schaltflächen und dem, was der Handel enthält. Ausgeschaltet füllt sich der Handel weiterhin automatisch."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "Ausgabebericht"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"Mühelose Verteilung von Verbrauchsgütern für Magier und Hexenmeister. Füllt Handelsfenster automatisch mit herbeigezaubertem Wasser, Essen und Gesundheitssteinen im richtigen Rang und in der richtigen Menge für jeden Spieler. Füge beliebige Gegenstände hinzu, von Sanduhrsand bis zu Tränken, und versorge einen ganzen Schlachtzug in Sekunden."

L["OPTIONS_WELCOME_MESSAGE"] = "Willkommensnachricht aktivieren"
L["OPTIONS_WELCOME_MESSAGE_DESC"] =
	"Gibt beim Laden von Water Dispenser eine einzeilige Begrüßung in deinem Chatfenster aus."
L["OPTIONS_MINIMAP"] = "Minikarten-Schaltfläche aktivieren"
L["OPTIONS_MINIMAP_DESC"] = "Zeigt die Water Dispenser-Minikarten-Schaltfläche an."
L["OPTIONS_RESET"] = "Zurücksetzen"

L["OPTIONS_FEATURES_HEADER"] = "Funktionen"

L["OPTIONS_COMMANDS_HEADER"] = "/Befehle"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "Öffnet das Optionsfenster dieses Add-ons."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "Ausgabe"
L["OPTIONS_DISPENSE_MASTER"] = "Ausgabe aktivieren"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] =
	"Füllt das Handelsfenster automatisch nach deinen Einstellungen, sobald ein Handel geöffnet wird."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "Wer was bekommt und wie es in seinen Taschen landet."
L["OPTIONS_DISPENSE_SOLO"] = "Für Fremde aktivieren"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"Füllt das Handelsfenster automatisch, wenn du mit jemandem handelst, der nicht in deiner Gruppe oder deinem Schlachtzug ist."
L["OPTIONS_DISPENSE_GROUP"] = "Für Gruppe aktivieren"
L["OPTIONS_DISPENSE_GROUP_DESC"] = "Füllt das Handelsfenster automatisch, wenn du mit einem Gruppenmitglied handelst."
L["OPTIONS_DISPENSE_RAID"] = "Für Schlachtzug aktivieren"
L["OPTIONS_DISPENSE_RAID_DESC"] =
	"Füllt das Handelsfenster automatisch, wenn du mit einem Schlachtzugsmitglied handelst."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "Teilstapel nach einem Handel zusammenlegen"
L["OPTIONS_RESTACK_DESC"] =
	"Herbeigezaubertes Wasser und Essen landen bei jedem Zauber in einem neuen Taschenplatz, und das Spiel legt sie nie wieder zusammen, also führt Water Dispenser sie einmal zusammen, direkt nachdem sich ein Handelsfenster geschlossen hat. Zu keinem anderen Zeitpunkt führt es sie zusammen, nicht im Kampf und nicht, während du etwas auf dem Mauszeiger hältst."
L["OPTIONS_HOLD_MASTER_LOOT"] = "Zurückhalten, solange du Plündermeister bist"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"Lässt das Handelsfenster leer, solange du in einer Instanz Plündermeister bist, da diese Handel dem Verteilen von Beute dienen. Handelsfenster füllen fügt weiterhin deine üblichen Mengen hinzu."
L["OPTIONS_CONJURE_BUTTONS"] = "Herbeizauberungs-Schaltflächen neben dem Handel anzeigen"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"Fügt unter Handelsfenster füllen Schaltflächen hinzu, die Wasser, Essen oder einen Gesundheitsstein herbeizaubern, den dein Handelspartner auf seiner Stufe benutzen kann. Was du herstellst, landet direkt im offenen Handel."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "Schurken Schließkassetten anbieten"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	'Legt eine verschlossene Schließkassette aus deinen Taschen in den Platz "Wird nicht gehandelt", wenn du mit einem Schurken handelst, damit er sie während des Handels knacken kann. Sie verlässt nie deine Taschen.'
L["OPTIONS_MISSING_STACK_WARNINGS"] = "Benachrichtigungen aktivieren, wenn dir etwas ausgeht"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"Gibt einen Hinweis in deinem Chatfenster aus, wenn deine Taschen nicht genug von einem eingerichteten Gegenstand enthalten, um die eingestellte Menge zu geben."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "Beispiel"

L["OPTIONS_COMBAT_HEADER"] = "Kampf"
L["OPTIONS_COMBAT_DESC"] = "WoW hindert Add-ons daran, im Kampf Gegenstände in einen Handel zu legen."
L["OPTIONS_COMBAT_NOTIFY"] = "Benachrichtigungen aktivieren, wenn die Ausgabe blockiert ist"
L["OPTIONS_COMBAT_NOTIFY_DESC"] =
	"Gibt einen Hinweis in deinem Chatfenster aus, wenn der Kampf das Füllen eines Handels verhindert."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "Inventar-Tooltips"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Zeigt in Spieler-Tooltips, was Gruppenmitglieder, die Water Dispenser verwenden, zum Verschenken eingerichtet haben, und markiert die Gegenstände, die du selbst verschenkst, in deinen eigenen Taschen."
L["OPTIONS_SHOW_INVENTORY"] = '"Handel öffnen" in Spieler-Tooltips aktivieren'
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"Fügt Spieler-Tooltips einen Water Dispenser-Block hinzu, der auflistet, was sie zum Verschenken eingerichtet haben und wie viele sie davon abgeben können. Dein eigener wird immer angezeigt, ob du in einer Gruppe bist oder nicht."
L["OPTIONS_BAG_TOOLTIPS"] = "Tooltips für Taschengegenstände aktivieren"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"Fügt dem Tooltip eines Taschengegenstands eine Water Dispenser-Zeile hinzu, wenn dieser Gegenstand zum Verschenken eingestellt ist, damit du auf einen Blick siehst, was das Add-on herausgeben wird."
L["OPTIONS_SHARE_INVENTORY"] = "Mein Inventar teilen"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"Teilt deiner Gruppe oder deinem Schlachtzug mit, was du abzugeben hast, damit es erscheint, wenn sie mit der Maus über dich fahren. Schreibt nie in den Chat und erreicht niemanden außerhalb deiner Gruppe. Ausgeschaltet siehst du ihres weiterhin."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "Herbeigezauberte Nahrung"

L["TAB_DISPENSED_ITEMS"] = "Ausgegebene Gegenstände"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] =
	"%s ist ausgeschaltet, daher werden diese Einstellungen nicht verwendet. Der Schalter dafür ist auf der Seite %s."
L["OPTIONS_ITEMS_DESC"] =
	"Lege fest, wie viele von jedem Gegenstand ausgegeben werden. Mengen zählen einzelne Gegenstände, 20 Wasser bedeutet also 20 Wasser, und 1 Trank bedeutet 1 Trank. Ein Stapel wird bei Bedarf auf die genaue Menge aufgeteilt."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"Noch keine Gegenstände eingerichtet. Wähle Gegenstand hinzufügen in der Liste, um beliebige handelbare Gegenstände aus deinen Taschen hinzuzufügen."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] = "Wird nicht ausgegeben, während du einen %s spielst. Hake %s unter %s an."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"Noch geht nichts raus. Alle Mengen stehen auf 0. Gib bei %s eine Zahl ein, um zu beginnen."

L["OPTIONS_ITEM_AMOUNTS"] = "Mengen"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"Wähle, wie viele jede Klasse beim Handel erhält, je nachdem, ob sie fremd, in deiner Gruppe, in deinem Schlachtzug oder auf einem Schlachtfeld ist. Null bedeutet, dass sie diesen Gegenstand nie erhalten."
L["OPTIONS_ITEM_EVERYONE"] = "Alle"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Setzt diese Menge für alle Klassen auf einmal, wenn du die Eingabetaste drückst oder auf das Häkchen klickst, und bleibt leer, wenn die Klassen unten nicht alle übereinstimmen."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "Das ist mehr, als du von diesem Gegenstand geben kannst. Das Maximum ist %d."
L["OPTIONS_ITEM_COUNT_INVALID"] = "Gib eine Anzahl von Gegenständen ein."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "Wann verteilen"
L["OPTIONS_ITEM_WHO"] = "Wer es bekommt"
L["OPTIONS_ITEM_SHOWN"] = "Tooltip & Makro"
L["OPTIONS_ITEM_DISTRIBUTE"] = "Verteilen"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"Legt fest, wo dieser Gegenstand ausgegeben wird. In Instanzen umfasst Dungeons, Schlachtzüge, Schlachtfelder und Arenen. Überall sonst wird der Gegenstand nie gehandelt, angekündigt oder in deinem Tooltip gezeigt."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "Immer"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "In Instanzen"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "Nur Gildenmitglieder"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] =
	"Überspringt diesen Gegenstand, wenn dein Handelspartner nicht in deiner Gilde ist."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "Gibt diesen Gegenstand nur an Mitglieder von <%s>."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] = "Du bist in keiner Gilde, also gibt dies den Gegenstand an niemanden aus."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "Stufenanforderung des Gegenstands berücksichtigen"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] =
	"Überspringt diesen Gegenstand, wenn dein Handelspartner unter der benötigten Stufe des Gegenstands liegt."
L["OPTIONS_ITEM_RESERVE"] = "Reserve aktivieren"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"Behält mindestens diese Menge in deinen Taschen. Nur was darüber hinausgeht, wird ausgegeben, in deinem Spieler-Tooltip gezeigt oder im Ankündigungs-Makro aufgeführt."
L["OPTIONS_ITEM_PLAYER_CAP"] = "Maximum pro Spieler aktivieren"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"Gibt diesen Gegenstand nicht mehr an jemanden aus, sobald er so viele von dir bekommen hat. Die Zählung beginnt neu, wenn du dich ausloggst, neu lädst oder die Mengen dieses Gegenstands änderst."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "Menge im Spieler-Tooltip und Ankündigungs-Makro anzeigen"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"Ausgeschaltet wird der Gegenstand ohne Zahl daneben genannt, was sich bei etwas besser liest, von dem du immer nur eines trägst, wie einem Gesundheitsstein."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "Nur ausgeben, wenn diese Klassen gespielt werden"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"Füllt Handel, nimmt diesen Gegenstand in das Ankündigungs-Makro auf und zeigt ihn in deinem Spieler-Tooltip nur dann, wenn die Klasse deines Charakters unten ausgewählt ist."
L["OPTIONS_ITEM_REMOVE"] = "Gegenstand entfernen"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "Diesen Gegenstand aus deinen ausgegebenen Gegenständen entfernen?"

L["OPTIONS_SCOPE_SOLO"] = "Fremde"
L["OPTIONS_SCOPE_GROUP"] = "Gruppe"
L["OPTIONS_SCOPE_RAID"] = "Schlachtzug"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "Schlachtfeld"

L["OPTIONS_ADD_ITEM"] = "Gegenstand hinzufügen"
L["OPTIONS_ADD_DESC"] =
	"Wähle einen beliebigen handelbaren Gegenstand aus deinen Taschen, um ihn zu deinen ausgegebenen Gegenständen hinzuzufügen. Bereits eingerichtete oder seelengebundene Gegenstände erscheinen nicht."
L["OPTIONS_ADD_SELECT"] = "Verfügbare Gegenstände"
L["OPTIONS_ADD_BUTTON"] = "Zu ausgegebenen Gegenständen hinzufügen"
L["OPTIONS_ADD_EMPTY"] = "Keine handelbaren Gegenstände in deinen Taschen gefunden."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "Ankündigungen"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser kann ein Makro erstellen, das ansagt, was du noch zu verschenken hast. Das Makro wählt automatisch den richtigen Kanal (Sagen ohne Gruppe, Gruppe in einer Gruppe, Schlachtzug in einem Schlachtzug, Instanz in einer Instanz- oder Schlachtfeldgruppe) und nutzt die aktuellen Zahlen direkt aus deinen Taschen."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "Ankündigungs-Makro aktivieren"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'Hält ein charakterspezifisches Makro namens "- Dispenser" mit deinen aktuellen ausgegebenen Gegenständen auf dem neuesten Stand und löscht das Makro, wenn du dies deaktivierst.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"Nichts anzukündigen. Richte Gegenstände ein, fülle deine Taschen auf oder senke eine Reserve unter Reserve aktivieren."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"Nichts anzukündigen, solange Ausgabe aktivieren ausgeschaltet ist. Schalte es unter Water Dispenser > Ausgabe ein."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "Nachrichten senden auf"
L["SEND_MESSAGES_IN_DESC"] =
	"Legt die Sprache fest, in der das Ankündigungs-Makro geschrieben wird. Wählst du eine andere Sprache, wird deren Standard-Schlusssatz eingesetzt, außer du hast deinen eigenen geschrieben."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "Schlusssatz"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"Legt fest, was die Ankündigung nach der Liste deiner verschenkbaren Gegenstände sagt. Lass es leer, und die Liste beendet die Zeile."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "Zu lang, daher wird stattdessen der Standard-Schlusssatz gesendet."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "Setzt den Schlusssatz auf den Standardtext zurück."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "und"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Hilf Water Dispenser beim Stufenaufstieg"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"Dieses Add-on wurde von Spielern entwickelt, die dieses Spiel lieben und es für alle so unterhaltsam wie möglich machen wollen. Wir werden nie um Spenden bitten. Die wahre Befriedigung liegt darin zu wissen, dass unsere Arbeit das Spiel für dich ein kleines bisschen besser macht. Wenn das so ist, würden wir uns freuen, davon zu hören!"
L["OPTIONS_LEVEL_UP_WAYS"] = "Hier sind ein paar Möglichkeiten, wie du uns helfen kannst, mehr Spieler zu erreichen."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• Feedback geben: Einen Fehler gefunden oder eine Idee? Sag es uns auf Discord. Dein Feedback hilft uns, das Add-on zu verbessern, und Pull Requests sind immer willkommen."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• Erzähl es einem Freund: Kennst du jemanden, dem dieses Add-on gefallen könnte? Erzähl ihm davon. Mundpropaganda hilft mehr Spielern, großartige Add-ons zu entdecken."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• Favorit auf CurseForge: Öffne unten den CurseForge-Link, melde dich an und klicke auf den Stern unter der Schaltfläche Download. Favoriten helfen mehr Spielern, das Add-on zu entdecken."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• Star auf GitHub: Öffne unten den GitHub-Link, melde dich an und klicke oben rechts auf Star. Stars helfen dem Projekt, sich für weitere kostenlose Entwicklerwerkzeuge zu qualifizieren."
L["OPTIONS_LEVEL_UP_THANKS"] = "Danke, dass du dich für Water Dispenser entschieden hast!"

L["OPTIONS_FEEDBACK"] = "Feedback & Unterstützung"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "Links für Feedback & Unterstützung"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "Um einen Link zu kopieren, klicke in sein Feld und drücke dann Strg+A und Strg+C."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "Version %s"

local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "itIT")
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
L["LOADING_ITEM"] = "Caricamento ID: %d"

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
	"Versione %s. Le impostazioni (inclusa l'opzione per disattivare questo messaggio) si trovano in Opzioni > AddOns > Water Dispenser. Ti piace questo add-on? Dillo a un amico, aggiungilo ai preferiti su CurseForge o dagli una Star su GitHub. (="
L["CHAT_NO_TRADE"] = "Nessuna finestra di scambio attiva."
L["CHAT_COMBAT_BLOCKED"] = "WoW blocca gli scambi automatici durante il combattimento."
L["CHAT_OPTIONS_IN_COMBAT"] =
	"Per precauzione, l'interfaccia delle opzioni non può essere aperta durante il combattimento."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s non aggiunto. %s ha già ricevuto %d da te. I conteggi ripartono quando esci dal gioco o ricarichi."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s non aggiunto. Il gioco non ha voluto separare %d da una pila. Imposta la quantità su una pila intera (%d) per consegnarlo."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"Nessun oggetto è impostato per essere distribuito mentre giochi come %s. Apri Opzioni > AddOns > Water Dispenser > Oggetti Distribuiti per abilitare gli oggetti per questa classe."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = 'Macro di annuncio "- Dispenser" eliminata.'
L["CHAT_MACRO_FULL"] = "Impossibile creare la macro di annuncio. Tutti gli slot macro del personaggio sono in uso."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "Apri lo scambio"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "Distribuito negli scambi"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "Da dare"
L["TOOLTIP_RESERVE"] = "Riserva"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "Pulisci finestra di scambio"
L["BUTTON_FILL"] = "Riempi finestra di scambio"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "Aggiunto %s."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "Mancano %d %s. Non abbastanza nelle tue borse."
L["TRADE_STATUS_SHORT_RESERVE"] = "Mancano %d %s. La tua riserva tiene il resto."
L["TRADE_STATUS_DISPENSE_OFF"] =
	"Distribuisci è disattivato. Riempi finestra di scambio aggiunge comunque le tue quantità abituali."
L["TRADE_STATUS_OFF_STRANGERS"] =
	"Distribuisci è disattivato per gli sconosciuti. Riempi finestra di scambio aggiunge comunque le tue quantità abituali."
L["TRADE_STATUS_OFF_PARTY"] =
	"Distribuisci è disattivato per i membri del gruppo. Riempi finestra di scambio aggiunge comunque le tue quantità abituali."
L["TRADE_STATUS_OFF_RAID"] =
	"Distribuisci è disattivato per i membri dell'incursione. Riempi finestra di scambio aggiunge comunque le tue quantità abituali."
L["TRADE_STATUS_MASTER_LOOT"] =
	"Trattenuto mentre sei responsabile del bottino. Riempi finestra di scambio aggiunge comunque le tue quantità abituali."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "Impostato a 0 per %s, quindi %s non viene dato."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s viene distribuito solo nelle istanze."
L["TRADE_STATUS_GUILD_ONLY"] = "%s va solo alla tua gilda."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s non può usare %s fino al livello %d."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s ha un livello troppo basso per %s."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s ha raggiunto il tuo massimo per giocatore di %s."
L["TRADE_STATUS_NONE_HELD"] = "Non hai %s da dare."
L["TRADE_STATUS_CLEARED"] = "Svuotato."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "Colonna %s, riga %s."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"%s ha aggiunto un oggetto, quindi i tuoi oggetti sono stati tolti. Riempi finestra di scambio li rimette."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "Crea %s, il migliore che %s (livello %d) può usare."
L["TRADE_CONJURE_MAKES_LOWEST"] = "Crea %s, il grado più basso che conosci."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "Attivo"
L["MENU_OFF"] = "Disattivo"
L["MENU_TOGGLE"] = "Attiva/Disattiva"
L["MENU_OPTIONS"] = "Opzioni di Water Dispenser"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "Altri %d"
L["MENU_MORE_FEATURES"] = "Altre Funzionalità"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d attive"
L["MENU_FEATURE_COUNT_OFF"] = "%d disattivate"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "Macro di Annuncio"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = '"Apri lo scambio" nei Suggerimenti Giocatore'
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "Suggerimenti Oggetti nelle Borse"
L["FEATURE_TRADE_WINDOW_PANEL"] = "Pannello della Finestra di Scambio"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "Abilita Pannello della Finestra di Scambio"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"Mostra accanto alla finestra di scambio una finestra con i pulsanti per svuotare o riempire lo scambio, i pulsanti di evocazione e ciò che lo scambio contiene. Disattivato, lo scambio si riempie comunque in automatico."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "Resoconto Distribuzione"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"Distribuzione di consumabili senza sforzo per maghi e stregoni. Riempie automaticamente le finestre di scambio con acqua, cibo e pietre della salute evocati, del grado e della quantità giusti per ogni giocatore. Aggiungi qualsiasi oggetto, dalla Sabbia di Clessidra alle pozioni, e rifornisci un'intera incursione in pochi secondi."

L["OPTIONS_WELCOME_MESSAGE"] = "Abilita Messaggio di Benvenuto"
L["OPTIONS_WELCOME_MESSAGE_DESC"] =
	"Mostra un saluto di una riga nella tua finestra di chat quando Water Dispenser viene caricato."
L["OPTIONS_MINIMAP"] = "Abilita Pulsante Minimappa"
L["OPTIONS_MINIMAP_DESC"] = "Mostra il pulsante della minimappa di Water Dispenser."
L["OPTIONS_RESET"] = "Reimposta"

L["OPTIONS_FEATURES_HEADER"] = "Funzionalità"

L["OPTIONS_COMMANDS_HEADER"] = "/Comandi"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "Apre l'interfaccia delle opzioni di questo add-on."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "Distribuisci"
L["OPTIONS_DISPENSE_MASTER"] = "Abilita Distribuzione"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] =
	"Riempie automaticamente la finestra di scambio quando si apre uno scambio, in base alle tue impostazioni."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "Chi riceve cosa e come arriva nelle sue borse."
L["OPTIONS_DISPENSE_SOLO"] = "Abilita per gli Sconosciuti"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"Riempie automaticamente la finestra di scambio quando scambi con qualcuno che non è nel tuo gruppo o nella tua incursione."
L["OPTIONS_DISPENSE_GROUP"] = "Abilita per il Gruppo"
L["OPTIONS_DISPENSE_GROUP_DESC"] =
	"Riempie automaticamente la finestra di scambio quando scambi con un membro del gruppo."
L["OPTIONS_DISPENSE_RAID"] = "Abilita per l'Incursione"
L["OPTIONS_DISPENSE_RAID_DESC"] =
	"Riempie automaticamente la finestra di scambio quando scambi con un membro dell'incursione."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "Unisci le Pile Parziali Dopo uno Scambio"
L["OPTIONS_RESTACK_DESC"] =
	"Acqua e cibo evocati finiscono in un nuovo slot della borsa a ogni evocazione e il gioco non li riunisce mai, così Water Dispenser li unisce una volta, subito dopo la chiusura di una finestra di scambio. Non li unisce mai in nessun altro momento, né in combattimento né mentre tieni qualcosa sul cursore."
L["OPTIONS_HOLD_MASTER_LOOT"] = "Trattieni Mentre Sei Responsabile del Bottino"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"Lascia vuota la finestra di scambio mentre sei responsabile del bottino in un'istanza, dato che quegli scambi servono a distribuire il bottino. Riempi finestra di scambio aggiunge comunque le tue quantità abituali."
L["OPTIONS_CONJURE_BUTTONS"] = "Mostra Pulsanti di Evocazione Accanto agli Scambi"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"Aggiunge sotto Riempi finestra di scambio dei pulsanti che evocano acqua, cibo o una pietra della salute che il tuo compagno di scambio può usare al suo livello. Ciò che crei finisce direttamente nello scambio aperto."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "Offri Forzieri ai Ladri"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	'Mette un forziere chiuso dalle tue borse nello slot "Non verrà commerciato" quando scambi con un ladro, così può scassinarlo durante lo scambio. Non lascia mai le tue borse.'
L["OPTIONS_MISSING_STACK_WARNINGS"] = "Abilita Notifiche Quando Rimani a Corto"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"Mostra una nota nella tua finestra di chat quando le tue borse non contengono abbastanza di un oggetto che hai impostato per dare la quantità scelta."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "Esempio"

L["OPTIONS_COMBAT_HEADER"] = "Combattimento"
L["OPTIONS_COMBAT_DESC"] = "WoW impedisce agli add-on di spostare oggetti in uno scambio durante il combattimento."
L["OPTIONS_COMBAT_NOTIFY"] = "Abilita Notifiche Quando la Distribuzione è Bloccata"
L["OPTIONS_COMBAT_NOTIFY_DESC"] =
	"Mostra una nota nella tua finestra di chat quando il combattimento impedisce di riempire uno scambio."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "Suggerimenti Inventario"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Mostra nei suggerimenti giocatore ciò che i membri del gruppo che usano Water Dispenser hanno impostato per la distribuzione, e segnala nelle tue borse gli oggetti che distribuisci tu."
L["OPTIONS_SHOW_INVENTORY"] = 'Abilita "Apri lo scambio" nei Suggerimenti Giocatore'
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"Aggiunge un blocco Water Dispenser ai suggerimenti dei giocatori elencando ciò che hanno impostato per la distribuzione e quanti ne possono dare. Il tuo viene sempre mostrato, che tu sia in gruppo o no."
L["OPTIONS_BAG_TOOLTIPS"] = "Abilita Suggerimenti Oggetti nelle Borse"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"Aggiunge una riga Water Dispenser al suggerimento di un oggetto nelle borse quando quell'oggetto è impostato per essere distribuito, così vedi a colpo d'occhio cosa consegnerà l'add-on."
L["OPTIONS_SHARE_INVENTORY"] = "Condividi il Mio Inventario"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"Comunica al tuo gruppo o alla tua incursione cosa hai da regalare, così appare quando passano il cursore su di te. Non scrive mai in chat e non raggiunge nessuno fuori dal tuo gruppo. Disattivandolo puoi comunque vedere i loro."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "Cibo Evocato"

L["TAB_DISPENSED_ITEMS"] = "Oggetti Distribuiti"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] =
	"%s è disattivato, quindi queste impostazioni non vengono usate. Il suo interruttore è nella pagina %s."
L["OPTIONS_ITEMS_DESC"] =
	"Imposta quanti oggetti distribuire di ciascun tipo. Le quantità si contano in singoli oggetti, quindi 20 acque sono 20 acque, e 1 pozione è 1 pozione. Una pila viene divisa fino alla quantità esatta se serve."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"Nessun oggetto impostato per ora. Seleziona Aggiungi Oggetto nell'elenco per aggiungere qualsiasi oggetto scambiabile dalle tue borse."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] = "Non distribuito mentre giochi come %s. Spunta %s in %s."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"Ancora non esce nulla. Ogni quantità è 0. Inserisci un numero in %s per iniziare."

L["OPTIONS_ITEM_AMOUNTS"] = "Quantità"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"Scegli quanti ne riceve ogni classe quando ci scambi, a seconda che sia sconosciuta, nel tuo gruppo, nella tua incursione o in un campo di battaglia. Zero significa che non riceverà mai questo oggetto."
L["OPTIONS_ITEM_EVERYONE"] = "Tutti"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Imposta questa quantità per tutte le classi in una volta quando premi Invio o fai clic sul segno di spunta, e resta vuoto quando le classi qui sotto non concordano."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "È più di quanto puoi dare di questo oggetto. Il massimo è %d."
L["OPTIONS_ITEM_COUNT_INVALID"] = "Inserisci un numero di oggetti."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "Quando Distribuire"
L["OPTIONS_ITEM_WHO"] = "Chi lo Riceve"
L["OPTIONS_ITEM_SHOWN"] = "Tooltip e Macro"
L["OPTIONS_ITEM_DISTRIBUTE"] = "Assegna"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"Stabilisce dove viene distribuito questo oggetto. In Istanza comprende spedizioni, incursioni, campi di battaglia e arene. Altrove, l'oggetto non viene mai scambiato, annunciato o mostrato nel tuo suggerimento."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "Sempre"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "In Istanza"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "Solo Gilda"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] = "Salta questo oggetto quando il tuo compagno di scambio non è nella tua gilda."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "Dà questo oggetto solo ai membri di <%s>."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] = "Non sei in nessuna gilda, quindi questo non dà l'oggetto a nessuno."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "Considera il Livello Richiesto dall'Oggetto"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] =
	"Salta questo oggetto quando il tuo compagno di scambio è sotto il livello richiesto dall'oggetto."
L["OPTIONS_ITEM_RESERVE"] = "Abilita Riserva"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"Tiene almeno questa quantità nelle tue borse. Solo ciò che supera quel numero viene distribuito, mostrato nel tuo suggerimento giocatore o elencato nella macro di annuncio."
L["OPTIONS_ITEM_PLAYER_CAP"] = "Abilita Massimo per Giocatore"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"Smette di dare questo oggetto a qualcuno quando ne ha ricevuti questo numero da te. I conteggi ripartono quando esci dal gioco, ricarichi o cambi le quantità di questo oggetto."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "Includi Quantità nel Suggerimento Giocatore e nella Macro di Annuncio"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"Disattivata nomina l'oggetto senza numero accanto, cosa che si legge meglio per qualcosa di cui porti sempre un solo esemplare, come una pietra della salute."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "Distribuisci Solo Giocando Queste Classi"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"Riempie gli scambi, inserisce questo oggetto nella macro di annuncio e lo mostra nel tuo suggerimento giocatore solo se la classe del tuo personaggio è selezionata qui sotto."
L["OPTIONS_ITEM_REMOVE"] = "Rimuovi Oggetto"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "Rimuovere questo oggetto dai tuoi oggetti distribuiti?"

L["OPTIONS_SCOPE_SOLO"] = "Sconosciuti"
L["OPTIONS_SCOPE_GROUP"] = "Gruppo"
L["OPTIONS_SCOPE_RAID"] = "Incursione"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "Campo di battaglia"

L["OPTIONS_ADD_ITEM"] = "Aggiungi Oggetto"
L["OPTIONS_ADD_DESC"] =
	"Seleziona un qualsiasi oggetto scambiabile dalle tue borse per aggiungerlo ai tuoi oggetti distribuiti. Gli oggetti già impostati o vincolati non appariranno."
L["OPTIONS_ADD_SELECT"] = "Oggetti Disponibili"
L["OPTIONS_ADD_BUTTON"] = "Aggiungi agli Oggetti Distribuiti"
L["OPTIONS_ADD_EMPTY"] = "Nessun oggetto scambiabile trovato nelle tue borse."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "Annunci"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser può creare una macro che annuncia ciò che ti resta da distribuire. La macro sceglie il canale automaticamente (Dire senza gruppo, Gruppo in un gruppo, Incursione in un'incursione, Istanza in un gruppo di spedizione o campo di battaglia) e usa le quantità più recenti dalle tue borse."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "Abilita Macro di Annuncio"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'Mantiene aggiornata una macro specifica del personaggio chiamata "- Dispenser" con i tuoi oggetti distribuiti attuali, ed elimina la macro quando la disattivi.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"Niente da annunciare. Imposta degli oggetti, riempi le borse o abbassa una riserva in Abilita Riserva."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"Niente da annunciare finché Abilita Distribuzione è disattivata. Attivala in Water Dispenser > Distribuisci."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "Invia Messaggi In"
L["SEND_MESSAGES_IN_DESC"] =
	"Imposta la lingua in cui è scritta la macro di annuncio. Scegliendo un'altra lingua si usa la sua frase finale predefinita, a meno che tu non abbia scritto la tua."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "Frase Finale"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"Imposta cosa dice l'annuncio dopo l'elenco di ciò che distribuisci. Lascialo vuoto e l'elenco chiude la riga."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "Troppo lungo, quindi viene inviata la frase finale predefinita."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "Reimposta la frase finale al testo predefinito."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "e"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Aiuta Water Dispenser a Salire di Livello"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"Questo add-on è stato creato da giocatori che amano questo gioco e vogliono renderlo il più divertente possibile per tutti. Non chiederemo mai donazioni. La vera soddisfazione è sapere che il nostro lavoro rende il gioco un po' migliore per te. Se è così, ci farebbe piacere saperlo!"
L["OPTIONS_LEVEL_UP_WAYS"] = "Ecco alcuni modi in cui puoi aiutarci a raggiungere più giocatori."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• Condividi il tuo Parere: Hai trovato un bug o hai un'idea? Faccelo sapere su Discord. Il tuo parere ci aiuta a migliorare l'add-on, e le pull request sono sempre benvenute."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• Dillo a un Amico: Conosci qualcuno a cui potrebbe piacere questo add-on? Parlagliene. Il passaparola aiuta più giocatori a scoprire ottimi add-on."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• Aggiungilo ai Preferiti su CurseForge: Apri il link di CurseForge qui sotto, accedi e fai clic sulla stella sotto il pulsante Download. I preferiti aiutano più giocatori a scoprire l'add-on."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• Dagli una Star su GitHub: Apri il link di GitHub qui sotto, accedi e fai clic su Star in alto a destra. Le Star aiutano il progetto a ottenere più strumenti gratuiti per sviluppatori."
L["OPTIONS_LEVEL_UP_THANKS"] = "Grazie per aver scelto Water Dispenser!"

L["OPTIONS_FEEDBACK"] = "Feedback e Supporto"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "Link per Feedback e Supporto"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "Per copiare un link, fai clic nella sua casella, poi premi Ctrl+A e Ctrl+C."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "Versione %s"

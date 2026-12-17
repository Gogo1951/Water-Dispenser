local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "frFR")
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
L["LOADING_ITEM"] = "Chargement de l'ID : %d"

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
	"Version %s. Les paramètres (y compris l'option pour désactiver ce message) se trouvent dans Options > AddOns > Water Dispenser. Vous aimez cet add-on ? Parlez-en à un ami, ajoutez-le à vos favoris sur CurseForge ou donnez-lui une Star sur GitHub. (="
L["CHAT_NO_TRADE"] = "Aucune fenêtre d'échange active."
L["CHAT_COMBAT_BLOCKED"] = "WoW bloque les échanges automatisés pendant le combat."
L["CHAT_OPTIONS_IN_COMBAT"] =
	"Par mesure de sécurité, l'interface des options ne peut pas être ouverte pendant le combat."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s non ajouté. %s a déjà reçu %d de votre part. Les compteurs repartent à zéro quand vous vous déconnectez ou rechargez."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s non ajouté. Le jeu a refusé de séparer %d d'une pile. Réglez la quantité sur une pile complète (%d) pour le donner."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"Aucun objet n'est configuré pour être distribué pendant que vous jouez un %s. Ouvrez Options > AddOns > Water Dispenser > Objets distribués pour activer des objets pour cette classe."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = 'Macro d\'annonce "- Dispenser" supprimée.'
L["CHAT_MACRO_FULL"] =
	"Impossible de créer la macro d'annonce. Tous les emplacements de macro du personnage sont utilisés."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "Lancez l'échange"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "Distribué lors des échanges"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "À donner"
L["TOOLTIP_RESERVE"] = "Réserve"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "Vider la fenêtre d'échange"
L["BUTTON_FILL"] = "Remplir la fenêtre d'échange"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "Ajout de %s."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "Il manque %d %s. Pas assez dans vos sacs."
L["TRADE_STATUS_SHORT_RESERVE"] = "Il manque %d %s. Votre réserve garde le reste."
L["TRADE_STATUS_DISPENSE_OFF"] =
	"Distribuer est désactivé. Remplir la fenêtre d'échange ajoute toujours vos quantités habituelles."
L["TRADE_STATUS_OFF_STRANGERS"] =
	"Distribuer est désactivé pour les inconnus. Remplir la fenêtre d'échange ajoute toujours vos quantités habituelles."
L["TRADE_STATUS_OFF_PARTY"] =
	"Distribuer est désactivé pour les membres du groupe. Remplir la fenêtre d'échange ajoute toujours vos quantités habituelles."
L["TRADE_STATUS_OFF_RAID"] =
	"Distribuer est désactivé pour les membres du raid. Remplir la fenêtre d'échange ajoute toujours vos quantités habituelles."
L["TRADE_STATUS_MASTER_LOOT"] =
	"Retenu tant que vous êtes maître du butin. Remplir la fenêtre d'échange ajoute toujours vos quantités habituelles."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "Réglé sur 0 pour %s, donc pas de %s."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s n'est distribué qu'en instance."
L["TRADE_STATUS_GUILD_ONLY"] = "%s ne va qu'à votre guilde."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s ne peut pas utiliser votre %s avant le niveau %d."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s a un niveau trop bas pour %s."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s a atteint votre maximum par joueur pour %s."
L["TRADE_STATUS_NONE_HELD"] = "Vous n'avez pas de %s à donner."
L["TRADE_STATUS_CLEARED"] = "Vidé."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "Colonne %s, ligne %s."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"%s a ajouté un objet, donc vos objets ont été retirés. Remplir la fenêtre d'échange les remet."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "Crée %s, le meilleur que %s (niveau %d) peut utiliser."
L["TRADE_CONJURE_MAKES_LOWEST"] = "Crée %s, le rang le plus bas que vous connaissez."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "Activé"
L["MENU_OFF"] = "Désactivé"
L["MENU_TOGGLE"] = "Basculer"
L["MENU_OPTIONS"] = "Options de Water Dispenser"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "%d de plus"
L["MENU_MORE_FEATURES"] = "Autres fonctionnalités"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d activées"
L["MENU_FEATURE_COUNT_OFF"] = "%d désactivées"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "Macro d'annonce"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = '"Lancez l\'échange" dans les infobulles de joueur'
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "Infobulles des objets des sacs"
L["FEATURE_TRADE_WINDOW_PANEL"] = "Panneau de la fenêtre d'échange"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "Activer le panneau de la fenêtre d'échange"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"Affiche à côté de la fenêtre d'échange une fenêtre avec des boutons pour vider ou remplir l'échange, les boutons d'invocation et ce que contient l'échange. Désactivé, l'échange se remplit toujours automatiquement."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "Rapport de distribution"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"Distribution de consommables sans effort pour mages et démonistes. Remplit automatiquement les fenêtres d'échange avec de l'eau, de la nourriture et des pierres de soins invoquées, au bon rang et en bonne quantité pour chaque joueur. Ajoutez n'importe quel objet, du Sable de sablier aux potions, et approvisionnez tout un raid en quelques secondes."

L["OPTIONS_WELCOME_MESSAGE"] = "Activer le message de bienvenue"
L["OPTIONS_WELCOME_MESSAGE_DESC"] =
	"Affiche un message de bienvenue d'une ligne dans votre fenêtre de discussion au chargement de Water Dispenser."
L["OPTIONS_MINIMAP"] = "Activer le bouton de la minicarte"
L["OPTIONS_MINIMAP_DESC"] = "Affiche le bouton Water Dispenser sur la minicarte."
L["OPTIONS_RESET"] = "Réinitialiser"

L["OPTIONS_FEATURES_HEADER"] = "Fonctionnalités"

L["OPTIONS_COMMANDS_HEADER"] = "/Commandes"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "Ouvre l'interface des options de cet add-on."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "Distribuer"
L["OPTIONS_DISPENSE_MASTER"] = "Activer la distribution"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] =
	"Remplit automatiquement la fenêtre d'échange à son ouverture, selon vos paramètres."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "Qui reçoit quoi, et comment cela arrive dans ses sacs."
L["OPTIONS_DISPENSE_SOLO"] = "Activer pour les inconnus"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"Remplit automatiquement la fenêtre d'échange lors d'un échange avec quelqu'un qui n'est ni dans votre groupe ni dans votre raid."
L["OPTIONS_DISPENSE_GROUP"] = "Activer pour le groupe"
L["OPTIONS_DISPENSE_GROUP_DESC"] =
	"Remplit automatiquement la fenêtre d'échange lors d'un échange avec un membre du groupe."
L["OPTIONS_DISPENSE_RAID"] = "Activer pour le raid"
L["OPTIONS_DISPENSE_RAID_DESC"] =
	"Remplit automatiquement la fenêtre d'échange lors d'un échange avec un membre du raid."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "Regrouper les piles partielles après un échange"
L["OPTIONS_RESTACK_DESC"] =
	"L'eau et la nourriture invoquées se posent dans un nouvel emplacement de sac à chaque incantation et le jeu ne les regroupe jamais, alors Water Dispenser les réunit une fois, juste après la fermeture d'une fenêtre d'échange. Il ne les réunit jamais à un autre moment, ni en combat, ni tant que vous tenez quelque chose sur votre curseur."
L["OPTIONS_HOLD_MASTER_LOOT"] = "Retenir tant que vous êtes maître du butin"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"Laisse la fenêtre d'échange vide tant que vous êtes maître du butin en instance, puisque ces échanges servent à distribuer le butin. Remplir la fenêtre d'échange ajoute toujours vos quantités habituelles."
L["OPTIONS_CONJURE_BUTTONS"] = "Afficher les boutons d'invocation à côté des échanges"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"Ajoute sous Remplir la fenêtre d'échange des boutons qui invoquent de l'eau, de la nourriture ou une pierre de soins que votre partenaire d'échange peut utiliser à son niveau. Ce que vous créez va directement dans l'échange ouvert."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "Proposer les coffrets aux voleurs"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	"Place un coffret verrouillé de vos sacs dans l'emplacement \"Ne sera pas échangé\" quand vous échangez avec un voleur, pour qu'il puisse le crocheter pendant l'échange. Il ne quitte jamais vos sacs."
L["OPTIONS_MISSING_STACK_WARNINGS"] = "Activer les notifications quand vous êtes à court"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"Affiche une note dans votre fenêtre de discussion quand vos sacs ne contiennent pas assez d'un objet que vous avez configuré pour donner la quantité définie."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "Exemple"

L["OPTIONS_COMBAT_HEADER"] = "Combat"
L["OPTIONS_COMBAT_DESC"] = "WoW empêche les add-ons de déplacer des objets dans un échange pendant le combat."
L["OPTIONS_COMBAT_NOTIFY"] = "Activer les notifications quand la distribution est bloquée"
L["OPTIONS_COMBAT_NOTIFY_DESC"] =
	"Affiche une note dans votre fenêtre de discussion quand le combat empêche un échange de se remplir."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "Infobulles d'inventaire"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Affiche dans les infobulles de joueur ce que les membres du groupe qui utilisent Water Dispenser ont configuré à distribuer, et signale dans vos propres sacs les objets que vous distribuez."
L["OPTIONS_SHOW_INVENTORY"] = 'Activer "Lancez l\'échange" dans les infobulles de joueur'
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"Ajoute un bloc Water Dispenser aux infobulles de joueur listant ce qu'ils ont configuré à distribuer et combien ils peuvent en donner. Le vôtre s'affiche toujours, que vous soyez en groupe ou non."
L["OPTIONS_BAG_TOOLTIPS"] = "Activer les infobulles des objets des sacs"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"Ajoute une ligne Water Dispenser à l'infobulle d'un objet de vos sacs quand cet objet est configuré pour être distribué, afin de voir d'un coup d'œil ce que l'add-on remettra."
L["OPTIONS_SHARE_INVENTORY"] = "Partager mon inventaire"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"Indique à votre groupe ou raid ce que vous avez à donner, pour que cela s'affiche quand ils vous survolent. Ne publie jamais rien dans la discussion et n'atteint personne en dehors de votre groupe. Le désactiver vous laisse toujours voir les leurs."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "Nourriture invoquée"

L["TAB_DISPENSED_ITEMS"] = "Objets distribués"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] =
	"%s est désactivé, donc ces réglages ne sont pas utilisés. Son interrupteur se trouve sur la page %s."
L["OPTIONS_ITEMS_DESC"] =
	"Définissez combien distribuer de chaque objet. Les quantités se comptent en objets individuels, donc 20 eaux signifient 20 eaux, et 1 potion signifie 1 potion. Une pile est découpée à la quantité exacte s'il le faut."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"Aucun objet configuré pour l'instant. Sélectionnez Ajouter un objet dans la liste pour ajouter n'importe quel objet échangeable de vos sacs."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] = "Non distribué pendant que vous jouez un %s. Cochez %s sous %s."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"Rien ne part encore. Toutes les quantités sont à 0. Saisissez un nombre dans %s pour commencer."

L["OPTIONS_ITEM_AMOUNTS"] = "Quantités"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"Choisissez combien chaque classe reçoit lors d'un échange, selon qu'elle est inconnue, dans votre groupe, dans votre raid ou sur un champ de bataille. Zéro signifie qu'elle ne recevra jamais cet objet."
L["OPTIONS_ITEM_EVERYONE"] = "Tous"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Définit cette quantité pour toutes les classes d'un coup quand vous appuyez sur Entrée ou cliquez sur la coche, et reste vide quand les classes ci-dessous ne sont pas toutes d'accord."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "C'est plus que ce que vous pouvez donner de cet objet. Le maximum est %d."
L["OPTIONS_ITEM_COUNT_INVALID"] = "Saisissez un nombre d'objets."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "Quand distribuer"
L["OPTIONS_ITEM_WHO"] = "Qui le reçoit"
L["OPTIONS_ITEM_SHOWN"] = "Infobulle et macro"
L["OPTIONS_ITEM_DISTRIBUTE"] = "Attribuer"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"Définit où cet objet est distribué. En instance couvre les donjons, les raids, les champs de bataille et les arènes. Partout ailleurs, l'objet n'est jamais échangé, annoncé ni affiché dans votre infobulle."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "Toujours"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "En instance"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "Guilde uniquement"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] = "Ignore cet objet quand votre partenaire d'échange n'est pas dans votre guilde."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "Ne donne cet objet qu'aux membres de <%s>."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] = "Vous n'êtes dans aucune guilde, donc ceci ne donne l'objet à personne."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "Prendre en compte le niveau requis de l'objet"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] =
	"Ignore cet objet quand votre partenaire d'échange est en dessous du niveau requis par l'objet."
L["OPTIONS_ITEM_RESERVE"] = "Activer la réserve"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"Garde au moins cette quantité dans vos sacs. Seul ce qui dépasse ce nombre est distribué, affiché dans votre infobulle de joueur ou listé dans la macro d'annonce."
L["OPTIONS_ITEM_PLAYER_CAP"] = "Activer le maximum par joueur"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"Arrête de donner cet objet à quelqu'un une fois qu'il en a reçu autant de votre part. Les compteurs repartent à zéro quand vous vous déconnectez, rechargez ou modifiez les quantités de cet objet."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "Inclure la quantité dans l'infobulle de joueur et la macro d'annonce"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"Désactivé nomme l'objet sans nombre à côté, ce qui se lit mieux pour un objet dont vous ne portez jamais qu'un exemplaire, comme une pierre de soins."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "Distribuer uniquement en jouant ces classes"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"Remplit les échanges, inscrit cet objet dans la macro d'annonce et l'affiche dans votre infobulle de joueur uniquement si la classe de votre personnage est sélectionnée ci-dessous."
L["OPTIONS_ITEM_REMOVE"] = "Supprimer l'objet"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "Retirer cet objet de vos objets distribués ?"

L["OPTIONS_SCOPE_SOLO"] = "Inconnus"
L["OPTIONS_SCOPE_GROUP"] = "Groupe"
L["OPTIONS_SCOPE_RAID"] = "Raid"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "Champ de bataille"

L["OPTIONS_ADD_ITEM"] = "Ajouter un objet"
L["OPTIONS_ADD_DESC"] =
	"Sélectionnez n'importe quel objet échangeable dans vos sacs pour l'ajouter à vos objets distribués. Les objets déjà configurés ou liés n'apparaissent pas."
L["OPTIONS_ADD_SELECT"] = "Objets disponibles"
L["OPTIONS_ADD_BUTTON"] = "Ajouter aux objets distribués"
L["OPTIONS_ADD_EMPTY"] = "Aucun objet échangeable trouvé dans vos sacs."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "Annonces"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser peut créer une macro qui annonce ce qu'il vous reste à distribuer. La macro choisit le bon canal automatiquement (Dire hors groupe, Groupe en groupe, Raid en raid, Instance dans un groupe de donjon ou de champ de bataille) et utilise les quantités les plus récentes de vos sacs."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "Activer la macro d'annonce"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'Maintient à jour une macro propre au personnage nommée "- Dispenser" avec vos objets distribués actuels, et supprime la macro quand vous la désactivez.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"Rien à annoncer. Configurez des objets, remplissez vos sacs ou abaissez une réserve dans Activer la réserve."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"Rien à annoncer tant qu'Activer la distribution est désactivé. Activez-le dans Water Dispenser > Distribuer."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "Envoyer les messages en"
L["SEND_MESSAGES_IN_DESC"] =
	"Définit la langue dans laquelle la macro d'annonce est écrite. Choisir une autre langue insère sa phrase de fin par défaut, sauf si vous avez écrit la vôtre."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "Phrase de fin"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"Définit ce que dit l'annonce après la liste de ce que vous donnez. Laissez-la vide et la ligne se termine par la liste."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "Trop long, la phrase de fin par défaut est donc envoyée à la place."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "Réinitialise la phrase de fin au texte par défaut."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "et"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Aidez Water Dispenser à monter de niveau"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"Cet add-on a été créé par des joueurs qui adorent ce jeu et veulent le rendre aussi amusant que possible pour tout le monde. Nous ne demanderons jamais de dons. Notre vraie satisfaction, c'est de savoir que notre travail rend le jeu un peu meilleur pour vous. Si c'est le cas, nous serions ravis de l'entendre !"
L["OPTIONS_LEVEL_UP_WAYS"] = "Voici quelques façons de nous aider à toucher plus de joueurs."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• Donnez votre avis : Vous avez trouvé un bug ou vous avez une idée ? Dites-le-nous sur Discord. Vos retours nous aident à améliorer l'add-on, et les pull requests sont toujours les bienvenues."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• Parlez-en à un ami : Vous connaissez quelqu'un qui pourrait aimer cet add-on ? Parlez-lui-en. Le bouche-à-oreille aide plus de joueurs à découvrir de bons add-ons."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• Ajoutez-le à vos favoris sur CurseForge : Ouvrez le lien CurseForge ci-dessous, connectez-vous et cliquez sur l'étoile sous le bouton Download. Les favoris aident plus de joueurs à découvrir l'add-on."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• Donnez une Star sur GitHub : Ouvrez le lien GitHub ci-dessous, connectez-vous et cliquez sur Star en haut à droite. Les Stars aident le projet à obtenir davantage d'outils de développement gratuits."
L["OPTIONS_LEVEL_UP_THANKS"] = "Merci d'avoir choisi Water Dispenser !"

L["OPTIONS_FEEDBACK"] = "Commentaires et assistance"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "Liens pour commentaires et assistance"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "Pour copier un lien, cliquez dans sa case, puis appuyez sur Ctrl+A et Ctrl+C."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "Version %s"

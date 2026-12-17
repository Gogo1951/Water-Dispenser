local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "esES")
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
L["LOADING_ITEM"] = "Cargando ID: %d"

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
	"Versión %s. Los ajustes (incluida la opción de desactivar este mensaje) están en Opciones > Accesorios > Water Dispenser. ¿Te gusta este accesorio? Cuéntaselo a un amigo, márcalo como favorito en CurseForge o dale una Star en GitHub. (="
L["CHAT_NO_TRADE"] = "No hay ninguna ventana de comercio activa."
L["CHAT_COMBAT_BLOCKED"] = "WoW bloquea los intercambios automatizados durante el combate."
L["CHAT_OPTIONS_IN_COMBAT"] = "Como medida de seguridad, la interfaz de opciones no puede abrirse durante el combate."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s no añadido. %s ya ha recibido %d de ti. Los recuentos se reinician al cerrar sesión o recargar."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s no añadido. El juego no quiso separar %d de una pila. Fija la cantidad en una pila completa (%d) para entregarlo."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"No hay objetos configurados para dispensar mientras juegas con un %s. Abre Opciones > Accesorios > Water Dispenser > Objetos dispensados para habilitar objetos para esta clase."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = 'Macro de anuncio "- Dispenser" eliminada.'
L["CHAT_MACRO_FULL"] = "No se pudo crear la macro de anuncio. Todas las ranuras de macro del personaje están en uso."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "Abre comercio"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "Se reparte en comercios"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "Para dar"
L["TOOLTIP_RESERVE"] = "Reserva"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "Limpiar ventana de comercio"
L["BUTTON_FILL"] = "Llenar ventana de comercio"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "Añadido %s."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "Faltan %d %s. No hay suficientes en tus bolsas."
L["TRADE_STATUS_SHORT_RESERVE"] = "Faltan %d %s. Tu reserva guarda el resto."
L["TRADE_STATUS_DISPENSE_OFF"] =
	"Dispensar está desactivado. Llenar ventana de comercio sigue añadiendo tus cantidades habituales."
L["TRADE_STATUS_OFF_STRANGERS"] =
	"Dispensar está desactivado para desconocidos. Llenar ventana de comercio sigue añadiendo tus cantidades habituales."
L["TRADE_STATUS_OFF_PARTY"] =
	"Dispensar está desactivado para miembros del grupo. Llenar ventana de comercio sigue añadiendo tus cantidades habituales."
L["TRADE_STATUS_OFF_RAID"] =
	"Dispensar está desactivado para miembros de la banda. Llenar ventana de comercio sigue añadiendo tus cantidades habituales."
L["TRADE_STATUS_MASTER_LOOT"] =
	"Retenido mientras eres maestro despojador. Llenar ventana de comercio sigue añadiendo tus cantidades habituales."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "Fijado en 0 para %s, así que no sale nada de %s."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s solo se reparte en instancias."
L["TRADE_STATUS_GUILD_ONLY"] = "%s solo va para tu hermandad."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s no puede usar tu %s hasta el nivel %d."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s tiene un nivel demasiado bajo para %s."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s ya ha alcanzado tu máximo por jugador de %s."
L["TRADE_STATUS_NONE_HELD"] = "No tienes %s para dar."
L["TRADE_STATUS_CLEARED"] = "Vaciado."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "Columna %s, fila %s."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"%s añadió un objeto, así que tus objetos se retiraron. Llenar ventana de comercio los vuelve a poner."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "Crea %s, lo mejor que %s (nivel %d) puede usar."
L["TRADE_CONJURE_MAKES_LOWEST"] = "Crea %s, el rango más bajo que conoces."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "Activado"
L["MENU_OFF"] = "Desactivado"
L["MENU_TOGGLE"] = "Alternar"
L["MENU_OPTIONS"] = "Opciones de Water Dispenser"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "%d más"
L["MENU_MORE_FEATURES"] = "Más funciones"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d activadas"
L["MENU_FEATURE_COUNT_OFF"] = "%d desactivadas"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "Macro de anuncio"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = '"Abre comercio" en las descripciones de jugador'
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "Descripciones de objetos de las bolsas"
L["FEATURE_TRADE_WINDOW_PANEL"] = "Panel de la ventana de comercio"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "Activar panel de la ventana de comercio"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"Muestra una ventana junto a la ventana de comercio con botones para vaciar o llenar el comercio, los botones de conjuración y lo que contiene el comercio. Desactivado, el comercio se sigue llenando automáticamente."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "Informe de reparto"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"Reparto de consumibles sin esfuerzo para magos y brujos. Llena automáticamente las ventanas de comercio con agua, comida y piedras de salud conjuradas, del rango y la cantidad adecuados para cada jugador. Añade cualquier objeto, desde Arena de reloj de arena hasta pociones, y abastece a toda una banda en segundos."

L["OPTIONS_WELCOME_MESSAGE"] = "Activar mensaje de bienvenida"
L["OPTIONS_WELCOME_MESSAGE_DESC"] =
	"Muestra un saludo de una línea en tu ventana de chat cuando Water Dispenser se carga."
L["OPTIONS_MINIMAP"] = "Activar botón del minimapa"
L["OPTIONS_MINIMAP_DESC"] = "Muestra el botón de Water Dispenser en el minimapa."
L["OPTIONS_RESET"] = "Restablecer"

L["OPTIONS_FEATURES_HEADER"] = "Funciones"

L["OPTIONS_COMMANDS_HEADER"] = "/Comandos"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "Abre la interfaz de opciones de este accesorio."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "Dispensar"
L["OPTIONS_DISPENSE_MASTER"] = "Activar dispensado"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] =
	"Llena automáticamente la ventana de comercio al abrirse un intercambio, según tus ajustes."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "Quién recibe qué y cómo llega a sus bolsas."
L["OPTIONS_DISPENSE_SOLO"] = "Activar para desconocidos"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"Llena la ventana de comercio automáticamente al comerciar con alguien que no está en tu grupo ni en tu banda."
L["OPTIONS_DISPENSE_GROUP"] = "Activar para grupo"
L["OPTIONS_DISPENSE_GROUP_DESC"] =
	"Llena la ventana de comercio automáticamente al comerciar con un miembro del grupo."
L["OPTIONS_DISPENSE_RAID"] = "Activar para banda"
L["OPTIONS_DISPENSE_RAID_DESC"] =
	"Llena la ventana de comercio automáticamente al comerciar con un miembro de la banda."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "Combinar pilas parciales tras un comercio"
L["OPTIONS_RESTACK_DESC"] =
	"El agua y la comida conjuradas caen en una ranura nueva de la bolsa con cada lanzamiento y el juego nunca las vuelve a juntar, así que Water Dispenser las combina una vez, justo después de que se cierre una ventana de comercio. Nunca las combina en ningún otro momento, ni en combate ni mientras llevas algo en el cursor."
L["OPTIONS_HOLD_MASTER_LOOT"] = "Retener mientras eres maestro despojador"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"Deja vacía la ventana de comercio mientras eres maestro despojador en una instancia, ya que esos comercios sirven para repartir botín. Llenar ventana de comercio sigue añadiendo tus cantidades habituales."
L["OPTIONS_CONJURE_BUTTONS"] = "Mostrar botones de conjuración junto a los comercios"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"Añade botones bajo Llenar ventana de comercio que conjuran agua, comida o una piedra de salud que tu compañero de comercio puede usar a su nivel. Lo que creas va directo al comercio abierto."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "Ofrecer cajas fuertes a los pícaros"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	'Coloca una caja fuerte cerrada de tus bolsas en la ranura "No se comerciará" cuando comercias con un pícaro, para que pueda forzarla durante el intercambio. Nunca sale de tus bolsas.'
L["OPTIONS_MISSING_STACK_WARNINGS"] = "Activar notificaciones cuando te quedes corto"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"Muestra un aviso en tu ventana de chat cuando tus bolsas no tienen suficiente de un objeto que has configurado para dar la cantidad que fijaste."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "Ejemplo"

L["OPTIONS_COMBAT_HEADER"] = "Combate"
L["OPTIONS_COMBAT_DESC"] = "WoW impide que los accesorios muevan objetos a un comercio durante el combate."
L["OPTIONS_COMBAT_NOTIFY"] = "Activar notificaciones cuando el dispensado esté bloqueado"
L["OPTIONS_COMBAT_NOTIFY_DESC"] =
	"Muestra un aviso en tu ventana de chat cuando el combate impide que se llene un comercio."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "Descripciones de inventario"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Muestra en las descripciones de jugador lo que los miembros del grupo que usan Water Dispenser tienen configurado para repartir, y marca en tus propias bolsas los objetos que tú repartes."
L["OPTIONS_SHOW_INVENTORY"] = 'Activar "Abre comercio" en las descripciones de jugador'
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"Añade un bloque de Water Dispenser a las descripciones de jugador con lo que tienen configurado para repartir y cuántos pueden dar. El tuyo siempre se muestra, estés en grupo o no."
L["OPTIONS_BAG_TOOLTIPS"] = "Activar descripciones de objetos de las bolsas"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"Añade una línea de Water Dispenser a la descripción de un objeto de tus bolsas cuando ese objeto está configurado para repartirse, para que veas de un vistazo qué entregará el accesorio."
L["OPTIONS_SHARE_INVENTORY"] = "Compartir mi inventario"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"Indica a tu grupo o banda lo que tienes para regalar, para que aparezca cuando pasen el ratón sobre ti. Nunca publica en el chat ni llega a nadie fuera de tu grupo. Al desactivarlo sigues viendo lo de los demás."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "Comida mágica"

L["TAB_DISPENSED_ITEMS"] = "Objetos dispensados"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] =
	"%s está desactivado, así que estos ajustes no se están usando. Su interruptor está en la página %s."
L["OPTIONS_ITEMS_DESC"] =
	"Indica cuántos de cada objeto dispensar. Las cantidades se cuentan en objetos individuales, así que 20 aguas son 20 aguas, y 1 poción es 1 poción. Una pila se divide hasta la cantidad exacta si hace falta."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"Aún no hay objetos configurados. Selecciona Añadir objeto en la lista para añadir cualquier objeto comerciable de tus bolsas."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] = "No se reparte mientras juegas con un %s. Marca %s en %s."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"Todavía no sale nada. Todas las cantidades están en 0. Escribe un número en %s para empezar."

L["OPTIONS_ITEM_AMOUNTS"] = "Cantidades"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"Elige cuántos recibe cada clase al comerciar con ella, según si es un desconocido, está en tu grupo, en tu banda o en un campo de batalla. Cero significa que nunca recibirán este objeto."
L["OPTIONS_ITEM_EVERYONE"] = "Todos"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Fija esta cantidad para todas las clases a la vez cuando pulsas Intro o haces clic en la marca de verificación, y aparece en blanco cuando las clases de abajo no coinciden."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "Eso es más de lo que puedes dar de este objeto. El máximo es %d."
L["OPTIONS_ITEM_COUNT_INVALID"] = "Introduce un número de objetos."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "Cuándo repartir"
L["OPTIONS_ITEM_WHO"] = "Quién lo recibe"
L["OPTIONS_ITEM_SHOWN"] = "Descripción y macro"
L["OPTIONS_ITEM_DISTRIBUTE"] = "Repartir"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"Establece dónde se reparte este objeto. En instancia abarca mazmorras, bandas, campos de batalla y arenas. En cualquier otro lugar, el objeto nunca se comercia, se anuncia ni se muestra en tu descripción."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "Siempre"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "En instancia"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "Solo hermandad"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] = "Omite este objeto cuando tu compañero de comercio no está en tu hermandad."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "Solo da este objeto a miembros de <%s>."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] = "No estás en ninguna hermandad, así que esto no da el objeto a nadie."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "Tener en cuenta el nivel requerido del objeto"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] =
	"Omite este objeto cuando tu compañero de comercio está por debajo del nivel requerido del objeto."
L["OPTIONS_ITEM_RESERVE"] = "Activar reserva"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"Guarda al menos esta cantidad en tus bolsas. Solo lo que exceda ese número se dispensa, se muestra en tu descripción de jugador o aparece en la macro de anuncio."
L["OPTIONS_ITEM_PLAYER_CAP"] = "Activar máximo por jugador"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"Deja de dar este objeto a alguien cuando ya ha recibido esta cantidad de ti. Los recuentos se reinician al cerrar sesión, recargar o cambiar las cantidades de este objeto."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "Incluir cantidad en la descripción de jugador y la macro de anuncio"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"Desactivado nombra el objeto sin número al lado, lo que queda mejor para algo de lo que solo llevas uno, como una piedra de salud."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "Dispensar solo al jugar con estas clases"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"Llena comercios, añade este objeto a la macro de anuncio y lo muestra en tu descripción de jugador solo cuando la clase de tu personaje esté seleccionada abajo."
L["OPTIONS_ITEM_REMOVE"] = "Eliminar objeto"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "¿Eliminar este objeto de tus objetos dispensados?"

L["OPTIONS_SCOPE_SOLO"] = "Desconocidos"
L["OPTIONS_SCOPE_GROUP"] = "Grupo"
L["OPTIONS_SCOPE_RAID"] = "Banda"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "Campo de batalla"

L["OPTIONS_ADD_ITEM"] = "Añadir objeto"
L["OPTIONS_ADD_DESC"] =
	"Selecciona cualquier objeto comerciable de tus bolsas para añadirlo a tus objetos dispensados. Los objetos que ya has configurado o que están ligados al alma no aparecerán."
L["OPTIONS_ADD_SELECT"] = "Objetos disponibles"
L["OPTIONS_ADD_BUTTON"] = "Añadir a objetos dispensados"
L["OPTIONS_ADD_EMPTY"] = "No se encontraron objetos comerciables en tus bolsas."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "Anuncios"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser puede crear una macro que anuncia lo que te queda por repartir. La macro elige el canal automáticamente (Decir sin grupo, Grupo en un grupo, Banda en una banda, Instancia en un grupo de mazmorra o campo de batalla) y usa las cantidades más recientes de tus bolsas."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "Activar macro de anuncio"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'Mantiene actualizada una macro específica del personaje llamada "- Dispenser" con tus objetos dispensados actuales, y elimina la macro cuando lo desactivas.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"Nada que anunciar. Configura objetos, repón tus bolsas o baja una reserva en Activar reserva."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"Nada que anunciar mientras Activar dispensado esté desactivado. Actívalo en Water Dispenser > Dispensar."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "Enviar mensajes en"
L["SEND_MESSAGES_IN_DESC"] =
	"Establece el idioma en que se escribe la macro de anuncio. Al elegir otro idioma se usa su frase final predeterminada, salvo que hayas escrito la tuya."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "Frase final"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"Establece lo que dice el anuncio después de la lista de lo que repartes. Déjalo vacío y la lista termina la línea."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "Demasiado largo, así que se envía la frase final predeterminada."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "Restablece la frase final al texto predeterminado."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "y"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Ayuda a Water Dispenser a subir de nivel"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"Este accesorio lo han creado jugadores que adoran este juego y quieren hacerlo lo más divertido posible para todos. Nunca pediremos donaciones. La verdadera satisfacción es saber que nuestro trabajo hace que el juego sea un poco mejor para ti. Si es así, ¡nos encantaría saberlo!"
L["OPTIONS_LEVEL_UP_WAYS"] = "Estas son algunas formas de ayudarnos a llegar a más jugadores."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• Comparte tu opinión: ¿Has encontrado un error o tienes una idea? Cuéntanoslo en Discord. Tus comentarios nos ayudan a mejorar el accesorio, y las pull requests siempre son bienvenidas."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• Cuéntaselo a un amigo: ¿Conoces a alguien a quien le podría gustar este accesorio? Háblale de él. El boca a boca ayuda a más jugadores a descubrir grandes accesorios."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• Márcalo como favorito en CurseForge: Abre el enlace de CurseForge de abajo, inicia sesión y haz clic en la estrella bajo el botón Download. Los favoritos ayudan a más jugadores a descubrir el accesorio."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• Dale una Star en GitHub: Abre el enlace de GitHub de abajo, inicia sesión y haz clic en Star arriba a la derecha. Las Stars ayudan al proyecto a optar a más herramientas gratuitas para desarrolladores."
L["OPTIONS_LEVEL_UP_THANKS"] = "¡Gracias por elegir Water Dispenser!"

L["OPTIONS_FEEDBACK"] = "Comentarios y soporte"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "Enlaces de comentarios y soporte"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "Para copiar un enlace, haz clic en su casilla y pulsa Ctrl+A y Ctrl+C."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "Versión %s"

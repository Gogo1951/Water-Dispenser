local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "ptBR")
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
L["LOADING_ITEM"] = "Carregando ID: %d"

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
	"Versão %s. As configurações (incluindo a opção de desativar esta mensagem) ficam em Opções > AddOns > Water Dispenser. Está gostando deste add-on? Conte a um amigo, favorite-o no CurseForge ou dê uma Star no GitHub. (="
L["CHAT_NO_TRADE"] = "Nenhuma janela de troca ativa."
L["CHAT_COMBAT_BLOCKED"] = "O WoW bloqueia trocas automatizadas durante o combate."
L["CHAT_OPTIONS_IN_COMBAT"] = "Por precaução, a interface de opções não pode ser aberta durante o combate."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s não adicionado. %s já recebeu %d de você. As contagens recomeçam quando você sai do jogo ou recarrega."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s não adicionado. O jogo não quis separar %d de uma pilha. Defina a quantidade como uma pilha completa (%d) para entregá-lo."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"Nenhum item está configurado para distribuição enquanto você joga de %s. Abra Opções > AddOns > Water Dispenser > Itens Distribuídos para ativar itens para esta classe."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = 'Macro de anúncio "- Dispenser" deletada.'
L["CHAT_MACRO_FULL"] =
	"Não foi possível criar a macro de anúncio. Todos os espaços de macro do personagem estão em uso."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "Abra troca"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "Entregue nas Trocas"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "Para Dar"
L["TOOLTIP_RESERVE"] = "Reserva"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "Limpar Janela de Troca"
L["BUTTON_FILL"] = "Preencher Janela de Troca"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "Adicionado %s."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "Faltam %d %s. Não há o suficiente nas suas bolsas."
L["TRADE_STATUS_SHORT_RESERVE"] = "Faltam %d %s. Sua reserva guarda o resto."
L["TRADE_STATUS_DISPENSE_OFF"] =
	"Distribuir está desligado. Preencher Janela de Troca ainda adiciona suas quantidades de sempre."
L["TRADE_STATUS_OFF_STRANGERS"] =
	"Distribuir está desligado para desconhecidos. Preencher Janela de Troca ainda adiciona suas quantidades de sempre."
L["TRADE_STATUS_OFF_PARTY"] =
	"Distribuir está desligado para membros do grupo. Preencher Janela de Troca ainda adiciona suas quantidades de sempre."
L["TRADE_STATUS_OFF_RAID"] =
	"Distribuir está desligado para membros da raide. Preencher Janela de Troca ainda adiciona suas quantidades de sempre."
L["TRADE_STATUS_MASTER_LOOT"] =
	"Retido enquanto você é o mestre saqueador. Preencher Janela de Troca ainda adiciona suas quantidades de sempre."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "Definido como 0 para %s, então nada de %s é entregue."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s só é entregue em instâncias."
L["TRADE_STATUS_GUILD_ONLY"] = "%s só vai para a sua guilda."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s não pode usar %s até o nível %d."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s tem nível baixo demais para %s."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s já atingiu o seu máximo por jogador de %s."
L["TRADE_STATUS_NONE_HELD"] = "Você não tem %s para dar."
L["TRADE_STATUS_CLEARED"] = "Limpo."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "Coluna %s, linha %s."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"%s adicionou um item, então seus itens foram retirados. Preencher Janela de Troca os coloca de volta."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "Cria %s, o melhor que %s (nível %d) pode usar."
L["TRADE_CONJURE_MAKES_LOWEST"] = "Cria %s, o grau mais baixo que você conhece."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "Ligado"
L["MENU_OFF"] = "Desligado"
L["MENU_TOGGLE"] = "Alternar"
L["MENU_OPTIONS"] = "Opções do Water Dispenser"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "Mais %d"
L["MENU_MORE_FEATURES"] = "Mais Recursos"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d ligados"
L["MENU_FEATURE_COUNT_OFF"] = "%d desligados"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "Macro de Anúncio"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = '"Abra troca" nas Dicas de Jogador'
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "Dicas de Itens da Bolsa"
L["FEATURE_TRADE_WINDOW_PANEL"] = "Painel da Janela de Troca"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "Ativar Painel da Janela de Troca"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"Mostra ao lado da janela de troca uma janela com botões para limpar ou preencher a troca, os botões de conjuração e o que a troca contém. Desativado, a troca continua sendo preenchida automaticamente."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "Relatório de Distribuição"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"Distribuição de consumíveis sem esforço para magos e bruxos. Preenche automaticamente as janelas de troca com água, comida e pedras de vida conjuradas, no grau e na quantidade certos para cada jogador. Adicione qualquer item, de Areia de Ampulheta a poções, e abasteça uma raide inteira em segundos."

L["OPTIONS_WELCOME_MESSAGE"] = "Ativar Mensagem de Boas-vindas"
L["OPTIONS_WELCOME_MESSAGE_DESC"] =
	"Mostra uma saudação de uma linha na sua janela de chat quando o Water Dispenser é carregado."
L["OPTIONS_MINIMAP"] = "Ativar Botão do Minimapa"
L["OPTIONS_MINIMAP_DESC"] = "Mostra o botão do minimapa do Water Dispenser."
L["OPTIONS_RESET"] = "Redefinir"

L["OPTIONS_FEATURES_HEADER"] = "Recursos"

L["OPTIONS_COMMANDS_HEADER"] = "/Comandos"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "Abre a interface de opções deste add-on."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "Distribuir"
L["OPTIONS_DISPENSE_MASTER"] = "Ativar Distribuição"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] =
	"Preenche automaticamente a janela de troca quando uma troca é aberta, com base nas suas configurações."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "Quem recebe o quê e como isso chega às bolsas."
L["OPTIONS_DISPENSE_SOLO"] = "Ativar para Desconhecidos"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"Preenche a janela de troca automaticamente ao negociar com alguém que não está no seu grupo nem na sua raide."
L["OPTIONS_DISPENSE_GROUP"] = "Ativar para Grupo"
L["OPTIONS_DISPENSE_GROUP_DESC"] = "Preenche a janela de troca automaticamente ao negociar com um membro do grupo."
L["OPTIONS_DISPENSE_RAID"] = "Ativar para Raide"
L["OPTIONS_DISPENSE_RAID_DESC"] = "Preenche a janela de troca automaticamente ao negociar com um membro da raide."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "Juntar Pilhas Parciais Depois de uma Troca"
L["OPTIONS_RESTACK_DESC"] =
	"Água e comida conjuradas caem em um novo espaço da bolsa a cada conjuração e o jogo nunca as junta de volta, então o Water Dispenser as junta uma vez, logo depois que uma janela de troca é fechada. Ele nunca as junta em nenhum outro momento, nem em combate, nem enquanto você segura algo no cursor."
L["OPTIONS_HOLD_MASTER_LOOT"] = "Reter Enquanto Você For o Mestre Saqueador"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"Deixa a janela de troca vazia enquanto você é o mestre saqueador em uma instância, já que essas trocas servem para distribuir o saque. Preencher Janela de Troca ainda adiciona suas quantidades de sempre."
L["OPTIONS_CONJURE_BUTTONS"] = "Mostrar Botões de Conjuração ao Lado das Trocas"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"Adiciona botões abaixo de Preencher Janela de Troca que conjuram água, comida ou uma pedra de vida que seu parceiro de troca pode usar no nível dele. O que você cria vai direto para a troca aberta."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "Oferecer Cofres aos Ladinos"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	'Coloca um cofre trancado das suas bolsas no espaço "Não será negociado" quando você negocia com um ladino, para que ele possa arrombá-lo durante a troca. Ele nunca sai das suas bolsas.'
L["OPTIONS_MISSING_STACK_WARNINGS"] = "Ativar Notificações Quando Faltar Estoque"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"Mostra um aviso na sua janela de chat quando suas bolsas não têm o suficiente de um item que você configurou para dar a quantidade definida."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "Exemplo"

L["OPTIONS_COMBAT_HEADER"] = "Combate"
L["OPTIONS_COMBAT_DESC"] = "O WoW impede que add-ons movam itens para uma troca durante o combate."
L["OPTIONS_COMBAT_NOTIFY"] = "Ativar Notificações Quando a Distribuição Estiver Bloqueada"
L["OPTIONS_COMBAT_NOTIFY_DESC"] =
	"Mostra um aviso na sua janela de chat quando o combate impede que uma troca seja preenchida."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "Dicas de Inventário"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Mostra nas dicas de jogador o que os membros do grupo que usam o Water Dispenser configuraram para doar, e marca nas suas próprias bolsas os itens que você doa."
L["OPTIONS_SHOW_INVENTORY"] = 'Ativar "Abra troca" nas Dicas de Jogador'
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"Adiciona um bloco do Water Dispenser às dicas de jogador listando o que eles configuraram para doar e quantos têm para doar. O seu sempre aparece, esteja você em grupo ou não."
L["OPTIONS_BAG_TOOLTIPS"] = "Ativar Dicas de Itens da Bolsa"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"Adiciona uma linha do Water Dispenser à dica de um item da bolsa quando esse item está configurado para ser doado, para você saber de relance o que o add-on vai entregar."
L["OPTIONS_SHARE_INVENTORY"] = "Compartilhar Meu Inventário"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"Informa ao seu grupo ou raide o que você tem para doar, para que apareça quando passarem o mouse sobre você. Nunca publica no chat nem chega a ninguém fora do seu grupo. Desligado, você continua vendo o dos outros."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "Comida Conjurada"

L["TAB_DISPENSED_ITEMS"] = "Itens Distribuídos"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] =
	"%s está desligado, então estas configurações não estão sendo usadas. A chave dele fica na página %s."
L["OPTIONS_ITEMS_DESC"] =
	"Defina quantos de cada item distribuir. As quantidades são contadas em itens individuais, então 20 águas significam 20 águas, e 1 poção significa 1 poção. Uma pilha é dividida até a quantidade exata se for preciso."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"Nenhum item configurado ainda. Selecione Adicionar Item na lista para inserir qualquer item negociável das suas bolsas."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] = "Não é entregue enquanto você joga de %s. Marque %s em %s."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"Nada sai ainda. Todas as quantidades estão em 0. Digite um número em %s para começar."

L["OPTIONS_ITEM_AMOUNTS"] = "Quantidades"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"Escolha quantos cada classe recebe ao negociar com ela, conforme seja um desconhecido, esteja no seu grupo, na sua raide ou num campo de batalha. Zero significa que nunca receberá este item."
L["OPTIONS_ITEM_EVERYONE"] = "Todos"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Define esta quantidade para todas as classes de uma vez quando você pressiona Enter ou clica no sinal de visto, e fica em branco quando as classes abaixo não coincidem."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "Isso é mais do que você pode dar deste item. O máximo é %d."
L["OPTIONS_ITEM_COUNT_INVALID"] = "Digite um número de itens."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "Quando Entregar"
L["OPTIONS_ITEM_WHO"] = "Quem Recebe"
L["OPTIONS_ITEM_SHOWN"] = "Dica e Macro"
L["OPTIONS_ITEM_DISTRIBUTE"] = "Entregar"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"Define onde este item é entregue. Em Instância abrange masmorras, raides, campos de batalha e arenas. Em qualquer outro lugar, o item nunca é trocado, anunciado nem mostrado na sua dica."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "Sempre"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "Em Instância"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "Somente Guilda"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] = "Ignora este item quando o seu parceiro de troca não está na sua guilda."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "Só dá este item a membros de <%s>."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] = "Você não está em nenhuma guilda, então isto não dá o item a ninguém."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "Considerar o Nível Exigido pelo Item"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] =
	"Ignora este item quando o seu parceiro de troca está abaixo do nível exigido pelo item."
L["OPTIONS_ITEM_RESERVE"] = "Ativar Reserva"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"Mantém pelo menos esta quantidade nas suas bolsas. Só o que passar desse número é distribuído, mostrado na sua dica de jogador ou listado na macro de anúncio."
L["OPTIONS_ITEM_PLAYER_CAP"] = "Ativar Máximo por Jogador"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"Para de dar este item a alguém quando essa pessoa já recebeu esta quantidade de você. As contagens recomeçam quando você sai do jogo, recarrega ou altera as quantidades deste item."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "Incluir Quantidade na Dica de Jogador e na Macro de Anúncio"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"Desativado nomeia o item sem número ao lado, o que fica melhor para algo de que você só carrega um, como uma pedra de vida."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "Apenas Distribuir ao Jogar com Estas Classes"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"Preenche as trocas, lista este item na macro de anúncio e o mostra na sua dica de jogador somente quando a classe do seu personagem estiver selecionada abaixo."
L["OPTIONS_ITEM_REMOVE"] = "Remover Item"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "Remover este item dos seus itens distribuídos?"

L["OPTIONS_SCOPE_SOLO"] = "Desconhecidos"
L["OPTIONS_SCOPE_GROUP"] = "Grupo"
L["OPTIONS_SCOPE_RAID"] = "Raide"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "Campo de batalha"

L["OPTIONS_ADD_ITEM"] = "Adicionar Item"
L["OPTIONS_ADD_DESC"] =
	"Selecione qualquer item negociável das suas bolsas para adicionar aos seus itens distribuídos. Itens que você já configurou ou vinculados à alma não aparecerão."
L["OPTIONS_ADD_SELECT"] = "Itens Disponíveis"
L["OPTIONS_ADD_BUTTON"] = "Adicionar aos Itens Distribuídos"
L["OPTIONS_ADD_EMPTY"] = "Nenhum item negociável encontrado nas suas bolsas."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "Anúncios"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"O Water Dispenser pode criar uma macro que anuncia o que você ainda tem para distribuir. A macro escolhe o canal automaticamente (Dizer sem grupo, Grupo em um grupo, Raide em uma raide, Instância em um grupo de masmorra ou campo de batalha) e usa as quantidades mais recentes direto das suas bolsas."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "Ativar Macro de Anúncio"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'Mantém uma macro específica do personagem chamada "- Dispenser" sempre atualizada com os seus itens distribuídos atuais, e exclui a macro quando você desativa isto.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"Nada a anunciar. Configure itens, reabasteça as bolsas ou baixe uma reserva em Ativar Reserva."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"Nada a anunciar enquanto Ativar Distribuição estiver desligado. Ligue em Water Dispenser > Distribuir."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "Enviar Mensagens Em"
L["SEND_MESSAGES_IN_DESC"] =
	"Define o idioma em que a macro de anúncio é escrita. Escolher outro idioma coloca a frase final padrão dele, a menos que você tenha escrito a sua."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "Frase Final"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"Define o que o anúncio diz depois da lista do que você está distribuindo. Deixe vazio e a lista termina a linha."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "Longo demais, então a frase final padrão é enviada no lugar."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "Redefine a frase final para o texto padrão."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "e"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Ajude o Water Dispenser a Subir de Nível"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"Este add-on foi criado por jogadores que amam este jogo e querem deixá-lo o mais divertido possível para todos. Nunca vamos pedir doações. A verdadeira satisfação é saber que o nosso trabalho deixa o jogo um pouco melhor para você. Se for o caso, adoraríamos saber!"
L["OPTIONS_LEVEL_UP_WAYS"] = "Aqui estão algumas formas de nos ajudar a alcançar mais jogadores."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• Compartilhe sua Opinião: Encontrou um bug ou tem uma ideia? Conte para nós no Discord. Sua opinião nos ajuda a melhorar o add-on, e pull requests são sempre bem-vindos."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• Conte a um Amigo: Conhece alguém que pode gostar deste add-on? Conte para essa pessoa. O boca a boca ajuda mais jogadores a descobrir ótimos add-ons."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• Favorite no CurseForge: Abra o link do CurseForge abaixo, entre na sua conta e clique na estrela abaixo do botão Download. Os favoritos ajudam mais jogadores a descobrir o add-on."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• Dê uma Star no GitHub: Abra o link do GitHub abaixo, entre na sua conta e clique em Star no canto superior direito. As Stars ajudam o projeto a se qualificar para mais ferramentas gratuitas de desenvolvimento."
L["OPTIONS_LEVEL_UP_THANKS"] = "Obrigado por escolher o Water Dispenser!"

L["OPTIONS_FEEDBACK"] = "Comentários e Suporte"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "Links de Comentários e Suporte"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "Para copiar um link, clique na caixa dele e pressione Ctrl+A e Ctrl+C."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "Versão %s"

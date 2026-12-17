local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "zhTW")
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
L["LOADING_ITEM"] = "正在載入 ID：%d"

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
	"版本 %s。設定（包含關閉此訊息的選項）位於 選項 > 插件 > Water Dispenser。喜歡這個插件嗎？告訴你的朋友，在 CurseForge 上收藏它，或在 GitHub 上給它按 Star。(="
L["CHAT_NO_TRADE"] = "沒有已開啟的交易視窗。"
L["CHAT_COMBAT_BLOCKED"] = "魔獸世界會在戰鬥中阻止自動交易。"
L["CHAT_OPTIONS_IN_COMBAT"] = "基於安全考量，戰鬥中無法開啟選項介面。"
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s 未加入。%s 已從你這裡獲得 %d 個。登出或重新載入介面後計數會重新開始。"
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s 未加入。遊戲無法從一疊中拆出 %d 個。請將數量設為一整疊（%d）以交出該物品。"
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"當你使用 %s 遊玩時，沒有設定任何要分發的物品。請打開 選項 > 插件 > Water Dispenser > 分發物品 啟用適用於此職業的物品。"
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = '喊話巨集 "- Dispenser" 已刪除。'
L["CHAT_MACRO_FULL"] = "無法建立喊話巨集。角色專屬巨集數量已達上限。"

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "點我交易"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "會在交易中送出"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "可送出"
L["TOOLTIP_RESERVE"] = "保留數量"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "清空交易視窗"
L["BUTTON_FILL"] = "填充交易視窗"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "已加入 %s。"
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "缺少 %d 個 %s。背包中數量不足。"
L["TRADE_STATUS_SHORT_RESERVE"] = "缺少 %d 個 %s。其餘部分由保留數量保留。"
L["TRADE_STATUS_DISPENSE_OFF"] = "分發已關閉。填充交易視窗仍會加入你平常的數量。"
L["TRADE_STATUS_OFF_STRANGERS"] = "對陌生人的分發已關閉。填充交易視窗仍會加入你平常的數量。"
L["TRADE_STATUS_OFF_PARTY"] = "對隊伍成員的分發已關閉。填充交易視窗仍會加入你平常的數量。"
L["TRADE_STATUS_OFF_RAID"] = "對團隊成員的分發已關閉。填充交易視窗仍會加入你平常的數量。"
L["TRADE_STATUS_MASTER_LOOT"] =
	"你負責分配戰利品時暫不填充。填充交易視窗仍會加入你平常的數量。"
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "對 %s 設為 0，因此不會送出 %s。"
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s 只在副本中分發。"
L["TRADE_STATUS_GUILD_ONLY"] = "%s 只給你的公會成員。"
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s 無法使用你的 %s，需達到 %d 級。"
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s 的等級太低，無法使用 %s。"
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s 已拿滿你給每位玩家的 %s 上限。"
L["TRADE_STATUS_NONE_HELD"] = "你沒有可送出的 %s。"
L["TRADE_STATUS_CLEARED"] = "已清空。"
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "%s 欄，%s 列。"
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"%s 放入了一件物品，因此你的物品已被移出。點擊填充交易視窗可重新放入。"
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "製造 %s，%s（%d 級）能使用的最高等級。"
L["TRADE_CONJURE_MAKES_LOWEST"] = "製造 %s，你已知的最低等級。"

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "開啟"
L["MENU_OFF"] = "關閉"
L["MENU_TOGGLE"] = "切換"
L["MENU_OPTIONS"] = "Water Dispenser 選項"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "還有 %d 件"
L["MENU_MORE_FEATURES"] = "更多功能"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d 項開啟"
L["MENU_FEATURE_COUNT_OFF"] = "%d 項關閉"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "喊話巨集"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = '玩家提示中的"點我交易"'
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "背包物品提示"
L["FEATURE_TRADE_WINDOW_PANEL"] = "交易視窗面板"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "啟用交易視窗面板"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"在交易視窗旁顯示一個視窗，包含清空或填充交易的按鈕、製造按鈕以及交易中的物品。關閉後，交易仍會自動填充。"
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "分發報告"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"為法師和術士輕鬆分發消耗品。自動用製造的水、食物和治療石填充交易視窗，為每位玩家提供合適的等級和數量。加入任何物品，從沙漏之沙到藥水，幾秒鐘就能分發一整個團隊的份量。"

L["OPTIONS_WELCOME_MESSAGE"] = "啟用歡迎訊息"
L["OPTIONS_WELCOME_MESSAGE_DESC"] = "當 Water Dispenser 載入時，在聊天框輸出一行問候語。"
L["OPTIONS_MINIMAP"] = "啟用小地圖按鈕"
L["OPTIONS_MINIMAP_DESC"] = "顯示 Water Dispenser 小地圖按鈕。"
L["OPTIONS_RESET"] = "重設"

L["OPTIONS_FEATURES_HEADER"] = "功能"

L["OPTIONS_COMMANDS_HEADER"] = "/指令"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "開啟本插件的選項介面。"

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "分發"
L["OPTIONS_DISPENSE_MASTER"] = "啟用分發"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] = "開啟交易時根據你的設定自動填充交易視窗。"
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "誰得到什麼，以及物品如何進入他們的背包。"
L["OPTIONS_DISPENSE_SOLO"] = "對陌生人啟用"
L["OPTIONS_DISPENSE_SOLO_DESC"] = "當與不在隊伍或團隊中的玩家交易時，自動填充交易視窗。"
L["OPTIONS_DISPENSE_GROUP"] = "對隊伍啟用"
L["OPTIONS_DISPENSE_GROUP_DESC"] = "當與隊伍成員交易時，自動填充交易視窗。"
L["OPTIONS_DISPENSE_RAID"] = "對團隊啟用"
L["OPTIONS_DISPENSE_RAID_DESC"] = "當與團隊成員交易時，自動填充交易視窗。"
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "交易結束後合併零散堆疊"
L["OPTIONS_RESTACK_DESC"] =
	"製造的水和食物每次施放都會落在新的背包格中，遊戲從不會把它們合回去，因此 Water Dispenser 會在交易視窗關閉後立即合併一次。在其他任何時候、戰鬥中或你的游標上拿著東西時，它都絕不會合併。"
L["OPTIONS_HOLD_MASTER_LOOT"] = "負責分配戰利品時暫不填充"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"當你在副本中負責分配戰利品時，交易視窗保持空白，因為這些交易是用來分發戰利品的。填充交易視窗仍會加入你平常的數量。"
L["OPTIONS_CONJURE_BUTTONS"] = "在交易旁顯示製造按鈕"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"在填充交易視窗下方加入按鈕，用於製造你的交易對象在其等級可以使用的水、食物或治療石。製造出的物品會直接放入目前的交易。"
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "向盜賊提供保險箱"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	'與盜賊交易時，將背包中一個上鎖的保險箱放入"不會被交易"欄位，讓對方在交易中開鎖。它永遠不會離開你的背包。'
L["OPTIONS_MISSING_STACK_WARNINGS"] = "庫存不足時啟用通知"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"當背包中你設定好的物品不足以給出設定的數量時，在聊天框中輸出提示。"

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "範例"

L["OPTIONS_COMBAT_HEADER"] = "戰鬥"
L["OPTIONS_COMBAT_DESC"] = "魔獸世界禁止插件在戰鬥中將物品放入交易視窗。"
L["OPTIONS_COMBAT_NOTIFY"] = "分發被阻止時啟用提示"
L["OPTIONS_COMBAT_NOTIFY_DESC"] = "當戰鬥導致交易無法填充時，在聊天框中輸出提示。"

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "庫存提示"
L["OPTIONS_TOOLTIPS_DESC"] =
	"在玩家提示資訊中顯示使用 Water Dispenser 的隊友設定為分發的內容，並在你自己的背包中標記你要分發的物品。"
L["OPTIONS_SHOW_INVENTORY"] = '啟用玩家提示中的"點我交易"'
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"在玩家提示資訊中加入一個 Water Dispenser 區塊，列出他們設定為分發的內容以及可以送出的數量。無論是否組隊，你自己的都會永遠顯示。"
L["OPTIONS_BAG_TOOLTIPS"] = "啟用背包物品提示"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"當背包中的某個物品被設定為分發時，在它的提示資訊中加入一行 Water Dispenser 說明，讓你一眼就能看出插件會送出什麼。"
L["OPTIONS_SHARE_INVENTORY"] = "分享我的庫存"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"告訴你的隊伍或團隊你有哪些可以送出的物品，讓他們將滑鼠游標停在你身上時可以看到。從不在聊天中發布，也不會傳給隊伍以外的任何人。關閉後你仍能看到他們的。"

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "魔法食物"

L["TAB_DISPENSED_ITEMS"] = "分發物品"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] = "%s 已關閉，因此這些設定不會生效。它的開關在 %s 頁面上。"
L["OPTIONS_ITEMS_DESC"] =
	"設定每種物品分發多少。數量按單個物品計算，所以 20 個水就是 20 個水，1 個藥水就是 1 個藥水。必要時會把一疊拆分到精確數量。"
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"尚未設定物品。請在清單中選擇新增物品，從背包中加入任何可交易的物品。"

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] = "使用 %s 遊玩時不會分發。請勾選 %s（位於 %s 下）。"
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"尚未分發任何物品。所有數量都是 0。在 %s 中輸入一個數字即可開始。"

L["OPTIONS_ITEM_AMOUNTS"] = "數量"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"按對方是陌生人、你的隊伍成員、團隊成員還是在戰場中，選擇每個職業各拿多少。填 0 表示他們永遠拿不到這個物品。"
L["OPTIONS_ITEM_EVERYONE"] = "所有人"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"按下 Enter 或點擊勾號即可一次為所有職業設定這個數量，當下方各職業的數值不一致時會顯示為空白。"
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "這超出了你能給出的該物品數量。最多為 %d。"
L["OPTIONS_ITEM_COUNT_INVALID"] = "請輸入物品數量。"
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "何時分發"
L["OPTIONS_ITEM_WHO"] = "誰能拿到"
L["OPTIONS_ITEM_SHOWN"] = "滑鼠提示與巨集"
L["OPTIONS_ITEM_DISTRIBUTE"] = "分發範圍"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"設定在哪裡分發此物品。副本中涵蓋地城、團隊副本、戰場和競技場。在其他任何地方，此物品都不會被交易、喊話或顯示在你的提示中。"
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "永遠"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "副本中"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "僅限公會成員"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] = "當你的交易對象不在你的公會中時，跳過該物品。"
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "此物品只給 <%s> 的成員。"
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] =
	"你沒有加入任何公會，所以這樣設定不會把該物品給任何人。"
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "考慮物品的等級需求"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] = "當你的交易對象未達到該物品的需求等級時，跳過該物品。"
L["OPTIONS_ITEM_RESERVE"] = "啟用保留數量"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"在背包中至少保留這麼多。只有超出這個數量的部分才會被分發、顯示在你的玩家提示中或列入喊話巨集。"
L["OPTIONS_ITEM_PLAYER_CAP"] = "啟用每位玩家上限"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"當某人已從你這裡獲得這麼多後，停止向其送出此物品。登出、重新載入介面或變更此物品的數量後，計數會重新開始。"
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "在玩家提示和喊話巨集中顯示數量"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"關閉後只顯示物品名稱而不帶數量，這對治療石這類你只會隨身帶一個的物品讀起來更自然。"
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "僅在使用這些職業時分發"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"僅當你的角色職業在下方被選取時，才填充交易、把此物品寫進喊話巨集，並顯示在你的玩家提示中。"
L["OPTIONS_ITEM_REMOVE"] = "移除物品"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "是否從你的分發物品中移除此物品？"

L["OPTIONS_SCOPE_SOLO"] = "陌生人"
L["OPTIONS_SCOPE_GROUP"] = "隊伍"
L["OPTIONS_SCOPE_RAID"] = "團隊"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "戰場"

L["OPTIONS_ADD_ITEM"] = "新增物品"
L["OPTIONS_ADD_DESC"] =
	"從背包中選擇任何可交易物品加入你的分發物品。已設定或已靈魂綁定的物品不會出現在這裡。"
L["OPTIONS_ADD_SELECT"] = "可用物品"
L["OPTIONS_ADD_BUTTON"] = "加入分發物品"
L["OPTIONS_ADD_EMPTY"] = "背包中沒有找到可交易的物品。"

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "喊話"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser 可以建立一個巨集，通報你還有什麼可以分發。該巨集會自動選擇頻道（未組隊時說話，隊伍中為隊伍，團隊中為團隊，副本或戰場隊伍中為副本），並直接使用背包中的最新數量。"
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "啟用喊話巨集"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'維護一個名為 "- Dispenser" 的角色專屬巨集，使其與你目前的分發物品保持同步，並在你關閉此選項時刪除該巨集。'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"沒有可喊話的內容。設定物品，補充背包，或在啟用保留數量中調低保留值。"
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"啟用分發處於關閉狀態時，沒有可喊話的內容。請在 Water Dispenser > 分發 中開啟。"

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "傳送訊息語言"
L["SEND_MESSAGES_IN_DESC"] =
	"設定喊話巨集使用的語言。選擇其他語言會換上該語言的預設結尾語，除非你已寫了自己的內容。"
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "結尾語"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"設定喊話在你要分發的物品列表之後說的話。留空則以列表結束。"
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "太長，因此會改為傳送預設結尾語。"
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "將結尾語重設為預設文字。"

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "和"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "幫助 Water Dispenser 升級"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"這個插件由熱愛這款遊戲、希望讓每個人都玩得盡可能開心的玩家打造。我們永遠不會請求捐款。真正的滿足感來自知道我們的努力讓你的遊戲體驗變得更好一點。如果真是如此，我們很樂意聽你說說！"
L["OPTIONS_LEVEL_UP_WAYS"] = "以下是幾種幫助我們接觸更多玩家的方式。"
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• 分享意見：發現了 bug 或有新點子？在 Discord 上告訴我們。你的意見能幫助我們改進插件，也隨時歡迎提交 pull request。"
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• 告訴朋友：認識可能會喜歡這個插件的人嗎？把它介紹給他們。口碑能幫助更多玩家發現優秀的插件。"
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• 在 CurseForge 上收藏：開啟下方的 CurseForge 連結，登入後點擊 Download 按鈕下方的星號。收藏能幫助更多玩家發現這個插件。"
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• 在 GitHub 上按 Star：開啟下方的 GitHub 連結，登入後點擊右上角的 Star。Star 能幫助專案獲得更多免費的開發者工具。"
L["OPTIONS_LEVEL_UP_THANKS"] = "感謝你選擇 Water Dispenser！"

L["OPTIONS_FEEDBACK"] = "意見與支援"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "意見與支援連結"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "要複製連結，請點擊它的輸入框，然後按 Ctrl+A 和 Ctrl+C。"
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "版本 %s"

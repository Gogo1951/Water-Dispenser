local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "koKR")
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
L["LOADING_ITEM"] = "불러오는 중: ID %d"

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
	"버전 %s. 설정(이 메시지를 끄는 옵션 포함)은 옵션 > 애드온 > Water Dispenser에 있습니다. 이 애드온이 마음에 드시나요? 친구에게 알려 주시거나, CurseForge에서 즐겨찾기에 추가하거나, GitHub에서 Star를 눌러 주세요. (="
L["CHAT_NO_TRADE"] = "활성화된 거래 창이 없습니다."
L["CHAT_COMBAT_BLOCKED"] = "WoW는 전투 중 자동 거래를 차단합니다."
L["CHAT_OPTIONS_IN_COMBAT"] = "안전을 위해 전투 중에는 설정 창을 열 수 없습니다."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s 추가 안 됨. %s님은 이미 당신에게서 %d개를 받았습니다. 로그아웃하거나 UI를 다시 불러오면 횟수가 초기화됩니다."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s 추가 안 됨. 게임이 묶음에서 %d개를 나누지 못했습니다. 건네주려면 수량을 한 묶음 전체(%d개)로 설정하세요."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"%s(으)로 플레이하는 동안 분배하도록 설정된 아이템이 없습니다. 옵션 > 애드온 > Water Dispenser > 분배 아이템을 열어 이 직업에 대한 아이템을 활성화하세요."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = '"- Dispenser" 알림 매크로가 삭제되었습니다.'
L["CHAT_MACRO_FULL"] =
	"알림 매크로를 만들 수 없습니다. 캐릭터 전용 매크로 슬롯이 모두 사용 중입니다."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "거래를 거세요"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "거래 시 나눠 줌"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "줄 수량"
L["TOOLTIP_RESERVE"] = "예비 수량"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "거래 창 비우기"
L["BUTTON_FILL"] = "거래 창 채우기"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "%s 추가됨."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "%d개 부족 (%s). 가방에 충분하지 않습니다."
L["TRADE_STATUS_SHORT_RESERVE"] = "%d개 부족 (%s). 나머지는 예비 수량으로 남겨 둡니다."
L["TRADE_STATUS_DISPENSE_OFF"] =
	"분배가 꺼져 있습니다. 거래 창 채우기는 여전히 평소 수량을 추가합니다."
L["TRADE_STATUS_OFF_STRANGERS"] =
	"모르는 사람에 대한 분배가 꺼져 있습니다. 거래 창 채우기는 여전히 평소 수량을 추가합니다."
L["TRADE_STATUS_OFF_PARTY"] =
	"파티원에 대한 분배가 꺼져 있습니다. 거래 창 채우기는 여전히 평소 수량을 추가합니다."
L["TRADE_STATUS_OFF_RAID"] =
	"공격대원에 대한 분배가 꺼져 있습니다. 거래 창 채우기는 여전히 평소 수량을 추가합니다."
L["TRADE_STATUS_MASTER_LOOT"] =
	"전리품 담당자인 동안 보류합니다. 거래 창 채우기는 여전히 평소 수량을 추가합니다."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "%s에 대해 0으로 설정되어 %s을(를) 주지 않습니다."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s은(는) 인스턴스에서만 나눠 줍니다."
L["TRADE_STATUS_GUILD_ONLY"] = "%s은(는) 길드원에게만 줍니다."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s님은 %s을(를) %d레벨부터 사용할 수 있습니다."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s님은 %s을(를) 받기에 레벨이 너무 낮습니다."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s님은 이미 %s의 플레이어당 최대량을 받았습니다."
L["TRADE_STATUS_NONE_HELD"] = "나눠 줄 %s이(가) 없습니다."
L["TRADE_STATUS_CLEARED"] = "비웠습니다."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "%s 열, %s 행."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] =
	"%s님이 아이템을 올려서 내 아이템이 다시 빠졌습니다. 거래 창 채우기를 누르면 다시 올립니다."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "%s을(를) 만듭니다. %s님(레벨 %d)이 사용할 수 있는 최상급입니다."
L["TRADE_CONJURE_MAKES_LOWEST"] = "%s을(를) 만듭니다. 알고 있는 가장 낮은 등급입니다."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "켜짐"
L["MENU_OFF"] = "꺼짐"
L["MENU_TOGGLE"] = "켜기/끄기"
L["MENU_OPTIONS"] = "Water Dispenser 설정"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "외 %d개"
L["MENU_MORE_FEATURES"] = "추가 기능"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d개 켜짐"
L["MENU_FEATURE_COUNT_OFF"] = "%d개 꺼짐"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "알림 매크로"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = "플레이어 툴팁의 '거래를 거세요'"
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "가방 아이템 툴팁"
L["FEATURE_TRADE_WINDOW_PANEL"] = "거래 창 패널"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "거래 창 패널 사용"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"거래 창 옆에 거래를 비우거나 채우는 버튼, 창조 버튼, 거래에 담긴 내용을 보여 주는 창을 표시합니다. 꺼도 거래는 계속 자동으로 채워집니다."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "분배 현황"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"마법사와 흑마법사를 위한 손쉬운 소모품 분배. 창조된 물, 음식, 생명석을 각 플레이어에게 맞는 등급과 수량으로 거래 창에 자동으로 채웁니다. 모래시계 모래부터 물약까지 어떤 아이템이든 추가해 공격대 전체에 필요한 양을 몇 초 만에 나눠 주세요."

L["OPTIONS_WELCOME_MESSAGE"] = "환영 메시지 사용"
L["OPTIONS_WELCOME_MESSAGE_DESC"] =
	"Water Dispenser를 불러올 때 대화창에 한 줄짜리 인사말을 출력합니다."
L["OPTIONS_MINIMAP"] = "미니맵 버튼 사용"
L["OPTIONS_MINIMAP_DESC"] = "Water Dispenser 미니맵 버튼을 표시합니다."
L["OPTIONS_RESET"] = "초기화"

L["OPTIONS_FEATURES_HEADER"] = "기능"

L["OPTIONS_COMMANDS_HEADER"] = "/명령어"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "이 애드온의 설정 창을 엽니다."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "분배"
L["OPTIONS_DISPENSE_MASTER"] = "분배 활성화"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] = "거래가 열리면 설정에 따라 거래 창을 자동으로 채웁니다."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "누가 무엇을 받는지, 그리고 가방에 어떻게 들어가는지."
L["OPTIONS_DISPENSE_SOLO"] = "모르는 사람에게 사용"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"파티나 공격대에 속하지 않은 사람과 거래할 때 거래 창을 자동으로 채웁니다."
L["OPTIONS_DISPENSE_GROUP"] = "파티에 사용"
L["OPTIONS_DISPENSE_GROUP_DESC"] = "파티원과 거래할 때 거래 창을 자동으로 채웁니다."
L["OPTIONS_DISPENSE_RAID"] = "공격대에 사용"
L["OPTIONS_DISPENSE_RAID_DESC"] = "공격대원과 거래할 때 거래 창을 자동으로 채웁니다."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "거래 후 남은 묶음 합치기"
L["OPTIONS_RESTACK_DESC"] =
	"창조된 물과 음식은 시전할 때마다 새 가방 칸에 들어가고 게임은 이를 다시 합쳐 주지 않으므로, Water Dispenser가 거래 창이 닫힌 직후 한 번 합쳐 줍니다. 그 외의 때나 전투 중, 커서에 무언가를 들고 있을 때는 절대 합치지 않습니다."
L["OPTIONS_HOLD_MASTER_LOOT"] = "전리품 담당자일 때 보류"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"인스턴스에서 전리품 담당자인 동안에는 거래 창을 비워 둡니다. 그런 거래는 전리품을 나눠 주기 위한 것이기 때문입니다. 거래 창 채우기는 여전히 평소 수량을 추가합니다."
L["OPTIONS_CONJURE_BUTTONS"] = "거래 옆에 창조 버튼 표시"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"거래 창 채우기 아래에 거래 상대가 자기 레벨에서 사용할 수 있는 물, 음식, 생명석을 창조하는 버튼을 추가합니다. 만든 것은 열린 거래에 바로 들어갑니다."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "도적에게 자물쇠 상자 제공"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	'도적과 거래할 때 가방에 있는 잠긴 자물쇠 상자를 "이 아이템은 거래되지 않음" 칸에 넣어, 거래 중에 도적이 자물쇠를 열 수 있게 합니다. 상자는 가방을 떠나지 않습니다.'
L["OPTIONS_MISSING_STACK_WARNINGS"] = "수량이 부족할 때 알림 사용"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"설정해 둔 아이템이 가방에 정한 수량만큼 없을 때 대화창에 알림을 출력합니다."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "예시"

L["OPTIONS_COMBAT_HEADER"] = "전투"
L["OPTIONS_COMBAT_DESC"] =
	"WoW는 전투 중 애드온이 거래 창으로 아이템을 옮기는 것을 차단합니다."
L["OPTIONS_COMBAT_NOTIFY"] = "분배가 차단되었을 때 알림 사용"
L["OPTIONS_COMBAT_NOTIFY_DESC"] =
	"전투 때문에 거래를 채우지 못하면 대화창에 알림을 출력합니다."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "보유 목록 툴팁"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Water Dispenser를 사용하는 파티원이 나눠 주도록 설정한 것을 플레이어 툴팁에 표시하고, 내 가방에서 내가 나눠 주는 아이템에 표시를 남깁니다."
L["OPTIONS_SHOW_INVENTORY"] = "플레이어 툴팁의 '거래를 거세요' 사용"
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"플레이어 툴팁에 Water Dispenser 항목을 추가해 그들이 나눠 주도록 설정한 것과 나눠 줄 수 있는 수량을 보여 줍니다. 본인의 목록은 파티 여부와 관계없이 항상 표시됩니다."
L["OPTIONS_BAG_TOOLTIPS"] = "가방 아이템 툴팁 사용"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"가방 속 아이템이 나눠 주도록 설정되어 있으면 그 아이템 툴팁에 Water Dispenser 줄을 추가해, 애드온이 무엇을 건네줄지 한눈에 알 수 있게 합니다."
L["OPTIONS_SHARE_INVENTORY"] = "내 보유 목록 공유"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"파티나 공격대에 내가 나눠 줄 수 있는 것을 알려, 그들이 나에게 마우스를 올리면 표시되게 합니다. 대화창에 글을 올리지 않으며 그룹 밖의 누구에게도 전달되지 않습니다. 꺼도 다른 사람의 목록은 계속 볼 수 있습니다."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "창조된 음식"

L["TAB_DISPENSED_ITEMS"] = "분배 아이템"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] =
	"%s이(가) 꺼져 있어 이 설정은 사용되지 않습니다. 스위치는 %s 페이지에 있습니다."
L["OPTIONS_ITEMS_DESC"] =
	"각 아이템을 얼마나 분배할지 정하세요. 수량은 묶음이 아니라 개수로 세므로 물 20개는 물 20개, 물약 1개는 물약 1개입니다. 필요하면 묶음을 정확한 수량만큼 쪼갭니다."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"아직 설정된 아이템이 없습니다. 목록에서 아이템 추가를 선택하여 가방에 있는 거래 가능한 아이템을 무엇이든 추가하세요."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] =
	"%s(으)로 플레이하는 동안에는 나눠 주지 않습니다. %s을(를) %s에서 선택하세요."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] =
	"아직 아무것도 나가지 않습니다. 모든 수량이 0입니다. 시작하려면 %s에 숫자를 입력하세요."

L["OPTIONS_ITEM_AMOUNTS"] = "수량"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"거래 상대가 모르는 사람인지, 파티원인지, 공격대원인지, 전장에 있는지에 따라 각 직업이 얼마나 받을지 정하세요. 0이면 이 아이템을 절대 주지 않습니다."
L["OPTIONS_ITEM_EVERYONE"] = "전체"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Enter를 누르거나 체크 표시를 클릭하면 이 수량을 모든 직업에 한 번에 적용하며, 아래 직업들의 값이 서로 다르면 빈칸으로 표시됩니다."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "이 아이템으로 줄 수 있는 양보다 많습니다. 최대 %d개입니다."
L["OPTIONS_ITEM_COUNT_INVALID"] = "아이템 개수를 입력하세요."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "분배 시점"
L["OPTIONS_ITEM_WHO"] = "받는 대상"
L["OPTIONS_ITEM_SHOWN"] = "툴팁 및 매크로"
L["OPTIONS_ITEM_DISTRIBUTE"] = "분배 범위"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"이 아이템을 나눠 줄 장소를 정합니다. 인스턴스에서만은 던전, 공격대, 전장, 투기장을 포함합니다. 그 외의 곳에서는 이 아이템을 거래하거나 알리거나 툴팁에 표시하지 않습니다."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "항상"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "인스턴스에서만"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "길드원에게만"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] = "거래 상대가 내 길드원이 아니면 이 아이템을 건너뜁니다."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "이 아이템을 <%s> 길드원에게만 줍니다."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] =
	"길드에 가입되어 있지 않아, 이 설정으로는 아무에게도 아이템이 나가지 않습니다."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "아이템의 요구 레벨 고려"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] =
	"거래 상대의 레벨이 아이템의 요구 레벨보다 낮으면 이 아이템을 건너뜁니다."
L["OPTIONS_ITEM_RESERVE"] = "예비 수량 사용"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"가방에 최소 이만큼은 남겨 둡니다. 그 수를 넘는 수량만 분배되고, 플레이어 툴팁에 표시되고, 알림 매크로에 나열됩니다."
L["OPTIONS_ITEM_PLAYER_CAP"] = "플레이어당 최대량 사용"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"누군가 나에게서 이만큼 받으면 그 사람에게 이 아이템을 더 이상 주지 않습니다. 로그아웃하거나, UI를 다시 불러오거나, 이 아이템의 수량을 바꾸면 횟수가 초기화됩니다."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "플레이어 툴팁과 알림 매크로에 수량 포함"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"끄면 아이템 옆에 수량 없이 이름만 표시되며, 생명석처럼 하나만 가지고 다니는 아이템은 그 편이 더 자연스럽습니다."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "특정 직업일 때만 분배"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"본인 캐릭터의 직업이 아래에서 선택되어 있을 때만 거래를 채우고, 알림 매크로에 넣고, 플레이어 툴팁에 표시합니다."
L["OPTIONS_ITEM_REMOVE"] = "아이템 제거"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "분배 아이템에서 이 아이템을 제거하시겠습니까?"

L["OPTIONS_SCOPE_SOLO"] = "모르는 사람"
L["OPTIONS_SCOPE_GROUP"] = "파티"
L["OPTIONS_SCOPE_RAID"] = "공격대"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "전장"

L["OPTIONS_ADD_ITEM"] = "아이템 추가"
L["OPTIONS_ADD_DESC"] =
	"분배 아이템에 추가할 거래 가능한 아이템을 가방에서 선택하세요. 이미 설정해 둔 아이템이나 귀속된 아이템은 표시되지 않습니다."
L["OPTIONS_ADD_SELECT"] = "사용 가능 아이템"
L["OPTIONS_ADD_BUTTON"] = "분배 아이템에 추가"
L["OPTIONS_ADD_EMPTY"] = "가방에서 거래 가능한 아이템을 찾을 수 없습니다."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "알림"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser는 나눠 줄 수 있는 물품을 알리는 매크로를 만들 수 있습니다. 매크로는 알맞은 채널을 자동으로 고르고(파티가 없으면 일반, 파티에서는 파티, 공격대에서는 공격대, 인스턴스 던전이나 전장 파티에서는 인스턴스) 가방의 최신 수량을 그대로 사용합니다."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "알림 매크로 사용"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'"- Dispenser"라는 캐릭터 전용 매크로를 현재 분배 아이템에 맞게 항상 최신화하며, 이 옵션을 끄면 매크로를 삭제합니다.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"알릴 내용이 없습니다. 아이템을 설정하거나, 가방을 채우거나, 예비 수량 사용에서 값을 낮추세요."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"분배 활성화가 꺼져 있는 동안에는 알릴 내용이 없습니다. Water Dispenser > 분배에서 켜세요."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "메시지 언어"
L["SEND_MESSAGES_IN_DESC"] =
	"알림 매크로를 작성할 언어를 설정합니다. 다른 언어를 고르면 직접 작성한 문구가 없는 한 그 언어의 기본 마무리 문구로 바뀝니다."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "마무리 문구"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"알림에서 나눠 줄 아이템 목록 뒤에 붙는 말을 설정합니다. 비워 두면 목록으로 줄이 끝납니다."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "너무 길어서 대신 기본 마무리 문구가 나갑니다."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "마무리 문구를 기본 문구로 초기화합니다."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "및"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Water Dispenser의 레벨 업을 도와주세요"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"이 애드온은 이 게임을 사랑하고 모두가 최대한 즐겁게 플레이하기를 바라는 플레이어들이 만들었습니다. 저희는 절대 후원을 요청하지 않습니다. 저희의 작업이 여러분의 게임을 조금 더 낫게 만든다는 것이 진정한 보람입니다. 그렇다면 꼭 이야기해 주세요!"
L["OPTIONS_LEVEL_UP_WAYS"] =
	"더 많은 플레이어에게 다가갈 수 있도록 도와주실 수 있는 몇 가지 방법입니다."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• 피드백 공유: 버그를 발견했거나 아이디어가 있으신가요? Discord에서 알려 주세요. 여러분의 피드백은 애드온을 개선하는 데 도움이 되며, 풀 리퀘스트는 언제나 환영합니다."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• 친구에게 알리기: 이 애드온을 좋아할 만한 사람을 알고 계신가요? 그분께 알려 주세요. 입소문은 더 많은 플레이어가 좋은 애드온을 발견하는 데 도움이 됩니다."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• CurseForge 즐겨찾기: 아래 CurseForge 링크를 열고 로그인한 다음 Download 버튼 아래의 별을 클릭하세요. 즐겨찾기는 더 많은 플레이어가 애드온을 발견하는 데 도움이 됩니다."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• GitHub Star: 아래 GitHub 링크를 열고 로그인한 다음 오른쪽 위의 Star를 클릭하세요. Star는 프로젝트가 더 많은 무료 개발 도구를 받을 자격을 얻는 데 도움이 됩니다."
L["OPTIONS_LEVEL_UP_THANKS"] = "Water Dispenser를 선택해 주셔서 감사합니다!"

L["OPTIONS_FEEDBACK"] = "피드백 및 지원"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "피드백 및 지원 링크"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "링크를 복사하려면 해당 상자를 클릭한 다음 Ctrl+A와 Ctrl+C를 누르세요."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "버전 %s"

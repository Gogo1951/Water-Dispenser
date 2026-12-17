local L = LibStub("AceLocale-3.0"):NewLocale("WaterDispenser", "enUS", true)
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
L["LOADING_ITEM"] = "Loading ID: %d"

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
	"Version %s. Settings (including the option to disable this message) are under Options > AddOns > Water Dispenser. Enjoying this add-on? Tell a friend, Favorite it on CurseForge, or Star it on GitHub. (="
L["CHAT_NO_TRADE"] = "No active trade window."
L["CHAT_COMBAT_BLOCKED"] = "WoW blocks automated trades during combat."
L["CHAT_OPTIONS_IN_COMBAT"] = "As a safety precaution, the Options Interface cannot be opened during combat."
--[[
	%s is the item's link, then the trade partner's name in their class color;
	%d is the Maximum per Player they have reached.
]]
L["CHAT_PLAYER_CAP_REACHED"] =
	"%s not added. %s has already had %d from you. Counts start over when you log out or reload."
-- %s is the item's link; the first %d is the amount that could not be split off, the second the item's full stack size.
L["CHAT_SPLIT_NEEDS_FULL_STACK"] =
	"%s not added. The game wouldn't split %d off a stack. Set the amount to a full stack (%d) to hand it over."
-- %s is the player's class name. "Dispensed Items" must match TAB_DISPENSED_ITEMS.
L["CHAT_NONE_ACTIVE_FOR_CLASS"] =
	"No items are set to dispense while you're playing a %s. Open Options > AddOns > Water Dispenser > Dispensed Items to enable items for this class."
-- "- Dispenser" is the macro's literal name and is never translated.
L["CHAT_MACRO_DELETED"] = 'Announcement macro "- Dispenser" deleted.'
L["CHAT_MACRO_FULL"] = "Could not create the announcement macro. All character macro slots are in use."

--------------------------------------------------------------------------------
-- Player Tooltips
--------------------------------------------------------------------------------

L["TOOLTIP_OPEN_TRADE"] = "Open Trade"
-- %s is the Improved Healthstone talent's name from the client, then the warlock's rank out of its maximum.
L["TOOLTIP_HEALTHSTONE_TALENT"] = "%s %d/%d"

--------------------------------------------------------------------------------
-- Bag Item Tooltips
--------------------------------------------------------------------------------

-- Heads the block on a carried bag item the player has set up to give away.
L["TOOLTIP_WILL_DISPENSE"] = "Given Out in Trades"
-- The rows under it: how many of the item can still go out, and how many the reserve keeps.
L["TOOLTIP_TO_GIVE"] = "To Give"
L["TOOLTIP_RESERVE"] = "Reserve"

--------------------------------------------------------------------------------
-- Trade Side Panel
--------------------------------------------------------------------------------

L["BUTTON_CLEAR"] = "Clear Trade Window"
L["BUTTON_FILL"] = "Fill Trade Window"

--[[
	The status line under the trade panel's buttons. "Fill Trade Window" must
	match BUTTON_FILL, and "Dispense" must match TAB_DISPENSE. ADDED's %s is the
	window's contents, each FORMAT_ITEM_COUNT, joined like the announcement's list.
	In the rest, %s is an item or collection name unless noted.
]]
L["TRADE_STATUS_ADDED"] = "Added %s."
-- %d is how many short; %s is the item's name, or its link in the run-short chat print.
L["TRADE_STATUS_SHORT"] = "Short %d %s. Not enough in your bags."
L["TRADE_STATUS_SHORT_RESERVE"] = "Short %d %s. Your reserve keeps the rest."
L["TRADE_STATUS_DISPENSE_OFF"] = "Dispense is off. Fill Trade Window still adds your usual amounts."
L["TRADE_STATUS_OFF_STRANGERS"] = "Dispense is off for strangers. Fill Trade Window still adds your usual amounts."
L["TRADE_STATUS_OFF_PARTY"] = "Dispense is off for party members. Fill Trade Window still adds your usual amounts."
L["TRADE_STATUS_OFF_RAID"] = "Dispense is off for raid members. Fill Trade Window still adds your usual amounts."
L["TRADE_STATUS_MASTER_LOOT"] = "Held back while you're master looter. Fill Trade Window still adds your usual amounts."
-- The first %s is the partner's class name.
L["TRADE_STATUS_ZERO"] = "Set to 0 for %s, so no %s goes out."
L["TRADE_STATUS_INSTANCE_ONLY"] = "%s is only handed out in instances."
L["TRADE_STATUS_GUILD_ONLY"] = "%s only goes to your guild."
-- The partner's name, then the rank they can't use yet and its level.
L["TRADE_STATUS_LEVEL"] = "%s can't use your %s until level %d."
-- The partner's name first.
L["TRADE_STATUS_TOO_LOW"] = "%s is too low level for %s."
-- The partner's name first.
L["TRADE_STATUS_CAPPED"] = "%s has had all the %s you give one player."
L["TRADE_STATUS_NONE_HELD"] = "You have no %s to give."
L["TRADE_STATUS_CLEARED"] = "Cleared."
--[[
	The gray line under the status while the window holds items, pointing at the
	cell of the item's amounts table the fill used. The first %s is the column's
	heading (the same words as OPTIONS_SCOPE_SOLO, OPTIONS_SCOPE_GROUP,
	OPTIONS_SCOPE_RAID or OPTIONS_SCOPE_BATTLEGROUND); the second is the trade
	partner's class name, the row.
]]
L["TRADE_STATUS_AMOUNTS"] = "%s column, %s row."
-- %s is the trade partner's name. "Fill Trade Window" must match BUTTON_FILL.
L["TRADE_STATUS_PARTNER_ADDED"] = "%s added an item, so your items came back out. Fill Trade Window puts them back."
--[[
	A conjure button's tooltip, under the spell's name. MAKES: the item it makes,
	then the trade partner's name and level. LOWEST, when no rank fits the partner:
	the item only.
]]
L["TRADE_CONJURE_MAKES"] = "Makes %s, the best %s (level %d) can use."
L["TRADE_CONJURE_MAKES_LOWEST"] = "Makes %s, the lowest rank you know."

--------------------------------------------------------------------------------
-- Mini-map Menu
--------------------------------------------------------------------------------

--[[
	The Dispense block reuses TAB_DISPENSE for its title, OPTIONS_DISPENSE_MASTER_DESC
	for its description, and the Enable Dispense switch for its Toggle row's tooltip.
	The MENU_ keys are the words every Gogo add-on's menu shares.
]]
L["MENU_ON"] = "On"
L["MENU_OFF"] = "Off"
L["MENU_TOGGLE"] = "Toggle"
L["MENU_OPTIONS"] = "Water Dispenser Options"
-- %d is how many rows a long list leaves out.
L["MENU_MORE"] = "%d more"
L["MENU_MORE_FEATURES"] = "More Features"
-- The More Features row's count of its switches, Off first, then a bar, then On: "1 Off | 2 On".
L["MENU_FEATURE_COUNT_ON"] = "%d On"
L["MENU_FEATURE_COUNT_OFF"] = "%d Off"
--[[
	More Features rows, each a feature's name: its switch's caption without
	Enable. "Open Trade" names the header TOOLTIP_OPEN_TRADE puts in player
	tooltips.
]]
L["FEATURE_ANNOUNCEMENT_MACRO"] = "Announcement Macro"
L["FEATURE_OPEN_TRADE_TOOLTIPS"] = "Open Trade in Player Tooltips"
L["FEATURE_BAG_ITEM_TOOLTIPS"] = "Bag Item Tooltips"
-- The window beside the trade window; the maintainer's name for it. Its switch has no panel of its own, so its caption and tooltip live here.
L["FEATURE_TRADE_WINDOW_PANEL"] = "Trade Window Panel"
L["OPTIONS_TRADE_WINDOW_PANEL"] = "Enable Trade Window Panel"
L["OPTIONS_TRADE_WINDOW_PANEL_DESC"] =
	"Shows a window beside the trade window with buttons to clear or fill the trade, the conjure buttons, and what the trade holds. Trades still fill automatically with it off."
-- Heads the menu section listing what the player can give right now.
L["MINIMAP_DISPENSE_REPORT"] = "Dispense Report"

--------------------------------------------------------------------------------
-- Options — General
--------------------------------------------------------------------------------

L["OPTIONS_DESCRIPTION"] =
	"Effortless mage and warlock consumable distribution. Auto-fill trade windows with conjured water, food, and healthstones at the right rank and amount for each player. Add any item, from Hourglass Sand to potions, and distribute a raid's worth in seconds."

L["OPTIONS_WELCOME_MESSAGE"] = "Enable Welcome Message"
L["OPTIONS_WELCOME_MESSAGE_DESC"] = "Prints a one-line greeting in your chat frame when Water Dispenser loads."
L["OPTIONS_MINIMAP"] = "Enable Mini-map Button"
L["OPTIONS_MINIMAP_DESC"] = "Shows the Water Dispenser mini-map button."
L["OPTIONS_RESET"] = "Reset"

L["OPTIONS_FEATURES_HEADER"] = "Features"

L["OPTIONS_COMMANDS_HEADER"] = "/Commands"
L["OPTIONS_COMMAND"] = "/wd"
L["OPTIONS_COMMAND_DESCRIPTION"] = "Opens the Options Interface for this add-on."

--------------------------------------------------------------------------------
-- Options — Dispense
--------------------------------------------------------------------------------

-- Names the panel and the mini-map menu's Dispense block.
L["TAB_DISPENSE"] = "Dispense"
L["OPTIONS_DISPENSE_MASTER"] = "Enable Dispense"
-- Also the General panel's Features switch tooltip and the mini-map menu's Dispense description.
L["OPTIONS_DISPENSE_MASTER_DESC"] = "Automatically fills the trade window when a trade opens, based on your settings."
-- The Dispense panel's intro line.
L["OPTIONS_DISPENSE_DESCRIPTION"] = "Who gets what, and how it lands in their bags."
L["OPTIONS_DISPENSE_SOLO"] = "Enable for Strangers"
L["OPTIONS_DISPENSE_SOLO_DESC"] =
	"Fills the trade window automatically when trading with someone who is not in your party or raid."
L["OPTIONS_DISPENSE_GROUP"] = "Enable for Party"
L["OPTIONS_DISPENSE_GROUP_DESC"] = "Fills the trade window automatically when trading with a party member."
L["OPTIONS_DISPENSE_RAID"] = "Enable for Raid"
L["OPTIONS_DISPENSE_RAID_DESC"] = "Fills the trade window automatically when trading with a raid member."
-- The label says what it does; the tooltip only covers why it is needed and when it stands down.
L["OPTIONS_RESTACK"] = "Combine Partial Stacks After a Trade"
L["OPTIONS_RESTACK_DESC"] =
	"Conjured water and food land in a new bag slot every cast, and the game never puts them back together, so Water Dispenser merges them once, just after a trade window closes. It never merges at any other time, in combat, or while you're holding something on your cursor."
L["OPTIONS_HOLD_MASTER_LOOT"] = "Hold Back While You're Master Looter"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_HOLD_MASTER_LOOT_DESC"] =
	"Leaves the trade window empty while you're master looter in an instance, since those trades are for handing out loot. Fill Trade Window still adds your usual amounts."
L["OPTIONS_CONJURE_BUTTONS"] = "Show Conjure Buttons Beside Trades"
-- "Fill Trade Window" must match BUTTON_FILL.
L["OPTIONS_CONJURE_BUTTONS_DESC"] =
	"Adds buttons under Fill Trade Window that conjure water, food, or a healthstone your trade partner can use at their level. What you make goes straight into the open trade."
L["OPTIONS_LOCKBOX_FOR_ROGUES"] = "Offer Lockboxes to Rogues"
L["OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"] =
	"Puts a locked lockbox from your bags in the Will not be traded slot when you trade a rogue, so they can pick it during the trade. It never leaves your bags."
L["OPTIONS_MISSING_STACK_WARNINGS"] = "Enable Notifications When You Run Short"
L["OPTIONS_MISSING_STACK_WARNINGS_DESC"] =
	"Prints a note in your chat frame when your bags don't hold enough of an item you've set up to give the amount you set."

-- The silver label over the exact chat line a setting prints, on a line of its own, with no colon.
L["SAMPLE_EXAMPLE"] = "Example"

L["OPTIONS_COMBAT_HEADER"] = "Combat"
L["OPTIONS_COMBAT_DESC"] = "WoW blocks add-ons from moving items into a trade during combat."
L["OPTIONS_COMBAT_NOTIFY"] = "Enable Notifications When Dispensing Is Blocked"
L["OPTIONS_COMBAT_NOTIFY_DESC"] = "Prints a note in your chat frame when combat stops a trade from filling."

--------------------------------------------------------------------------------
-- Options — Inventory Tooltips
--------------------------------------------------------------------------------

L["TAB_INVENTORY_TOOLTIPS"] = "Inventory Tooltips"
L["OPTIONS_TOOLTIPS_DESC"] =
	"Shows on player tooltips what group members running Water Dispenser have set up to give out, and marks the items you give out in your own bags."
L["OPTIONS_SHOW_INVENTORY"] = "Enable Open Trade in Player Tooltips"
L["OPTIONS_SHOW_INVENTORY_DESC"] =
	"Adds a Water Dispenser block to player tooltips listing what they have set up to give out and how many they have to give. Your own always shows, whether you're grouped or not."
L["OPTIONS_BAG_TOOLTIPS"] = "Enable Bag Item Tooltips"
L["OPTIONS_BAG_TOOLTIPS_DESC"] =
	"Adds a Water Dispenser line to a bag item's tooltip when that item is set to be given out, so you can tell at a glance what the add-on will hand over."
L["OPTIONS_SHARE_INVENTORY"] = "Share My Inventory"
L["OPTIONS_SHARE_INVENTORY_DESC"] =
	"Tells your party or raid what you have to give away, so it shows when they hover you. Never posts to chat or reaches anyone outside your group. Turning it off still lets you see theirs."

--------------------------------------------------------------------------------
-- Options — Dispensed Items
--------------------------------------------------------------------------------

-- The Dispensed Items entry for every rank of a mage's conjured food; the game has no item by this name.
L["COLLECTION_NAME_MAGE_FOOD"] = "Conjured Food"

L["TAB_DISPENSED_ITEMS"] = "Dispensed Items"
-- Both %s are TAB_DISPENSE; the first is drawn gold.
L["OPTIONS_ITEMS_DISPENSE_OFF"] = "%s is off, so these settings aren't being used. Its switch is on the %s page."
L["OPTIONS_ITEMS_DESC"] =
	"Set how many of each item to dispense. Amounts are counted in individual items, so 20 water means 20 water, and 1 potion means 1 potion. A stack is split down to the exact amount if it has to be."
-- "Add an Item" must match OPTIONS_ADD_ITEM.
L["OPTIONS_ITEMS_EMPTY"] =
	"No items set up yet. Select Add an Item in the list to add anything tradable from your bags."

--[[
	The silver line opening an item's page while nothing of it would go out. In
	OTHER_CLASS, %s is the player's class twice, then OPTIONS_ITEM_PLAYER_CLASSES;
	in ALL_ZERO, %s is OPTIONS_ITEM_EVERYONE.
]]
L["OPTIONS_ITEM_STATUS_OTHER_CLASS"] = "Not handed out while you're playing a %s. Check %s under %s."
L["OPTIONS_ITEM_STATUS_ALL_ZERO"] = "Nothing goes out yet. Every amount is 0. Type a number into %s to start."

L["OPTIONS_ITEM_AMOUNTS"] = "Amounts"
L["OPTIONS_ITEM_AMOUNTS_DESC"] =
	"Pick how many each class gets when you trade them, depending on whether they're a stranger, in your party, in your raid, or in a battleground. Zero means they never get this item."
L["OPTIONS_ITEM_EVERYONE"] = "Everyone"
-- The check mark is the small save button that shows inside the box while you type.
L["OPTIONS_ITEM_EVERYONE_DESC"] =
	"Sets this amount for every class at once when you press Enter or click the check mark, and shows blank when the classes below don't all agree."
-- %d is the highest amount this item accepts, which is 1 for anything unique.
L["OPTIONS_ITEM_COUNT_TOO_HIGH"] = "That's more than you can give of this item. The most is %d."
L["OPTIONS_ITEM_COUNT_INVALID"] = "Enter a number of items."
-- The three section headers under an item's amounts.
L["OPTIONS_ITEM_WHEN"] = "When to Dispense"
L["OPTIONS_ITEM_WHO"] = "Who Gets It"
L["OPTIONS_ITEM_SHOWN"] = "Tooltip & Macro"
L["OPTIONS_ITEM_DISTRIBUTE"] = "Distribute"
-- "In Instance" must match OPTIONS_ITEM_DISTRIBUTE_INSTANCE.
L["OPTIONS_ITEM_DISTRIBUTE_DESC"] =
	"Sets where this item is handed out. In Instance covers dungeons, raids, battlegrounds, and arenas. Anywhere else, the item is never traded, announced, or shown on your tooltip."
--[[
	Dropdown entries, looked up as OPTIONS_ITEM_DISTRIBUTE_ plus the stored value in
	capitals ("Always", "Instance"), so no code names these keys in full.
]]
L["OPTIONS_ITEM_DISTRIBUTE_ALWAYS"] = "Always"
L["OPTIONS_ITEM_DISTRIBUTE_INSTANCE"] = "In Instance"
L["OPTIONS_ITEM_GUILDIES_ONLY"] = "Guildies Only"
L["OPTIONS_ITEM_GUILDIES_ONLY_DESC"] = "Skips this item when your trade partner is not in your guild."
-- Panel line under the toggle, not a tooltip: it names the guild, which no fixed string can. %s is the player's guild.
L["OPTIONS_ITEM_GUILDIES_ONLY_HELP"] = "Only gives this item to <%s> members."
L["OPTIONS_ITEM_GUILDIES_ONLY_NO_GUILD"] = "You are not in a guild, so this gives the item to no one."
L["OPTIONS_ITEM_FACTOR_LEVEL"] = "Factor in the Item's Required Level"
L["OPTIONS_ITEM_FACTOR_LEVEL_DESC"] = "Skips this item when your trade partner is below the item's required level."
L["OPTIONS_ITEM_RESERVE"] = "Enable Reserve"
L["OPTIONS_ITEM_RESERVE_DESC"] =
	"Keeps at least this many in your bags. Only what's beyond that number is dispensed, shown on your player tooltip, or listed in the announcement macro."
L["OPTIONS_ITEM_PLAYER_CAP"] = "Enable Maximum per Player"
L["OPTIONS_ITEM_PLAYER_CAP_DESC"] =
	"Stops giving this item to someone once they've had this many from you. Counts start over when you log out, reload, or change this item's amounts."
-- The label carries the meaning on its own; the tooltip only says why you'd switch it off.
L["OPTIONS_ITEM_INCLUDE_QUANTITY"] = "Include Quantity in Player Tooltip & Announcement Macro"
L["OPTIONS_ITEM_INCLUDE_QUANTITY_DESC"] =
	"Off names the item with no number beside it, which reads better for something you only ever carry one of, like a healthstone."
L["OPTIONS_ITEM_PLAYER_CLASSES"] = "Only Dispense When Playing These Classes"
L["OPTIONS_ITEM_PLAYER_CLASSES_DESC"] =
	"Fills trades, lists this item in the announcement macro, and shows it on your player tooltip only when your character's class is selected below."
L["OPTIONS_ITEM_REMOVE"] = "Remove Item"
L["OPTIONS_ITEM_REMOVE_CONFIRM"] = "Remove this item from your dispensed items?"

L["OPTIONS_SCOPE_SOLO"] = "Strangers"
L["OPTIONS_SCOPE_GROUP"] = "Party"
L["OPTIONS_SCOPE_RAID"] = "Raid"
-- A column heading about 100 points wide; one line, and it can't wrap.
L["OPTIONS_SCOPE_BATTLEGROUND"] = "Battleground"

L["OPTIONS_ADD_ITEM"] = "Add an Item"
L["OPTIONS_ADD_DESC"] =
	"Select any tradable item from your bags to add to your dispensed items. Items that are already set up or soulbound will not appear."
L["OPTIONS_ADD_SELECT"] = "Available Items"
L["OPTIONS_ADD_BUTTON"] = "Add to Dispensed Items"
L["OPTIONS_ADD_EMPTY"] = "No tradable items found in your bags."

--------------------------------------------------------------------------------
-- Options — Announcements
--------------------------------------------------------------------------------

L["TAB_ANNOUNCEMENTS"] = "Announcements"
L["OPTIONS_ANNOUNCEMENTS_DESC"] =
	"Water Dispenser can build a macro that announces what you have left to give out. The macro picks the right channel automatically (Say when ungrouped, Party in a party, Raid in a raid, Instance in a dungeon or battleground group) and uses the latest counts straight from your bags."
L["OPTIONS_ANNOUNCEMENTS_ENABLE"] = "Enable Announcement Macro"
-- "- Dispenser" is the macro's literal name and is never translated.
L["OPTIONS_ANNOUNCEMENTS_ENABLE_DESC"] =
	'Keeps a character-specific macro named "- Dispenser" up to date with your current dispensed items, and deletes the macro when you turn this off.'
-- "Enable Reserve" must match OPTIONS_ITEM_RESERVE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_EMPTY"] =
	"Nothing to announce. Set up items, restock your bags, or lower a reserve under Enable Reserve."
-- "Enable Dispense" must match OPTIONS_DISPENSE_MASTER, "Water Dispenser" ADDON_TITLE, and "Dispense" TAB_DISPENSE.
L["OPTIONS_ANNOUNCEMENTS_PREVIEW_DISPENSE_OFF"] =
	"Nothing to announce while Enable Dispense is off. Turn it on under Water Dispenser > Dispense."

-- The announcement composer: the language the macro is written in, the closing line after the list, and its Reset.
L["SEND_MESSAGES_IN"] = "Send Messages In"
L["SEND_MESSAGES_IN_DESC"] =
	"Sets the language the announcement macro is written in. Picking another language swaps in its default closing line, unless you've written your own."
L["OPTIONS_ANNOUNCEMENTS_CLOSING"] = "Closing Line"
L["OPTIONS_ANNOUNCEMENTS_CLOSING_DESC"] =
	"Sets what the announcement says after the list of what you're giving out. Leave it empty and the list ends the line."
L["OPTIONS_ANNOUNCEMENTS_TOO_LONG"] = "Too long, so the default closing line goes out instead."
L["OPTIONS_ANNOUNCEMENTS_RESET_DESC"] = "Resets the closing line to the default text."

-- The connector before the last entry of a list in the UI's own language, used by the trade status line.
L["ANNOUNCEMENTS_AND"] = "and"

--------------------------------------------------------------------------------
-- Options — Feedback & Support
--------------------------------------------------------------------------------

L["OPTIONS_LEVEL_UP_TITLE"] = "Help Water Dispenser Level Up"
L["OPTIONS_LEVEL_UP_INTRO"] =
	"This add-on was built by players who love this game and want to make it as fun as possible for everyone. We'll never ask for donations. The real satisfaction comes from knowing our work makes the game a little better for you. If it does, we'd love to hear about it!"
L["OPTIONS_LEVEL_UP_WAYS"] = "Here are a few ways you can help us reach more players."
L["OPTIONS_LEVEL_UP_FEEDBACK"] =
	"• Share Feedback: Found a bug or have an idea? Let us know on Discord. Your feedback helps us improve the add-on, and pull requests are always welcome."
L["OPTIONS_LEVEL_UP_FRIEND"] =
	"• Tell a Friend: Know someone who might enjoy this add-on? Tell them about it. Word of mouth helps more players discover great add-ons."
L["OPTIONS_LEVEL_UP_CURSEFORGE"] =
	"• Favorite on CurseForge: Open the CurseForge link below, sign in, and click the star beneath the Download button. Favorites help more players discover the add-on."
L["OPTIONS_LEVEL_UP_GITHUB"] =
	"• Star on GitHub: Open the GitHub link below, sign in, and click Star in the top right. Stars help the project qualify for more free developer tools."
L["OPTIONS_LEVEL_UP_THANKS"] = "Thanks for choosing Water Dispenser!"

L["OPTIONS_FEEDBACK"] = "Feedback & Support"
L["OPTIONS_FEEDBACK_LINKS_HEADER"] = "Feedback & Support Links"
L["OPTIONS_CURSEFORGE"] = "CurseForge"
L["OPTIONS_GITHUB"] = "GitHub"
L["OPTIONS_DISCORD"] = "Discord"
L["OPTIONS_WAGO"] = "Wago"
L["OPTIONS_COPY_LINK"] = "To copy a link, click its box, then press Ctrl+A and Ctrl+C."
-- The Feedback & Support panel's last line. %s is the version.
L["OPTIONS_VERSION"] = "Version %s"

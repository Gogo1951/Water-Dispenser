local _, ns = ...

--------------------------------------------------------------------------------
-- Database Defaults
--------------------------------------------------------------------------------

--[[
	AceDB-3.0 defaults. `profile` holds every user setting -- one "Default"
	profile shared across characters unless a character opts into its own.
	`global` is unused under this model. AceDB applies these itself, so there is
	no hand-merge.
]]

-- The classes this flavor has (ns.CLASSES), so a profile never stores an amount for one it can't make.
local IN_FLAVOR = {}
for _, class in ipairs(ns.CLASSES) do
	IN_FLAVOR[class] = true
end

--[[
	Positional helper that keeps the per-class default tables readable below. Every
	number is individual items, not stacks. The Death Knight and Monk amounts are
	kept only on flavors that have the class.
]]
local function CountsFor(warrior, paladin, hunter, rogue, priest, shaman, mage, warlock, druid, deathknight, monk)
	local counts = {
		WARRIOR = warrior,
		PALADIN = paladin,
		HUNTER = hunter,
		ROGUE = rogue,
		PRIEST = priest,
		SHAMAN = shaman,
		MAGE = mage,
		WARLOCK = warlock,
		DRUID = druid,
	}
	if IN_FLAVOR.DEATHKNIGHT then
		counts.DEATHKNIGHT = deathknight
	end
	if IN_FLAVOR.MONK then
		counts.MONK = monk
	end
	return counts
end

ns.DATABASE_DEFAULTS = {
	profile = {
		showWelcome = true,
		-- Mini-map button position and hide flag; passed straight to LibDBIcon.
		minimap = {},
		MissingStackWarnings = false,
		Dispense = true,
		DispenseSolo = true,
		DispenseGroup = true,
		DispenseRaid = true,
		CombatNotifications = true,
		-- Ships on: conjured water and food land in a fresh slot every cast and are never merged, so without it there is often no full stack to hand over.
		RestackBags = true,
		-- Ships on: a master looter's instance trades are for boss loot. It holds only the automatic fill; Fill and a mid-trade conjure still work.
		HoldForMasterLoot = true,
		-- Ships on: the window beside the trade window with Clear, Fill, the conjure buttons and the status line.
		TradeWindowPanel = true,
		-- Ships on; the buttons only ever show beside an open trade, for a class that knows a built-in collection's spell.
		ConjureButtons = true,
		-- Ships on: the lockbox only ever sits in the Will not be traded slot, so it never leaves the bags.
		LockboxForRogues = true,
		-- Both ship on, so hovering a groupmate shows what they have to give. Sharing rides the group's own add-on channel, never chat.
		ShowInventoryTooltips = true,
		ShowBagTooltips = true,
		ShareInventory = true,
		-- The language other players read the announcement in, apart from the UI's own.
		messageLanguage = ns.DEFAULT_MESSAGE_LANGUAGE,
		Announcements = {
			-- Ships on, and the macro is created silently: only a delete or full macro slots print.
			Enabled = true,
			-- The player's own closing line, after the list sentence the add-on writes. Empty lets the list end the line.
			Closing = ns.GetDefaultClosing(ns.DEFAULT_MESSAGE_LANGUAGE),
		},
		Items = {
			MageWater = {
				NoRemove = true,
				Distribute = "Always",
				GuildiesOnly = false,
				FactorLevel = false,
				-- Mages reserve a personal stash of 20 by default, deliberately; everything beyond it is giveable.
				KeepAtLeastEnabled = true,
				KeepAtLeast = 20,
				SessionCapEnabled = false,
				SessionCap = 2,
				IncludeQuantity = true,
				PlayerClasses = { MAGE = true },
				-- Mana classes get water; warriors and rogues are served by MageFood. A conjured stack is 20, so these are the old one-stack and two-stack defaults.
				--	   war pal hun rog pri sha mag wlk dru dk mnk
				Solo = CountsFor(0, 20, 20, 0, 20, 20, 0, 20, 20, 0, 20),
				Group = CountsFor(0, 20, 20, 0, 20, 20, 0, 20, 20, 0, 20),
				Raid = CountsFor(0, 40, 40, 0, 40, 40, 0, 40, 40, 0, 40),
			},
			MageFood = {
				NoRemove = true,
				Distribute = "Always",
				GuildiesOnly = false,
				FactorLevel = false,
				KeepAtLeastEnabled = false,
				KeepAtLeast = 0,
				SessionCapEnabled = false,
				SessionCap = 2,
				IncludeQuantity = true,
				PlayerClasses = { MAGE = true },
				-- Every class except mages (who conjure their own). A conjured stack is 20, so one stack each and two in a raid.
				--	   war pal hun rog pri sha mag wlk dru dk mnk
				Solo = CountsFor(20, 20, 20, 20, 20, 20, 0, 20, 20, 20, 20),
				Group = CountsFor(20, 20, 20, 20, 20, 20, 0, 20, 20, 20, 20),
				Raid = CountsFor(40, 40, 40, 40, 40, 40, 0, 40, 40, 40, 40),
			},
			WarlockHealthstone = {
				NoRemove = true,
				Distribute = "Always",
				GuildiesOnly = false,
				FactorLevel = false,
				-- No count in the announcement: listeners care that you have one.
				IncludeQuantity = false,
				PlayerClasses = { WARLOCK = true },
				KeepAtLeastEnabled = false,
				KeepAtLeast = 0,
				SessionCapEnabled = false,
				SessionCap = 2,
				--	   war pal hun rog pri sha mag wlk dru dk mnk
				Solo = CountsFor(1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1),
				Group = CountsFor(1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1),
				Raid = CountsFor(1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1),
			},
		},
	},
}

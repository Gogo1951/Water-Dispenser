local _, ns = ...

local L = ns.L

local Kit = ns.OptionsKit
local Header, Desc, Spacer = Kit.Header, Kit.Desc, Kit.Spacer

--------------------------------------------------------------------------------
-- Dispense Settings Table
--------------------------------------------------------------------------------

-- With Dispense off, the page keeps only its intro and the switch, as the menu keeps only its title.
local function DispenseOff()
	return not (ns.db and ns.db.profile.Dispense)
end

local function SubToggle(order, key, nameKey, descKey, onSet)
	return Kit.SubToggleRow(order, nil, {
		type = "toggle",
		name = L[nameKey],
		desc = L[descKey],
		get = Kit.Get("profile", key),
		set = Kit.Set("profile", key, onSet),
	})
end

-- Each Example leaves with the switch whose print it shows.
local function SettingOff(key)
	return function()
		return not (ns.db and ns.db.profile[key])
	end
end

-- The item the run-short example names: the first one this class hands out, else the first built-in.
local function ExampleItemKey()
	local items = ns.db and ns.db.profile.Items or {}
	for _, key in ipairs(ns.BUILTIN_ORDER) do
		if items[key] and ns.IsItemActiveForPlayer(items[key]) then
			return key
		end
	end
	for key, config in pairs(items) do
		if not ns.COLLECTION_META[key] and ns.IsItemActiveForPlayer(config) then
			return key
		end
	end
	return ns.BUILTIN_ORDER[1]
end

local function MissingStackExample()
	local key = ExampleItemKey()
	local icon = ns.GetItemConfigIcon(key)
	local iconTag = icon and ("|T" .. icon .. ns.ICON_COORDS .. "|t ") or ""
	local name = ns.GetItemConfigName(key) or "?"
	return Kit.PrintedLine(
		ns.BuildPrintLine(L["CHAT_MISSING_STACK"], iconTag .. format(L["FORMAT_ITEM_COUNT"], name, 20))
	)
end

local function CombatExample()
	return Kit.PrintedLine(ns.BuildPrintLine(L["CHAT_COMBAT_BLOCKED"]))
end

function ns.BuildDispenserOptions()
	local args = {
		-- Dispense: the panel's opening section, titled by the tab rather than a header of its own.
		intro = Desc(L["OPTIONS_DISPENSE_DESCRIPTION"], 1),
		spaceIntro = Spacer(2),
		Dispense = Kit.FeatureSwitch("Dispense", 3),
		-- Same left-to-right order as the Dispensed Items amount grid's columns.
		rowDispenseSolo = SubToggle(4, "DispenseSolo", "OPTIONS_DISPENSE_SOLO", "OPTIONS_DISPENSE_SOLO_DESC"),
		rowDispenseGroup = SubToggle(5, "DispenseGroup", "OPTIONS_DISPENSE_GROUP", "OPTIONS_DISPENSE_GROUP_DESC"),
		rowDispenseRaid = SubToggle(6, "DispenseRaid", "OPTIONS_DISPENSE_RAID", "OPTIONS_DISPENSE_RAID_DESC"),
		rowHoldForMasterLoot = SubToggle(
			7,
			"HoldForMasterLoot",
			"OPTIONS_HOLD_MASTER_LOOT",
			"OPTIONS_HOLD_MASTER_LOOT_DESC"
		),
		--[[
			Hidden with Dispense, and nothing may act from behind a hidden control, which
			is why CanRestack reads the master toggle as well as this one.

			No onSet: switching this on must not kick a pass. The whole point of the
			feature's shape is that bags are only ever touched just after a trade closes,
			and tidying them the instant a checkbox is ticked is exactly the surprise
			that behavior exists to avoid.
		]]
		rowRestackBags = SubToggle(8, "RestackBags", "OPTIONS_RESTACK", "OPTIONS_RESTACK_DESC"),
		rowConjureButtons = SubToggle(
			9,
			"ConjureButtons",
			"OPTIONS_CONJURE_BUTTONS",
			"OPTIONS_CONJURE_BUTTONS_DESC",
			ns.RefreshConjureButtons
		),
		rowLockboxForRogues = SubToggle(
			9.5,
			"LockboxForRogues",
			"OPTIONS_LOCKBOX_FOR_ROGUES",
			"OPTIONS_LOCKBOX_FOR_ROGUES_DESCRIPTION"
		),
		-- Last of the sub-options: the others change what the add-on does, this one only changes what it says.
		rowMissingStackWarnings = SubToggle(
			10,
			"MissingStackWarnings",
			"OPTIONS_MISSING_STACK_WARNINGS",
			"OPTIONS_MISSING_STACK_WARNINGS_DESC"
		),
		exampleMissingStack = Kit.Example(11, SettingOff("MissingStackWarnings"), MissingStackExample),
		spaceCombat0 = Spacer(50),
		headerCombat = Header(L["OPTIONS_COMBAT_HEADER"], 51),
		spaceCombat1 = Spacer(52),
		descCombat = Desc(L["OPTIONS_COMBAT_DESC"], 53),
		spaceCombat2 = Spacer(54),
		CombatNotifications = {
			type = "toggle",
			width = "full",
			name = L["OPTIONS_COMBAT_NOTIFY"],
			desc = L["OPTIONS_COMBAT_NOTIFY_DESC"],
			order = 55,
			get = Kit.Get("profile", "CombatNotifications"),
			set = Kit.Set("profile", "CombatNotifications"),
		},
		exampleCombat = Kit.Example(56, SettingOff("CombatNotifications"), CombatExample),
	}
	Kit.HideAllExcept(args, DispenseOff, { "intro", "spaceIntro", "Dispense" })
	return {
		type = "group",
		name = L["TAB_DISPENSE"],
		args = args,
	}
end

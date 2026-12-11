local _, ns = ...

-- [collectionKey] = { NameItemId = itemId, Items = { [itemId] = { Rank, Use Level, Heal } }, Spells = { [spellId] = Rank } }
ns.COLLECTIONS = {
	MageWater = {
		-- [itemId] = { Rank, Use Level }, -- Item Name
		Items = {},
		-- [spellId] = Rank, -- Spell Name
		Spells = {},
	},
	MageFood = {
		-- [itemId] = { Rank, Use Level }, -- Item Name
		Items = {
			[65500] = { 1, 34 }, -- Conjured Mana Cookie
			[65515] = { 2, 44 }, -- Conjured Mana Brownie
			[65516] = { 3, 54 }, -- Conjured Mana Cupcake
			[65517] = { 4, 64 }, -- Conjured Mana Lollipop
			[34062] = { 5, 65 }, -- Conjured Mana Biscuit
			[43518] = { 6, 74 }, -- Conjured Mana Pie
			[43523] = { 7, 80 }, -- Conjured Mana Strudel
			[65499] = { 8, 85 }, -- Conjured Mana Cake
			[80610] = { 9, 90 }, -- Conjured Mana Pudding
			[80618] = { 9, 90 }, -- Conjured Mana Buns
		},
		-- [spellId] = Rank, -- Spell Name
		Spells = {
			[42955] = 9, -- Conjure Refreshment
		},
	},
	WarlockHealthstone = {
		NameItemId = 5512, -- Healthstone
		-- [itemId] = { Rank, Use Level, Heal }, -- Item Name (Heal)
		Items = {
			[5512] = { 1, 1, 20 }, -- Healthstone (20%)
		},
		-- [spellId] = Rank, -- Spell Name
		Spells = {
			[6201] = 1, -- Create Healthstone
		},
	},
}

-- spellId, -- Spell Name (Rank)
ns.HEALTHSTONE_TALENT_SPELLS = {}

--[[
How We Got the Data

Last Validated
	2026-12-11, wago.tools, MoP Classic 5.5.4.71317

Notes
	- Every row matches MoP Classic's own spell and item tables (wago.tools below), but nobody has checked them in game yet, so MoP players can report what's wrong.
	- Mages on this client have no Conjure Water or Conjure Food. One Conjure Refreshment (42955) makes a single item that restores both health and mana, and which item depends on the mage's level: the spell runs a hidden per-level spell that conjures it (92739 Cookie, 92799 Brownie, 92802 Cupcake, 92805 Lollipop, 74625 Pie, 42956 Strudel, 92727 Cake, 116130 Pudding).
	- The refreshments sit in MageFood rather than MageWater because they feed every class, and MageFood's default counts (Data/Default-Settings.lua) already give one stack to every class but mages. MageWater is declared empty, so it adds no conjure button and holds nothing to hand out.
	- Rank is the refreshment's tier by use level, 1 the lowest, so trades pick the best one the partner can use. Conjure Refreshment carries the top rank (9), so a conjure during a trade watches for Pudding and Buns, the level-90 items; a mage below 90 who conjures mid-trade gets an item the watch misses, so it isn't placed in the window by the cast.
	- Use Level is the item's RequiredLevel on this client.
	- Items the refreshment table hands out are included because they trade like the rest: 80618 Conjured Mana Buns (table at 90, spell 116136, sharing Pudding's rank), 34062 Conjured Mana Biscuit (the old table, at 65, spell 43988). Strudel and Cake come from both the spell and the table (92822 and 92826).
	- Warlocks make one Healthstone (5512) with Create Healthstone (6201), which runs 23517 to conjure it. There are no ranks, so it is its own NameItemId. Its Heal is 20 because the stone restores 20% of maximum health (spell 6262), not a flat amount; only Diagnostic Tools reads it.
	- HEALTHSTONE_TALENT_SPELLS is empty: this client has no Improved Healthstone talent, so a warlock's group tooltip shows no talent row.
	- Left out: Conjure Mana Gem (759, 119316), whose gems are the mage's own and bind on pickup; Create Soulwell (29893) and Conjure Refreshment Table (43987), which summon something the group clicks rather than conjuring into the caster's bags; and Conjure Food 8736, which no class learns.
	- Items left out: the older conjured waters (5350, 2288, 2136, 3772, 8077, 8078, 8079, 30703, 22018), conjured foods (5349, 1113, 1114, 1487, 8075, 8076, 22895, 22019) and healthstones (5509, 5510, 5511, 9421, 19004 to 19013, 22103 to 22105, 36889 to 36894) still sit in this client's item table, but no spell a mage or warlock learns makes them, and QuestieDB lists no drop, vendor or quest for any of them, so they are likely unobtainable. 3249 Conjured test Item and 30347 Test Healthstone are test items.

SQL (CMaNGOS)
	TODO: Add SQL Query

Wowhead
	None.

wago.tools
	https://wago.tools/db2/SpellName?build=5.5.4.71317
	https://wago.tools/db2/Spell?build=5.5.4.71317
	https://wago.tools/db2/SpellEffect?build=5.5.4.71317
	https://wago.tools/db2/SpellLevels?build=5.5.4.71317
	https://wago.tools/db2/SkillLineAbility?build=5.5.4.71317
	https://wago.tools/db2/Item?build=5.5.4.71317
	https://wago.tools/db2/ItemSparse?build=5.5.4.71317
	https://wago.tools/db2/ItemEffect?build=5.5.4.71317
	https://wago.tools/db2/SpellCastingRequirements?build=5.5.4.71317
	https://wago.tools/db2/SpellEquippedItems?build=5.5.4.71317

QuestieDB
	https://raw.githubusercontent.com/Questie/QuestieDB/master/data/MoP/mopItemDB.lua
	https://raw.githubusercontent.com/Questie/QuestieDB/master/src/corrections/MoP/mopItemFixes.lua
]]

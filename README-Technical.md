# Water Dispenser // Technical Reference

> Code map for working on Water Dispenser: where things live, how they connect, and the traps. Where this and the code disagree, the code wins.

## File Map

```text
Water-Dispenser/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── config.yml                 Started from Common-Core's starter, edited per add-on
│   │   ├── defect.yml                 Shared Common-Core copy
│   │   └── request.yml                Shared Common-Core copy
│   └── workflows/
│       ├── ci.yml                     Calls Common-Core: shared-file, kit, syntax, luacheck and StyLua checks
│       ├── issue-labels.yml           Calls Common-Core: fills in missing issue labels
│       └── package.yml                Calls Common-Core: library refresh, then CurseForge and Wago upload on a tag
├── .gitattributes                     Shared Common-Core copy
├── .gitignore                         Shared Common-Core copy
├── .luacheckrc                        Lint config
├── .pkgmeta                           Externals; ignore list also strips Data/Wrath, Data/Mainline
├── Water-Dispenser_Vanilla.toc        Classic Era; loads Data/Vanilla and Data/Discovery
├── Water-Dispenser_TBC.toc            TBC Anniversary
├── Water-Dispenser_Camelot.toc        WoW Forever
├── Water-Dispenser_Mists.toc          MoP Classic; untested in game
├── Data/
│   ├── Flavor.lua                     ns.FLAVOR from the TOC, ns.EXPANSION, ns.IS_DISCOVERY, ns.DATA_FOLDER
│   ├── Data.lua                       Locale init, identity constants, registry names, palette, the flavor's class list, collection meta
│   ├── Message-Languages.lua          ns.MESSAGE_LANGUAGES: every announcement language's name, list sentence, default closing line and "and" word
│   ├── Default-Settings.lua           ns.DATABASE_DEFAULTS, profile scope only
│   ├── Vanilla/
│   │   └── Collections-Vanilla.lua    ns.COLLECTIONS and ns.HEALTHSTONE_TALENT_SPELLS; returns early under Discovery
│   ├── Discovery/
│   │   └── Collections-Discovery.lua  Season of Discovery; returns early unless ns.IS_DISCOVERY
│   ├── TBC/
│   │   └── Collections-TBC.lua
│   ├── Camelot/
│   │   └── Collections-Camelot.lua
│   ├── Mists/
│   │   └── Collections-Mists.lua      One refreshment collection, one healthstone, no talent spells
│   ├── Wrath/
│   │   └── Collections-Wrath.lua      Forward-prep: no TOC loads it, .pkgmeta strips it
│   └── Mainline/
│       └── Collections-Mainline.lua   Forward-prep: no TOC loads it, .pkgmeta strips it
├── Diagnostics/                       Diagnostics-Kit.lua is the shared kit; Manifests.lua is this add-on's part
├── Features/
│   ├── Core.lua                       ns.State, version, the event dispatcher, AceDB setup, other-client prune, migration, login sequence
│   ├── Utilities.lua                  Combat and hidden-value guards, colors, reverse-lookups, amount readers and amount columns (Battleground fill), item gates, chat-print item links and class-colored names, ns.JoinList
│   ├── Announcements.lua              Branded print lines, group-channel resolver, the "- Dispenser" macro (list sentence plus closing line)
│   ├── Inventory-Scanner.lua          Bag scan and cache, rank pickers, the macro and tooltip snapshots
│   ├── Bag-Moves.lua                  The only bag writes: merge, split, stow, and the post-trade restack
│   ├── Session-Ledger.lua             Per-partner session totals, partner key, cap-notice latch
│   ├── Trade-Status.lua               The trade panel's status line
│   ├── Stack-Shaping.lua              ns.ShapeStack, its move ceilings, bounce check and settle window
│   ├── Dispenser.lua                  The fill, lockbox for rogues, step-aside, mid-trade conjure placement, trade events, ns.SetDispense
│   ├── Trade-UI.lua                   The window beside the trade window: title, Clear and Fill, status and amounts lines, Options foot; ns.TRADE_BUTTON_* sizes
│   ├── Conjure-Buttons.lua            Secure conjure buttons under Fill, ranked for the partner
│   ├── Group-Spares.lua               Addon-message broadcast of the offer, and the unit-tooltip block
│   ├── Item-Tooltips.lua              The bag-item tooltip block: header, To Give, Reserve
│   ├── Menu-Kit.lua                   Shared Common-Core kit: the menu renderer, copied unchanged
│   ├── Minimap-Menu.lua               What the mini-map menu holds: Dispense block, Dispense Report, More Features, Options
│   └── Minimap-Button.lua             LDB launcher handing hover and clicks to the menu; ns:ApplyMinimapButton
├── Includes/
│   ├── Images/
│   │   ├── Menu-Arrow.tga             Menu-Kit's sub-menu arrow
│   │   ├── Menu-Plate.tga             Menu-Kit's plate
│   │   └── Water-Dispenser.tga        TOC icon
│   └── Libraries/                     Vendored; refreshed from .pkgmeta on every tag
├── Locales/
│   ├── enUS.lua                       Source strings
│   ├── deDE.lua
│   ├── esES.lua
│   ├── esMX.lua
│   ├── frFR.lua
│   ├── itIT.lua
│   ├── koKR.lua
│   ├── ptBR.lua
│   ├── ruRU.lua
│   ├── zhCN.lua
│   └── zhTW.lua
├── Options/
│   ├── Options-Kit.lua                Shared Common-Core kit: helpers, grid, registration, ns.RefreshSettings, ns:OpenOptionsPanel
│   ├── Options-Utilities.lua          Kit strings, ns.FEATURES, count parse/validate
│   ├── Options-General.lua            Root panel; Features section built from ns.FEATURES
│   ├── Options-Dispenser.lua          Dispense switch and its sub-toggles, Combat section
│   ├── Options-Dispensed-Items.lua    Item tree: per-class grid, amounts, gates, Add an Item
│   ├── Options-Announcements.lua      Macro switch, message composer (language, text, tokens, Reset), Example
│   ├── Options-Group-Spares.lua       Inventory Tooltips panel (Group-Spares.lua and Item-Tooltips.lua) and its two tooltip Examples
│   ├── Options-Profiles.lua           Stock AceDBOptions-3.0 table
│   ├── Options-Feedback-Support.lua
│   └── Options.lua                    Panel registration, /wd
├── LICENSE
├── README.md
├── README-Notes.md
├── README-Technical.md
└── README-Testing.md
```

- No `Tests/` folder, so CI runs no offline tests.
- The TOCs differ only in `## Interface`, `## X-Flavor` and their flavor-folder lines.
- Every flavor folder's `Collections-<Folder>.lua` declares the same two tables whole, `ns.COLLECTIONS` and `ns.HEALTHSTONE_TALENT_SPELLS` (empty on Mists).
- The add-on is on Diagnostics-Kit: the copied framework (`Diagnostics-Core.lua`, `Event-Log.lua`, `Code-Reports.lua`, `Settings-Reports.lua`, `Validate-Data.lua`, `Localization-Reports.lua`, `Report-Runner.lua`, `Options-Diagnostics.lua`, and the older `Locale-Reports.lua`) is retired; don't bring any of it back.

## Architecture

### Load Order

TOC blocks: `Includes → Locales → Data → Features → Diagnostics → Options`. Load-bearing constraints:

- `Locales` before `Data`: `Data/Data.lua` calls `GetLocale` on `ns.LOCALE_NAME`.
- `Data/Flavor.lua` first in Data: the Vanilla and Discovery data files both load on the Vanilla TOC and each returns early on `ns.IS_DISCOVERY`, so exactly one builds the tables.
- `Data/Data.lua` appends the later classes (`LATER_CLASSES`: Death Knight from Wrath, Monk from Mists) to `ns.CLASSES` at file scope by `ns.EXPANSION` (`Flavor.lua`); `Data/Default-Settings.lua` reads that list at file scope (`IN_FLAVOR`) to drop amounts for classes the flavor lacks.
- `Data/Message-Languages.lua` after the flavor folder (File Group Order) and before `Data/Default-Settings.lua`, which calls `ns.GetDefaultClosing` at file scope for the `Announcements.Closing` default.
- Flavor folder before `Features/Utilities.lua`, which builds `ns.ITEM_TO_COLLECTION`, `ns.ITEM_RANK`, `ns.ITEM_LEVEL`, `ns.SPELL_TO_COLLECTION`, `ns.SPELL_TO_ITEMS` and `ns.COLLECTION_NAME_ITEM_ID` at file scope. `Features/Conjure-Buttons.lua` builds its `RANKS` lists from those at file scope too.
- `Features/Menu-Kit.lua` after `Utilities.lua`, then `Minimap-Menu.lua` (calls `Kit.SetText` and `Kit.CreateMenu` at file scope), then `Minimap-Button.lua`.
- `Diagnostics/Diagnostics-Kit.lua` first in Diagnostics, then `Manifests.lua`; the kit reads the manifests only when a report runs or the panel draws.
- `Options/Options-Kit.lua` first in Options, then `Options-Utilities.lua` (panels alias its helpers at file scope); `Options.lua` last (`ns.RegisterOptionsPanels` needs every `ns.Build*Options`).
- Options-Kit loads after every Features file, so `ns.RefreshSettings` and `ns:OpenOptionsPanel` don't exist at Features file scope: `Minimap-Menu.lua` wraps `afterChange` in a closure for that reason. `ns.FEATURES` (`Options-Utilities.lua`) is read only when the menu builds.
- Nothing touching `ns.db` runs at file scope; everything initializes from the `PLAYER_LOGIN` handler in `Features/Core.lua`.

### Event Loop

- One hidden frame in `Features/Core.lua`; feature files register through `ns.RegisterEvent(event, handler, ...)`, never on a frame of their own.
- Handlers per event are a list, called in registration order, which is the `Init*` order in the `PLAYER_LOGIN` handler: `ns.RegisterOptionsPanels`, `ns.InitDispenser`, `ns.InitConjureButtons`, `ns.InitAnnouncements`, `ns.InitGroupSpares`, `ns.InitMinimap`, `ns.InitRestacker`, then `ns.SetupItemTooltips` one frame later (`C_Timer.After(0, ...)`), then the welcome print.
- Ordering that matters: Conjure Buttons' `TRADE_SHOW` runs after the dispenser's, which attaches the panel they sit under. Bag Moves registers `TRADE_CLOSED` last, after the dispenser's handler has cleared `ns.State.Trade.Active`.
- Registration is `pcall`-guarded, so a name invalid on one client is skipped. The name is appended to `ns.EVENT_NAMES` first, in first-seen order, so the Event Registration probe still reports it as a failure. A name joins at its first registration, so a conditionally registered event is absent in sessions that never registered it.
- Trailing unit tokens switch to `RegisterUnitEvent`. The filter is fixed by the first registration of that name, since every module shares the frame.
- `ns.UnregisterEvent` drops one handler, releases the frame's registration once none is left, and keeps the name in `ns.EVENT_NAMES`.
- The dispatcher's diagnostics tap is one boolean check (`ns.diagnostics.logging`) before any work. `ns.diagnostics` comes from Diagnostics-Kit at load, so the tap reads it unguarded.

Registered events:

| Event | Owners | Does |
|---|---|---|
| `PLAYER_LOGIN` | Core | DB setup, panel registration, every `Init*` |
| `TRADE_SHOW` | Dispenser, Conjure Buttons | Capture partner, reset per-trade state, attach panel, maybe fill; place the conjure buttons |
| `TRADE_CLOSED` | Dispenser, Conjure Buttons, Bag Moves | Credit ledger, clear state, detach; hide buttons; arm the restack |
| `TRADE_ACCEPT_UPDATE` | Dispenser | Snapshot the offer on the player's own accept |
| `TRADE_PLAYER_ITEM_CHANGED` | Dispenser | Repaint the status line |
| `TRADE_TARGET_ITEM_CHANGED` | Dispenser | Step aside once when the partner puts an item in |
| `BAG_UPDATE` | Dispenser | Place a mid-trade conjure; retry a fill flagged by `ns.State.MissingStack` |
| `BAG_UPDATE_DELAYED` | Conjure Buttons, Announcements, Group Spares | The debounced bag trigger |
| `SPELLS_CHANGED` | Dispenser, Conjure Buttons, Group Spares | Item-cache prewarm; re-rank buttons mid-trade; rebroadcast (talent moves the healthstone rank) |
| `UNIT_SPELLCAST_SUCCEEDED` (`"player"`) | Dispenser | Arm the conjure watch |
| `GROUP_ROSTER_UPDATE` | Announcements, Group Spares | Channel slash; prune and rebroadcast |
| `PLAYER_ENTERING_WORLD` | Announcements, Group Spares | First sync once item names are cached; nothing touches saved variables here |
| `PLAYER_REGEN_ENABLED` | Conjure Buttons, Announcements, Group Spares | Replay what combat deferred |
| `CHAT_MSG_ADDON` | Group Spares | Receive a groupmate's offer |
| `GET_ITEM_INFO_RECEIVED` | Dispensed Items panel, Trade Status | Only while a Loading placeholder is pending; each unregisters itself when its pending set empties |

No `PLAYER_REGEN_DISABLED` handler: protected paths check `ns.IsInCombat()` when they run. `LEARNED_SPELL_IN_TAB` is deliberately not registered (redundant with `SPELLS_CHANGED`, invalid on TBC Anniversary).

Outside the dispatcher: Menu-Kit registers `GET_ITEM_INFO_RECEIVED` on a frame of its own (`WatchItem`) for the menu's item rows, so that registration is never in `ns.EVENT_NAMES`.

### Combat Lockdown

**Refused, never queued:**

- `ns.FillTrade` and `ns.ClearTrade` abandon the attempt and print `CHAT_COMBAT_BLOCKED` when `CombatNotifications` is on. A trade window doesn't survive a fight, so there is nothing to replay; nothing in `Dispenser.lua` listens to `PLAYER_REGEN_ENABLED`.
- `OnBagUpdate` drops the conjure watch silently in combat (stale by combat end).
- The step-aside (`OnTradeTargetItemChanged`) does nothing in combat.
- The post-trade restack abandons its chain (`CanRestack`).
- `ns:OpenOptionsPanel`: Options-Kit's Combat Guard.
- The unit-tooltip block stands down (checked before `GetUnit`).

**Deferred to `PLAYER_REGEN_ENABLED`:**

- Conjure Buttons: `pendingHide` (the holder holds protected children). `ns.RefreshConjureButtons` returns in combat, and the holder's `OnUpdate` stops repositioning, so ranks, attributes, visibility and position change only out of combat.
- Announcements: the debounce timer firing in combat sets `pendingCombatUpdate`.
- Group Spares: `broadcastHeldForCombat` for a broadcast that comes due; `rosterChangedInCombat` for a roster change, because Forever can hide roster names in combat and a prune that can't read them drops real groupmates. A replayed roster change schedules its own broadcast, so only one goes out.

**Hidden values (Forever).** `ns.IsSecretValue` wraps `issecretvalue`. Checked before use in `OnSpellcastSucceeded` (spell ID), `OnAddonMessage` (every argument), `UnitKey` (name and realm), the unit-tooltip hook (the unit), and the event log's `CHAT_MSG_ADDON` gate.

The trade side panel needs no combat handling: plain insecure buttons parented to `UIParent`.

### Main Pipeline: Scan → Resolve → Fill

`ns.FillTrade(forced)` in `Features/Dispenser.lua`. Re-entered by every relevant bag update, so it runs many times per trade.

**Entry.** `OnTradeShow` decides whether the automatic fill runs; Fill (`forced = true`) bypasses all of it. Stand-downs, each writing a `TRADE_STATUS_*` note rather than chat: `Dispense` off, the partner's scope toggle off (`DispenseSolo` / `DispenseGroup` / `DispenseRaid`), or `HoldForMasterLoot` with the player master looter (`ns.IsPlayerMasterLooter`) inside a party or raid instance. Then, inside `FillTrade`: no trade → `CHAT_NO_TRADE`; combat → refused; after a step-aside, an unforced pass returns (a forced one clears `steppedAside`); anything on the cursor → log `FILL skip=cursor`, set `ns.State.MissingStack` so the player's next drop (a bag update) re-runs the pass, and return.

**Lockbox first** (`OfferLockbox`): partner is a rogue and `Dispense` + `LockboxForRogues` on → the first bag item whose tooltip shows the client's `LOCKED` line (`IsLockedBagItem`) goes into the Will not be traded slot (`TRADE_ENCHANT_SLOT`), so it never changes hands. One pass per trade (`lockboxDone`); a lift that didn't take is retried next pass. It runs inside `FillTrade`, so a stood-down automatic fill offers no lockbox until Fill is pressed.

**1. Scan** (`ns.ScanInventory`, `Features/Inventory-Scanner.lua`)

- Walks carried bags into `inventory[itemId] = { ..., Bags = { {Bag, Slot, Count, Full, Bound, Locked} } }`.
- Every occupied slot is tracked, no item-class gate (the player decides what is dispensed).
- Tags collection items via `ns.ITEM_TO_COLLECTION` even without the conjure spell.
- Returns true only when the inventory changed versus `fillBaseline`; a lock change with no count change counts, since a split slot can settle locked-then-unlocked across two updates. Non-forced passes return early on no change.

**2. Resolve** (per configured item, `pairs(ns.db.profile.Items)`)

- Gates: `ns.IsItemActiveForPlayer` (player-class filter), `ns.IsItemDistributableNow` (`Distribute`, about where the player is), `ns.IsItemAllowedForPartner` (`GuildiesOnly`, against `ns.State.Trade.Guild` read at `TRADE_SHOW`). Only the class filter feeds `activeForPlayer`, which drives the `CHAT_NONE_ACTIVE_FOR_CLASS` hint.
- Target: the item's count for the partner's class in the column `ns.GetAmountColumn` picks (`Battleground` whenever the player is in one, whoever the partner is, by `ns.IsInBattleground`, which an arena doesn't count as; otherwise `Solo` unless the partner is grouped with the player, then `Raid` or `Group` by `IsInRaid()`), read through `ns.GetItemCount`, minus what is already in the window. The partner's scope toggle (`DispenseSolo` / `DispenseGroup` / `DispenseRaid`) still goes by the group alone, so a battleground has no toggle of its own.
- `Battleground` is the one column an older profile lacks. `ns.FillBattlegroundCounts` writes it once from `Raid`, capped at one stack (`ns.GetItemStackSize`, any cached rank of a collection, 1 for a `Unique` one), and keeps it from then on; until the stack size is known, `ns.GetItemCount` reads `Raid` and writes nothing. An edit in the column fills it first from `Raid` alone (`force`), so the other classes keep what the page showed. A new item starts it at zero like the rest, and the defaults carry none, so a new profile fills it the same way.
- Session cap clamps the target (`ns.GetItemSessionCap` minus `ns.GivenThisSession` minus what's in the window).
- Built-in collections: `ns.UsableRankEntries(key, partnerLevel)` gives every held rank the partner can use, best first (cascade), else the single lowest rank held. The partner-level cap is intrinsic; `FactorLevel` doesn't apply and is hidden on their pages.
- The reserve (`ns.GetItemReserve`) guards only `ns.BestRankItemId(key, nil)`, the player's top rank; lower ranks are pure giveaway.
- User items: one concrete ID; `FactorLevel` skips the item outright when the partner is below its required level. Bound slots are skipped for user items only (conjured items report bound but trade).
- Unknown partner level (`nil`, `-1`, `0`) becomes the player's level plus ten in `OnTradeShow`.

**3. Fill**

- "Already in the window" = the larger per key of `CountOffered` (the trade API, which lags a placement by a server round trip) and `PendingOffer` (`placedThisTrade`, the fill's own record, pruned of any slot no longer locked). Each is a lower bound; both err toward giving less.
- Locked slots are never candidates. Locked slots beyond those the window accounts for are moves in flight: the rank sets `inFlight` and waits.
- Whole slots go in only when full (or stack size uncached) or exactly what is owed, biggest first. `PlaceStack` verifies before lifting (not locked, count still matches, cursor holds something after pickup) and returns `placed, full`; only `full` ends the pass.
- Still short: `ns.ShapeStack` builds one slot of exactly the remainder (capped at a full stack and at what the reserve allows) for the next pass to place whole. Skipped while the item is settling, and while a conjure watch is armed. If shaping is impossible, loose slots go over as they are.
- Short after all that: set `ns.State.MissingStack`, record a short note, and print it (`ReportMissing`) only with `MissingStackWarnings` on and nothing in flight. The print reuses the status line's `TRADE_STATUS_SHORT` with the item as a link (`ns.GetItemConfigLink`); there is no chat-only shortfall string.
- Ends with `ns.RefreshTradeStatus()`.

**`ns.State.MissingStack` lives and dies with one trade**: cleared in `OnTradeShow` and `OnTradeClosed`. `OnBagUpdate` fills on the flag alone, so a leftover flag would auto-fill the next trade past a declined `OnTradeShow`.

Notices that explain an empty window, gated differently on purpose:

| Notice | Gate | Latch |
|---|---|---|
| `CHAT_COMBAT_BLOCKED` | `CombatNotifications` | None |
| `CHAT_PLAYER_CAP_REACHED` | Ungated | Per item per trade (`ns.ClaimSessionCapNotice`) |
| `TRADE_STATUS_SHORT` (printed) | `MissingStackWarnings`, never while `inFlight` | None |
| `CHAT_SPLIT_NEEDS_FULL_STACK` | `MissingStackWarnings` | Per item per trade (spends the item's move budget) |
| `CHAT_NONE_ACTIVE_FOR_CLASS` | `MissingStackWarnings`, forced fill only | Once per session |

A `Distribute` or `GuildiesOnly` gate that empties the window prints nothing; the status line says it.

Prints name the item by link (`ns.GetItemConfigLink`: the bag item's own link, else the naming item's, else the plain name for a `NameKey` collection or an uncached item). `CHAT_PLAYER_CAP_REACHED` names the rank this partner would get (`ns.BestRankItemId` at their level) and the partner in their class color (`ns.ClassColoredName`, which looks Options-Kit up at call time).

### Step-Aside

A partner who puts an item in is usually buying or swapping, not asking for food (`Dispenser.lua`):

- `OnTradeTargetItemChanged` fires per partner slot. Slot 7 (`MAX_TRADABLE_ITEMS` caps the check) is their Will not be traded slot and doesn't count; an emptied slot (no `GetTradeTargetItemLink`) doesn't either.
- `TakeBackDispensed` clicks out every one of the six tradable slots whose item is on the Dispensed Items list (`ns.GetItemConfigKey`), leaving anything else and the lockbox in slot 7, then wipes `placedThisTrade` so the still-locked cleared slots read as in flight.
- Once per trade (`stepAsideDone`). `steppedAside` then makes every unforced `FillTrade` return, so a bag update or a conjure doesn't put them straight back; only Fill Trade Window (forced) clears it. Both reset on `TRADE_SHOW` and `TRADE_CLOSED`.
- The status line says `TRADE_STATUS_PARTNER_ADDED` (via `ns.ResetTradeStatus`), never chat.
- `ns.GetTradeGates` copies `stepAsideDone`, `steppedAside` and `lockboxDone` for the Trade & Fill report.

### Caching

`C_Item.GetItemInfo` is nil on a cold cache:

- `OnSpellsChanged` (`Dispenser.lua`) touches every collection item and every user-added ID purely to warm the cache, so the first trade scan resolves.
- `ns.ITEM_LEVEL` overrides `itemMinLevel` for built-ins (some conjured items report 0); the scan's `Level` field already folds it in.
- `BuildInventory` calls `C_Item.RequestLoadItemDataByID` for an uncached item, distrusts that pass's other returns, and later scans backfill only missing fields. Uncached `StackSize` reads as `Full` so a real full stack isn't skipped.
- Names shown to the player are never stored: `ns.GetItemConfigName` returns the client's name, `L[NameKey]` for a collection whose `ns.COLLECTION_META` gives one (MageFood), or the `LOADING_ITEM` placeholder. Two places watch for the real name with a temporary `GET_ITEM_INFO_RECEIVED` handler and their own pending set: the Dispensed Items tree (`Options-Dispensed-Items.lua`, `ns.IsItemNamePending`; rebuilds since a name can change sort order) and the trade status line (`StatusItemName` in `Trade-Status.lua`, `ns.IsTradeStatusNamePending`; repaints).
- The mini-map menu's Dispense Report rows are item links; Menu-Kit draws its loading text (handed over in `Kit.SetText`) for an uncached one and redraws every open menu when it arrives.

Inventory cache (`Inventory-Scanner.lua`):

- `inventory` is rebuilt by every scan; `fillBaseline` is replaced only by the fill's own `ns.ScanInventory`. A display read mid-trade (macro, broadcast, mini-map hover) rebuilds `inventory` without making the fill's next bag update read "no change".
- `ScanInventoryForDisplay` coalesces display reads to one bag walk per frame (`GetTime` is constant within a frame). Trade paths always scan fresh.

Group Spares caches its composed offer (`cachedOffer`); see Group Spares.

### Trade Side Panel and Conjure Buttons

- `Features/Trade-UI.lua`: a window on Menu-Kit's plate (`Kit.AddPlate`, `Kit.AddWindowHeader`, `Kit.AddWindowRow`), parented to `UIParent`, anchored to the right of `TradeFrame` with its strata. Never re-parented into `TradeFrame`. Attached in `OnTradeShow` only when the `TradeWindowPanel` setting is on and `ns.HasItemsForPlayer()`; Dispense off still shows it, since Fill is then the manual path.
- **Trade Window Panel switch**: `TradeWindowPanel` (profile, default on) is a feature switch in `ns.FEATURES` (`Options/Options-Utilities.lua`), so it shows on the General panel and in More Features. Its `apply` calls `ns.SetTradeWindowPanel` (`Dispenser.lua`): off calls `Detach` even mid-trade, on re-attaches beside an open trade with items to give; both refresh the conjure buttons. The automatic fill runs either way.
- Top to bottom: the title (`ADDON_TITLE` alone, a README-Notes exception), Clear (`ns.ClearTrade`), Fill (`ns.FillTrade(true)`), the conjure buttons when they show, the status line, the amounts line under it, then a separator and an Options row that opens the options panel (the menu's foot, a README-Notes exception).
- Clear grays itself while the player's side of the window holds nothing: `ns.RefreshTradeStatus` calls `SetClearEnabled` on every repaint.
- Its height follows what it holds: `Relayout` (from `SetStatusAnchor` and `SetStatus`) re-measures Fill, the conjure holder (`statusAnchor`), the status text, the amounts line when it has text, and the foot. The panel is insecure, so it resizes freely in combat.
- The close button calls `Detach` and `ns.RefreshConjureButtons`: panel and conjure buttons stay hidden until the next `TRADE_SHOW`; the trade itself stays open.
- `ns.TRADE_BUTTON_WIDTH`, `ns.TRADE_BUTTON_HEIGHT`, `ns.TRADE_BUTTON_GAP` and `ns.TRADE_GROUP_GAP` size and space Clear, Fill and the conjure buttons alike.
- `ns.ClearTrade` wipes `placedThisTrade`, so the next pass reads the still-locked cleared slots as in flight and waits.
- **Status line** (`ns.RefreshTradeStatus`, `Trade-Status.lua`): never chat. With items in the window, `TRADE_STATUS_ADDED` over the window's own slots plus the first short note. Empty, `ns.State.Trade.Note` (trade-wide reason, set by `ns.ResetTradeStatus`) else the first `HoldReasons` entry. "First" walks `ns.BUILTIN_ORDER` then sorted user keys, never `pairs()` order. Repaints at the end of each fill pass, on Clear, on a step-aside, on `TRADE_PLAYER_ITEM_CHANGED`, and when a pending name arrives. `SetStatus(text, kind, amountsText)` colors it: `"done"` green (`ON`), `"short"` red (`OFF`), anything else gray (`MUTED`). With items in the window, `amountsText` (`TRADE_STATUS_AMOUNTS`) names the amounts column the fill read (`ns.GetAmountColumn`, its heading via `AMOUNT_COLUMN_KEYS`) and the partner's class, in gray on the next line; otherwise nil clears it.
- **Conjure buttons** (`Conjure-Buttons.lua`): one `SecureActionButtonTemplate` per built-in collection the player knows a spell for.
    - `ns.GetConjureSpell(key, partnerLevel)`: best known rank whose item the partner can use; a `Unique` collection skips a tier already carried; else the lowest known rank (second return `true`). The choice goes to `ns.conjureChoices` for the tooltip and the report.
    - `spell` attribute is the spell ID; the label is `C_Spell.GetSpellName`, and an unloaded name hides that button.
    - Registered `"AnyUp", "AnyDown"`: a single-stroke registration never fires when `ActionButtonUseKeyDown` picks the other stroke (seen on TBC Anniversary).
    - The holder is parented to `UIParent` and **positioned by screen coordinates** under Fill (`PlaceHolder`, scale-corrected), never anchored to it. Its `OnUpdate` follows the trade window out of combat. When Fill has no position yet (anchored this frame), `ns.RefreshConjureButtons` retries next frame via `C_Timer.After(0, ...)`.
    - It sits inside the panel's plate, so its frame level is set above the panel's each time it shows.
    - Shown only beside a showing trade panel with `ConjureButtons` and `Dispense` both on. The status line re-anchors under the holder (`SetStatusAnchor`) while it shows, which also grows the panel around it.

### Conjure During a Trade

Conjured items land as small partial stacks, and shaping can't invent items, so a mid-trade cast would show nothing until casts piled up. Instead (`Dispenser.lua`):

- `OnSpellcastSucceeded` (player-filtered, trade open, out of combat) → `WatchConjure` snapshots every slot holding one of `ns.SPELL_TO_ITEMS[spellId]` into `conjureWatch`.
- The next `BAG_UPDATE` → `PlaceConjured` offers each unlocked watched slot that grew or appeared, then wipes the watch.
- The conjured slot bypasses reserve, session cap and per-class counts: casting into an open trade is the instruction. After a step-aside it doesn't (`steppedAside` holds every unforced pass).
- `FillTrade` won't shape while `conjureWatch` is armed: a split or merge makes a slot appear or grow, which `PlaceConjured` would hand over as a cast. That's why `conjureWatch` is declared at the top of the file.
- A stack already in the window may not take merged items, so long casting can use up the six trade slots; a full window ends the pass.
- Mists: Conjure Refreshment carries the top rank, so the watch looks for the level-90 items; a lower-level mage's mid-trade conjure isn't placed by the cast (see `Data/Mists/Collections-Mists.lua`).

### Bag Moves and Stack Shaping

`Features/Bag-Moves.lua` holds the only bag writes; `Features/Stack-Shaping.lua` decides which to make for the fill.

- Rules for every move: never against a locked slot, never leave an item on the cursor (a stranded cursor makes the next split fail with "Couldn't split those items"). No move reports that it landed; the caller re-scans on the following bag update.
- Empty slots are found by `C_Container.GetContainerItemInfo` returning nil, not by free-slot counts or a nil item link.
- `ns.MergeSlots` / `ns.MergePartials`: pickup src, pickup dst, pickup src again to return a remainder, `ClearCursor`. `MergePartials` pairs smallest onto largest without reusing a slot, so one pass halves the loose slots; it re-reads the cursor before every merge.
- Portioning is two primitives: `ns.SplitToCursor` then `ns.StowCursorItem`, only ever paired, inside `PortionIntoBag`. The portion lands in a bag and the next pass places it whole; it never goes cursor-to-trade, because nothing can read the cursor's count. `SplitToCursor` refuses before touching anything (locked source, whole-stack split, occupied cursor) and returns false only when nothing reached the cursor. `StowCursorItem` tries every empty slot (profession bags refuse silently), skipping one dropped into within `STOW_SETTLE`.
- `ns.ShapeStack(configId, loose, want)` tries, cheapest first: an exact pair merge; split from the smallest slot larger than `want`; else merge partials and look again next pass.
- Four brakes, all reset on `TRADE_SHOW` (`ns.ResetShaping`), because each move's bag update re-enters the fill and a bouncing move would loop forever:
    - `lastShape[configId]`: loose counts unchanged after a move's settle window means it bounced; one bounce ends shaping for that item this trade. A refused split does the same.
    - `shapeSettling[configId]` (`SHAPE_SETTLE`): a move gets time to land before the item is reshaped, handed over loose, or judged bounced. Forever can take several bag updates to land a split. `ScheduleSettleCheck` runs one more pass when the window closes.
    - `MAX_MOVES_PER_ITEM` and `MAX_MOVES_PER_TRADE`.
- **Post-trade restack** (`RestackPass`): exists because the fill leaves remainders behind and conjured items land in a fresh slot every cast, which the game never merges. Runs only from `TRADE_CLOSED`, after `RESTACK_SETTLE`, and chains another pass only if it merged something (`RESTACK_MAX_PASSES` is a backstop). Scope: built-in collection items and user-added IDs only; full stacks, non-stackers and uncached stack sizes are skipped. `CanRestack` abandons on `Dispense` or `RestackBags` off, combat, a trade open, or anything on the cursor. Ticking `RestackBags` on doesn't kick a pass.

### Session Ledger

- `Features/Session-Ledger.lua`: `sessionGiven[configKey][partnerKey]`, never saved; a reload resets every budget. That is what "session" means.
- `ns.TradePartnerKey` is captured into `ns.State.Trade.Partner` at `TRADE_SHOW`, because `UnitName("NPC")` is gone by `TRADE_CLOSED`.
- `TRADE_ACCEPT_UPDATE` snapshots `CountOffered()` when the **player** accepts; `OnTradeClosed` credits it. Waiting for both sides misses the case where the partner accepted first: the trade completes with no `(1, 1)` update, so nothing would be credited.
- A trade that fails after the player accepted is still credited (errs toward giving less).
- Every control that changes how much of an item goes out calls `ns.ResetSessionLedger(configKey)`, so a raised cap takes effect now.

### Group Spares

`Features/Group-Spares.lua` puts what a player would hand over on their unit tooltip: party and raid members, and always the player themselves.

- **What travels**: `ns.BuildTooltipSnapshot` (`Inventory-Scanner.lua`): net of reserve, gated by `Distribute` and the player-class filter, so the tooltip never advertises what the fill would refuse. `GuildiesOnly` and per-class counts are deliberately not applied (they're about one trade's partner). A collection reports its best rank on hand; bound copies of user items don't count.
- `ComposeOffer` returns empty with `Dispense` off. `BuildOffer` caches it in `cachedOffer` (unit tooltips rebuild about five times a second); `ScheduleBroadcast` is the only place it is dropped, ahead of its debounce early-out.
- **Wire**: `<chunk>/<total>|<itemId>:<count>[:0];...` on `ns.ADDON_MESSAGE_PREFIX`, `:0` when quantity is switched off, plus `H:<rank>[:0]` for a warlock (none where `ns.HEALTHSTONE_TALENT_SPELLS` is empty, Mists). Chunked to `ns.CHAT_MESSAGE_MAX_LENGTH` less header room. Chunk 1 resets the sender's buffer.
- **When**: debounced (`BROADCAST_DEBOUNCE`) off `BAG_UPDATE_DELAYED`, `GROUP_ROSTER_UPDATE`, `PLAYER_ENTERING_WORLD`, `SPELLS_CHANGED` and `ns.RefreshGroupSpares`. Never ungrouped, never in combat. With `ShowInventoryTooltips` or `ShareInventory` off it sends one empty offer to clear the group.
- An unchanged payload on the same channel isn't resent (`lastBroadcast`, `lastChannel`). The client throttles addon traffic. `GROUP_ROSTER_UPDATE` and `ns.RefreshGroupSpares` clear `lastBroadcast` to force a send.
- **Receive**: only `PARTY`, `RAID`, `INSTANCE_CHAT`. `receivedSpares` is runtime only and pruned to the roster.
- **Keys**: `Name-Realm`, matching `CHAT_MSG_ADDON`'s sender. `UnitKey` fills a missing realm from `GetNormalizedRealmName`, falling back to `GetRealmName` (nil during a loading screen), and strips spaces, hyphens and periods. The prune walks real unit tokens (`RosterKeys`), so the feature rests on one assumption: `UnitKey`'s output matches the sender spelling. A mismatch is silent; the Inventory Tooltips report flags `no roster match`.
- **Healthstone row**: before Wrath, a stone made at 0, 1 or 2 points of Improved Healthstone is a different unique item, so a raid coordinates on the rank. A warlock always gets a talent row (rank = highest of `ns.HEALTHSTONE_TALENT_SPELLS` known, locale-independent), named by `C_Spell.GetSpellName`, with carried healthstones folded into it. The count preference travels with the talent (`TalentShowQuantity`), since a warlock with no stone sends no item.
- **Hook path**: `GameTooltip:HasScript("OnTooltipSetUnit")` picks it. Era and TBC Anniversary hook the script (TBC ships `TooltipDataProcessor`, but its `GameTooltip` never passes through it). Forever has no such script (hooking it throws and kills the rest of login) and uses a Unit post-call gated to `GameTooltip`. Recorded in `ns.unitTooltipPath`.
- Header: the house tooltip header, a double line with `TOOLTIP_OPEN_TRADE` gold (`TITLE`) on the left and `ADDON_SHORT_NAME` gray (`MUTED`) on the right; rows sit under it indented by `ROW_INDENT` and keep item quality color.
- The block's rows come from `ns.BuildOpenTradeTooltipRows`, which the unit tooltip and the Inventory Tooltips panel's Example (`ns.BuildOwnOpenTradeRows`, the player's own offer) share, so the two can't drift apart.

### Bag Item Tooltips

- `Features/Item-Tooltips.lua` adds one block under a blank spacer, when the item has a config key (`ns.GetItemConfigKey`) and is active for the player's class, gated on `Dispense` and `ShowBagTooltips`: the same house header as Group Spares (`TOOLTIP_WILL_DISPENSE` gold left, `ADDON_SHORT_NAME` gray right), a `TOOLTIP_TO_GIVE` row (carried count less the reserve), and a `TOOLTIP_RESERVE` row when the reserve is above zero.
- The reserve follows the fill's rule (`ReserveFor`): always for a user item, but for a collection only on the top rank carried (`IsTopRankCarried` reads the bags), since the reserve guards only that rank.
- `ns.BuildBagTooltipRows` is the same builder, shared with the Inventory Tooltips panel's Example (`BagExampleRows` picks the top carried rank of the first built-in that earns a block).
- Path picked by `GameTooltip:HasScript("OnTooltipSetItem")`. Era/TBC: `hooksecurefunc(GameTooltip, "SetBagItem")`, bag-scoped by its own arguments with `ns.LAST_BAG_INDEX`, so it survives replacement bag add-ons. Forever: an Item post-call gated by `GetCarriedBagSlot`. Recorded in `ns.bagTooltipPath`.
- Hooking the setter, not `OnTooltipSetItem`, keeps the line when a tooltip add-on clears and refills. Installed one frame after `PLAYER_LOGIN` so it wraps everyone else's hooks and lands last; it re-`Show()`s the tooltip after adding.

### Mini-map Button and Menu

- `Features/Minimap-Button.lua`: one LDB launcher under `ns.LOCALE_NAME`; LibDBIcon gets `ns.db.profile.minimap`. `OnEnter` → `ns.Menu:Show(self, "hover")`; `OnClick` → `ns.Menu:HandleClick`. `OnLeave` is empty on purpose: the menu closes itself once the cursor leaves.
- `ns:ApplyMinimapButton` is the one show/hide path: `LDBIcon:Refresh` with the current profile's `minimap` table. Called by the General panel's Enable Mini-map Button switch (after writing `minimap.hide`) and by `ns:ApplyProfile`.
- On Camelot and Mainline the icon is fitted by hand rather than `SetButtonIcon`, whose reset errors when another add-on replaced the icon.
- **Menu-Kit** (`Features/Menu-Kit.lua`) is a shared Common-Core kit, checked byte for byte by CI. It reads `ns.PALETTE`, `ns.L`, `ns.db`, `ns.FEATURES`, `ns:OpenOptionsPanel`, and publishes `ns.RefreshMenu`, `ns.IsMenuShown`, `ns.ShowMenu`, `ns.HideMenu`. It adds the menu frame to `UISpecialFrames` (Escape closes it).
- **Clicks**: the kit's `HandleClick` makes Left-Click toggle the menu (opens at once, closes while open). Any other click runs the main entry whose `click` names it, else a `fallback`; this add-on sets neither, so no other click has a job. Nothing happens until `ns.db` exists.
- **`Features/Minimap-Menu.lua`** hands the kit its localized words (`Kit.SetText`) and builds the entries on every render (`BuildMainEntries`): header with `ns.Version`, the Dispense block (`Kit.FeatureBlock`, its Toggle row → `ns.SetDispense` via the Dispense record in `ns.FEATURES`), the Dispense Report, More Features (`Kit.MoreFeatures`: every non-`block` record in `ns.FEATURES`), then the Options row (`Kit.OptionsRow`). `afterChange` calls `ns.RefreshSettings` through a closure.
- **Dispense Report** (README-Notes exception): `ns.BuildAnnouncementSnapshot(true)`, the macro's entries with the reserve *not* subtracted; left out when empty or `Dispense` off. Capped at `Kit.LIST_MAX` rows plus a "N more" note; the count shows only with `IncludeQuantity`.

### Announcement Macro

- No `SendChatMessage` anywhere. `Features/Announcements.lua` keeps one per-character macro, `MACRO_NAME`, in sync; the player fires it. Don't add a send path.
- `SyncMacroState`, via the debounced `ScheduleUpdate` (`UPDATE_DEBOUNCE`) on `BAG_UPDATE_DELAYED`, `GROUP_ROSTER_UPDATE`, `PLAYER_ENTERING_WORLD`, combat end and `ns.RefreshAnnouncementMacro`. Enabled and missing: silent `CreateMacro` in the per-character slot. Enabled and present: `EditMacro` only when the body differs from `lastMacroBody`. Disabled and present: delete and print `CHAT_MACRO_DELETED`. `macroFullWarned` latches the slots-full print until a create succeeds.
- Body source: `BuildAnnouncementParts` (exported as `ns.BuildAnnouncementParts`) from `ns.BuildAnnouncementSnapshot()`, in `ns.BUILTIN_ORDER` then user items by name; it returns one part per item. Empty with `Dispense` off (the macro stays, with an empty body).
- **Two pieces of text**: the list sentence (`ns.GetAnnouncementLead()`, the language row's `lead`, `{items}` marking the list) is always the add-on's; the closing line after it (`ns.db.profile.Announcements.Closing`) is the player's, typed in the Announcements panel. `ComposeBody` puts the list in through a function, so a `%` in an item name can never break the fill, then appends the closing line. An empty closing line lets the list end the line; it never empties the body.
- **Sent format**: channel slash + `ns.TARGET_MARKER` + list sentence + closing line + ` // ` + `ADDON_SHORT_NAME`, wrapped in code (`WrapMessage`) on every client; the saved closing line never holds the marker or sign-off. Branding is always added in code (`BrandedLine` for prints). `ns.GetGroupChatChannel` (instance chat first) is shared with Group Spares.
- **Message language** (`ns.db.profile.messageLanguage`, `Data/Message-Languages.lua`): the language other players read, apart from the UI's. Each `ns.MESSAGE_LANGUAGES` row gives the list sentence, the default closing line and the list's "and" word (`ns.GetAnnouncementAndWord`, passed to `ns.JoinList`). Defaults live in Data, not `Locales/`, because AceLocale loads only the client's own file. `ns.GetMessageLanguage` reads an unknown saved code as English. `ns.SetMessageLanguage` swaps in the new default closing only while the saved one still equals the old language's default.
- `ns.BuildAnnouncementMacroBody(parts, channelSlash, closing)` is a pure builder (the Message Length report measures with it). `FitMacroBody` measures in bytes against `MACRO_BODY_LIMIT` and cuts the list at part boundaries (closing ` ...`), never inside a link, never by comma search; a cut list drops the period right after `{items}` (`ComposeBody`'s `cut`), so it never ends in four dots. A closing line too long even with one item gives way to `ns.GetDefaultClosing()` in the chosen language; the saved one is kept. `ns.IsAnnouncementTooLong` drives the panel's warning row.
- `ns.BuildAnnouncementMessage` (no slash, untruncated, default closing swapped in when too long) feeds the panel's Example (`Kit.SentLine("PARTY", ...)`) and Diagnostics.

### Single Entry Points

- `ns.RefreshGiveaways` (`Utilities.lua`): "what I have to give changed". It refreshes the macro and the group broadcast together.
- `ns.RefreshSettings` (Options-Kit): "a setting changed". `NotifyChange` on every `ns.OPTIONS_REGISTRY` panel, then `ns.RefreshMenu` (a no-op while the menu is closed). Every setter ends here: every feature switch, the Dispensed Items setters, the Announcements setters, the menu's `afterChange`, `ns:ApplyProfile`. The add-on's own code never calls `NotifyChange` directly.
- `ns.SetDispense` (`Dispenser.lua`): the only writer of `Dispense`. It is shared by the Dispense panel, the General panel's Features switch and the menu's Toggle row, and it refreshes giveaways and conjure buttons, then calls `ns.RefreshSettings`.
- `ns.SetAnnouncementsEnabled` (`Announcements.lua`): the same shape for the macro switch, also reached from the menu's More Features row. `ns.SetMessageLanguage` likewise for the language.
- `ns.FEATURES` (`Options-Utilities.lua`): the one list of feature switches, in order. Each record: `store` + `setting` (a dotted path under `ns.db[store]`), `name` (menu label key, no "Enable"; `FEATURE_*` except Dispense's `TAB_DISPENSE`), `caption` and `desc` (the options switch and every tooltip), `apply` (the write and its side effects). Dispense alone is `block = true`; the rest are the menu's More Features rows.

### Options Panels

- Built on Options-Kit (`ns.OptionsKit`): helpers, the grid (`Kit.ROW_WIDTH`; `Kit.TREE_*` for the tree pane), `Kit.RegisterPanel`, `ns:OpenOptionsPanel(key)` routed by the category ID captured at registration, never by display name. `Options.lua` registers in tree order from `ns.RegisterOptionsPanels` at `PLAYER_LOGIN` (Profiles needs `ns.db`) and stores `ns.optionsFrames` (`main`, `categoryID`) for Diagnostic Tools. Diagnostic Tools registers `ns.BuildDiagnosticsOptions` as a builder, so its tabs come and go with the enable toggle.
- Feature switches: `Kit.FeatureSwitch(setting, order)` builds a toggle from its `ns.FEATURES` record, so the copy atop a feature's own panel and the General panel's copy (`Kit.FeatureSwitches`) share caption, tooltip and setter. The setter calls the record's `apply`, then `ns.RefreshSettings`, which repaints the other copy and the menu.
- **Dispensed Items** (`Options-Dispensed-Items.lua`), the one `childGroups = "tree"` panel, rebuilt on every repaint:
    - One flat page per item: built-ins in `ns.BUILTIN_ORDER`, user items by name, Add an Item last, no spacer rows. `Kit.PrepareTree` reopens on `ns.DispensedItemsHome`.
    - Tree rows (32 tall, 18 when the list is too long to fit) come from `Kit.PrepareTree`; the add-on adds nothing of its own.
    - Each item page runs Amounts (the grid, Reserve, Maximum per Player), When to Dispense (Distribute, the class picker three to a row), Who Gets It (Guildies Only, Factor in the Item's Required Level), Tooltip & Macro (Include Quantity), then Remove Item.
    - Arg keys must be strings: user items are `item_<id>` (`EncodeItemKey` / decode).
    - Rows in the tree pane use `PANEL_ROW_WIDTH` (`Kit.TREE_ROW_WIDTH`), not `Kit.ROW_WIDTH`. The pane is narrower, and an overflowing row wraps and strands its caption. A caption/control pair stays flat args, never an inline group, whose narrower content would wrap it.
    - The grid is fixed-width cells inside one `inline` group per row: three 0.45 amount columns, a 0.6 Battleground column (its one-word heading can't wrap, and in game it was cut off at 0.5), and the class column taking the rest of `PANEL_ROW_WIDTH`. Each column's width is on its `SCOPE_COLUMNS` entry. The headings ask for the small font, which didn't show smaller in game. Each cell closes over its scope and class, because inside the group the info path ends at the group's key; `info[1]` is still the item key.
    - Amounts are free-typed item counts: `ns.OptionsParseCount` rounds and clamps to `NUMBER_MAX`; `ns.OptionsValidateCount` rejects non-numbers and enforces 1 for a `Unique` collection's grid and Everyone row.
    - The Everyone row writes all classes in each box's own `set`. AceConfigDialog commits an `input` only on Enter, so a gather-on-click button would see uncommitted boxes.
    - `AmountRow` builds both Reserve and Maximum per Player; the box hides while its toggle is off, and since it sits on the toggle's own row nothing below reflows.
    - `BuildItemPanel` calls `ns.FillBattlegroundCounts` on every build, so opening an older item's page writes its Battleground column once the stack size is known.
    - Distribute's `set` refreshes giveaways; Guildies Only's doesn't (it never changes what's advertised).
    - The Distribute dropdown and the Add an Item picker carry an explicit `sorting`; AceGUI would otherwise sort numeric-looking keys numerically.
    - With `Dispense` off every page leads with `OPTIONS_ITEMS_DISPENSE_OFF` (`Kit.StatusLine`); `ns.SetDispense` repaints when it flips.
    - After add or remove: `ns.RefreshSettings` then `AceConfigDialog:SelectGroup` (new item's page, or `addItem`).
- **Announcements** (`Options-Announcements.lua`): the switch, Send Messages In (`ns.SetMessageLanguage`), the Closing Line row (`Kit.LabelRow` with an `input`), the Too Long warning under the box (`WarningRow`, `ns.IsAnnouncementTooLong` with the bags and channel now), Reset (writes `ns.GetDefaultClosing()`), and the Example, hidden only with the switch off. The box trims on `set`, then refreshes giveaways.
- Every amount box is the kit's number field (`Kit.NUMBER_BOX_WIDGET` at `Kit.NUMBER_WIDTH`). In the grid each sits at the left of its column, a blank cell filling the column out to its heading's width.
- The Dispense panel's Example lines pass `ns.BuildPrintLine`, so they show the exact chat print.
- **Inventory Tooltips** (`Options-Group-Spares.lua`): an Example under each tooltip switch, drawn from the tooltips' own builders (`ns.BuildOwnOpenTradeRows`, `ns.BuildBagTooltipRows`) and joined by `JoinRows`; each hides with its switch off or when the player has nothing that would show.

### Identity Constants

- Folder and packaged name `Water-Dispenser`; in-Lua identity `WaterDispenser` = `ns.LOCALE_NAME` (`Data/Data.lua`). It backs `GetLocale`, the LDB object, the LibDBIcon key, the number-box widget type and the menu frame's name (`ns.LOCALE_NAME .. "Menu"`, which the Display Context report looks up in `UISpecialFrames`). `ns.SAVED_VARIABLES_NAME` spells the saved global once.
- `ADDON_NAME` (the vararg) still keys `C_AddOns.GetAddOnMetadata` (version, flavor) and `ns.OPTIONS_REGISTRY`.
- `Locales/*.lua` repeat the literal (they load before `Data.lua`).
- `ns.ADDON_MESSAGE_PREFIX` shares the spelling but is a separate constant, read by Group Spares' send and receive paths and the event log's `CHAT_MSG_ADDON` gate.
- `ADDON_TITLE` (panel titles, the menu header, the trade panel's title, the LDB label) and `ADDON_SHORT_NAME` (prints through `ns.BuildBrandedLine`, the sent macro, tooltip blocks) are separate locale keys.

### Diagnostic Tools

Diagnostics-Kit (Style Guide → DIAGNOSTIC TOOLS) is the runner, panel, Event Log and every shared report; this add-on's surface is `Diagnostics/Manifests.lua` alone, read by the kit only when a report runs or the panel draws.

- `ns.DIAGNOSTIC_API_CHECKS`: existence and shape checks for every API the add-on reads, the menu's and the step-aside's included (`GetTradeTargetItemLink`, `GameTooltip.SetItemByID`, `UISpecialFrames`, `IsShiftKeyDown`).
- `ns.DIAGNOSTIC_REPORTS_OWN`: Settings tab: Trade & Fill (`ns:BuildTradeFillReport`), Conjure & Restack, Announcement Macro, Inventory Tooltips, Display Context; Localization tab: Message Length. One report per silent failure, so a player pastes only the one matching their problem.
- Reports read through copy-returning getters (`ns.GetFillState`, `ns.GetTradeGates`, `ns.GetShapingState`, `ns.GetConjureButtonsState`, `ns.GetRestackState`, `ns.GetAnnouncementState`, `ns.GetGroupSparesState`) and never change state. They never call `ns.ScanInventory` (it moves `fillBaseline`): Trade & Fill walks the bags itself, and the Announcement report builds its would-be body only with no trade open. Trade & Fill's lockbox scan tooltip has a name of its own (`LOCKBOX_SCAN_TOOLTIP_NAME`), since each scan reads its lines by global name.
- Display Context is the add-on's own (`BuildDisplayContextReport`) and reads the menu through `ns.Menu`, `ns.IsMenuShown`, `ns.FEATURES` and `ns.optionsFrames`, so renaming any of them blanks its lines.
- Message Length (`BuildMessageLengthReport`) builds the longest macro the saved closing line and this client's item names allow, through `ns.BuildAnnouncementMacroBody`, then the default closing when the two differ, and writes no macro.
- Trade & Fill flags a panel hidden mid-trade while `TradeWindowPanel` and an item are on: closed with its close button, or nothing was on at `TRADE_SHOW` (the panel attaches only then). It also lists the `TradeWindowPanel` switch, whether Clear is enabled, and the amounts column.
- Trade & Fill reads amounts through its own `ReadItemCount`, never `ns.GetItemCount`, which writes an older item's Battleground column into the profile; `BattlegroundColumnState` says whether that column is stored yet.
- `ns.DIAGNOSTIC_SPELLS`, `ns.DIAGNOSTIC_NAME_LOOKUPS`, `ns.DIAGNOSTIC_DATA_SOURCES`: built from the data by path, so no ID lives in the diagnostics files. `ns.COLLECTIONS` rows are read by position (`RowField`).
- Event log: `ns.DIAGNOSTIC_EVENT_EXCLUDE` drops `BAG_UPDATE`; the fill writes its own trail through `ns:LogEventNow` (`BAG_UPDATE`, `PLACE`, `SHAPE`, `FILL`, `SPLIT`), each only while logging. `ns.DIAGNOSTIC_MESSAGE_EVENTS` keeps a `GET_ITEM_INFO_RECEIVED` the Dispensed Items tree (`ns.IsItemNamePending`) or the status line (`ns.IsTradeStatusNamePending`) is waiting on, and a `UNIT_SPELLCAST_SUCCEEDED` for a conjure spell; `ns.DIAGNOSTIC_GATED_EVENTS` keeps a `CHAT_MSG_ADDON` only on `ns.ADDON_MESSAGE_PREFIX`.
- `ns.diagnostics` is in-memory, so the panel starts off every login.

## Files That Change Together

- **New built-in collection**: `ns.COLLECTIONS` in every flavor folder's `Collections-<Folder>.lua` (positional `Items` rows read by index in `Features/Utilities.lua` and by `RowField` in `Manifests.lua`); `ns.COLLECTION_META` (`Icon`, `Unique`) and `ns.BUILTIN_ORDER` in `Data/Data.lua`; a block in `ns.DATABASE_DEFAULTS.profile.Items`. Its label, spells, Validate Data rows and name lookups follow automatically.
- **New registered event**: `ns.RegisterEvent` in the owning `Init*`; its API check in `ns.DIAGNOSTIC_API_CHECKS` if it needs a new API. A firehose also goes in `ns.DIAGNOSTIC_MESSAGE_EVENTS` or `ns.DIAGNOSTIC_GATED_EVENTS`, or `ns.DIAGNOSTIC_EVENT_EXCLUDE` + `ns:LogEventNow` in its handler (all in `Diagnostics/Manifests.lua`).
- **New setting**: its key in `ns.DATABASE_DEFAULTS.profile`, its options row, its label and `desc` in every locale. It also needs `ns.RefreshGiveaways()` in `set` if it changes what's on offer or what the macro says. A hand-written `set` ends with `ns.RefreshSettings()`.
- **New feature switch**: a record in `ns.FEATURES` (order there is order on the General panel and in More Features); its `FEATURE_*` name key plus caption and `desc` keys in every locale; `Kit.FeatureSwitch(setting, order)` atop its own panel. The General panel, the menu and the Display Context count pick it up from the list.
- **New per-item field**: each built-in block under `Items` in `Data/Default-Settings.lua`, *and* the literal the Add an Item button writes in `Options/Options-Dispensed-Items.lua`; readers tolerate nil (older user items). A field that changes amounts calls `ns.ResetSessionLedger(key)`.
- **New amounts column**: `SCOPE_COLUMNS` in `Options-Dispensed-Items.lua` (and the Add an Item literal), `ns.GetAmountColumn` in `Features/Utilities.lua`, `AMOUNT_COLUMN_KEYS` in `Trade-Status.lua`, an `OPTIONS_SCOPE_*` key in every locale, and `ReadItemCount` in `Manifests.lua` if it needs a fallback like Battleground's.
- **New class (a later expansion's)**: `LATER_CLASSES` in `Data/Data.lua`, `ns.CLASS_COLORS`, `CountsFor`'s argument list and its `IN_FLAVOR` gate plus every column comment in `Data/Default-Settings.lua`.
- **Tooltip block shape**: the builder only (`ns.BuildOpenTradeTooltipRows` in `Group-Spares.lua`, `BuildRows` in `Item-Tooltips.lua`); the Inventory Tooltips panel's Examples follow.
- **New `Distribute` mode**: `ns.DISTRIBUTE_MODES`, `ns.IsItemDistributableNow`, and an `OPTIONS_ITEM_DISTRIBUTE_<MODE>` key (looked up by composed name).
- **New message language**: a row in `ns.MESSAGE_LANGUAGES` (`Data/Message-Languages.lua`) in the master locale order: its `lead` holding `{items}`, its `closing`, its `andWord`.
- **Announcement format**: `AnnouncementPrefix` / `AnnouncementSuffix` / `ComposeBody` / `WrapMessage` / `FitMacroBody` in `Announcements.lua`; the Announcement and Message Length reports in `Manifests.lua`.
- **Trade panel layout**: the sizes and gaps at the top of `Features/Trade-UI.lua` (`ns.TRADE_BUTTON_*`, `ns.TRADE_GROUP_GAP`), read by `PlaceHolder`, `CreateButtons` and `ns.RefreshConjureButtons` in `Conjure-Buttons.lua`; anything added to the panel also goes in `Relayout`, or the window won't grow to hold it.
- **Lockbox detection**: `IsLockedBagItem` in `Dispenser.lua` and the Trade & Fill report's scan (`ReadsLocked`) in `Manifests.lua` read the same `LOCKED` line.
- **Wire format**: `EncodeOffer` and `DecodeInto` in `Group-Spares.lua`, together; a format or prefix change splits groups across releases.

## Saved Variables

- `WaterDispenserDB` (`ns.SAVED_VARIABLES_NAME`): the whole configuration, via AceDB-3.0 in `SetupDatabase` at `PLAYER_LOGIN`.
- **Model: Simple.** One shared `"Default"` profile; everything in `ns.db.profile`, `ns.db.global` unused. Nothing stored differs by character, so a new setting is a profile key. **Reset Profile clears everything**: mini-map position, every per-item amount, every user-added item, the message language and the player's closing line.
- `PruneOtherClientCharacters` runs right after `AceDB:New` (Style Guide → SAVED VARIABLES → Other-Client Characters).
- `ns:ApplyProfile` (on `OnProfileChanged` / `OnProfileReset` / `OnProfileCopied`) re-stamps collection meta, refreshes giveaways and conjure buttons, re-points LibDBIcon at the new `minimap` table through `ns:ApplyMinimapButton` (LibDBIcon keeps the table it was registered with), then `ns.RefreshSettings` repaints every panel and the open menu.
- **No default-list seeding.** The three built-ins are AceDB table defaults, physically copied into the profile when first read. `ns.RefreshCollectionMeta` reads each (re-stamping `NoRemove`), which is what puts them in `FillTrade`'s `pairs()` walk; don't make that a lazy metatable. User items get no AceDB defaults. Nothing refills on empty.
- `Items` is keyed by collection name (built-ins) or numeric item ID (user items). No name or icon is stored.
- Each item's amounts are four per-class tables, `Solo`, `Group`, `Raid` and `Battleground`. Only classes in this flavor's `ns.CLASSES` get a default amount. `Battleground` is never in the defaults: it is written into the profile by `ns.FillBattlegroundCounts` (see Main Pipeline), lazily and untagged, and kept from then on.
- `PlayerClasses` stores an unchecked class as explicit `false`; a missing key would be re-supplied from the built-in default.
- `Distribute` strings are saved format; every read goes through `ns.NormalizeDistribute`, which folds retired `"Group"` / `"Raid"` (or anything unknown) to `"Always"` without rewriting the file.
- `messageLanguage` is a locale code, read through `ns.GetMessageLanguage`; `Announcements.Closing` is the player's closing line, its default the English one. The list sentence is never saved.

### Migration Chain

Both run in `SetupDatabase` (`Features/Core.lua`) on the raw saved table, before `AceDB:New` fills defaults, in this order:

- `MigrateAnnouncementClosing` (remove after 2027-03-13): the retired `Announcements.Message` box (with its `{items}`, `{water}`, `{food}` tokens) is nilled, since old wording can't be split into list and closing. A profile sending in another language with no `Closing` gets that language's default closing; an English one falls back to the AceDB default.
- `MigrateMessageLanguage` (remove after 2027-01-10): each profile with the macro on and no `messageLanguage` gets the client's locale (when listed and not English), and that language's default closing where none was saved. Stamps `messageLanguageMigrated` at the saved table's root (`ns.db.sv`), outside any profile, so it runs once per account and a later pick of English sticks.

## Pitfalls & Why

- **Anchoring the conjure holder to Fill**: a protected frame anchored to another protects that frame, and with it the trade panel and `TradeFrame`. Position by screen coordinates (`PlaceHolder`).
- **Registering a secure button for one click stroke**: never fires when `ActionButtonUseKeyDown` picks the other. Keep `"AnyUp", "AnyDown"`.
- **Resolving the options category by display name**: works on Classic Era only (no `C_SettingsUtil.OpenSettingsPanel`), nil elsewhere. Route by the captured `categoryID`.
- **Registering a `UNIT_*` event unfiltered**: wakes the dispatcher for every nearby unit and floods the log. Pass unit tokens; the first registration fixes the filter.
- **Queueing a fill for combat end**: deliberately absent. The trade window won't survive the fight.
- **Acting from behind a hidden control**: a sub-option hides with its master, so its code must read the master too: `Broadcast` reads `ShowInventoryTooltips` with `ShareInventory`, `CanRestack` reads `Dispense` with `RestackBags`, `OfferLockbox` reads `Dispense` with `LockboxForRogues`, the conjure buttons read `Dispense`.
- **Applying `GuildiesOnly` to an advertising surface**: there's no partner until a trade opens, so it would hide the item from everyone. Keep it in `FillTrade`.
- **Reading `Distribute` raw**: retired values match nothing. Use `ns.NormalizeDistribute` / `ns.IsItemDistributableNow`.
- **Changing the offer without dropping `cachedOffer`**: the player's own tooltip goes stale. Route through `ns.RefreshGiveaways`.
- **Reading an amount field directly**: a disabled reserve or cap would apply. Use `ns.GetItemReserve` / `ns.GetItemSessionCap`.
- **Reading a per-class count as `itemConfig[column][class]`**: an older item has no `Battleground` table, so a battleground trade would give nothing. Use `ns.GetItemCount`.
- **Calling `ns.GetItemCount` or `ns.FillBattlegroundCounts` from a report**: both can write the saved profile. Diagnostics reads through `ReadItemCount` instead.
- **Treating an arena as a battleground**: `ns.IsInBattleground` checks the `"pvp"` instance type only; an arena trade reads `Solo`, `Group` or `Raid` like anywhere else.
- **Adding a class amount to the defaults without the `IN_FLAVOR` gate**: every profile on an older flavor would store an amount for a class it can't make, and the grid would show it.
- **Building a tooltip Example by hand**: it drifts from the real tooltip. The Inventory Tooltips panel's Examples call the tooltips' own builders.
- **Re-gating the collection rank cap on `FactorLevel`**: the cap is intrinsic for built-ins; `FactorLevel` is for single-rank user items.
- **Counting in stacks**: every number in config and the fill is individual items.
- **Reading the cursor's count, or placing straight from a split**: `GetCursorInfo` never gives the amount and the source slot hasn't updated by the next line. Portion into a bag; the next scan says what landed.
- **Retrying a split that "looks" refused**: the cursor can read empty in the frame a good split is issued; asking again hits a locked slot and shows "Couldn't split those items". Only `SplitToCursor`'s nothing-on-cursor return is a refusal.
- **Taking an item back out of a trade slot to correct a fill**: `ClickTradeButton` is a round trip; "place, check, pull back" strands it on the cursor. Verify before placing (`PlaceStack`). The step-aside's take-back is the one deliberate exception: it clears the cursor around each click and wipes `placedThisTrade`.
- **Trusting the trade API right after placing**: the slot-lock bag update arrives before the acknowledgement. Keep `placedThisTrade` and its lock-based pruning.
- **Counting a locked slot as available**: it's in the window or mid-move; counting it double-counts and "placing" it is a silent no-op.
- **Placing a loose slot because it fits**: puts the remainder in a second trade slot. Full or exact only; shape the rest.
- **Moving bag items from a bag-update handler without checking the cursor**: picking up locks a slot and fires a bag update, so the handler runs while the player is dragging.
- **Driving the restack off bag updates**: merges stacks the player just built by hand and takes manual splits off the cursor. `TRADE_CLOSED` only.
- **Dropping a move brake**: a bouncing move re-enters the fill forever. Keep `lastShape`, `shapeSettling` and both move ceilings.
- **Leaving `ns.State.MissingStack` set between trades**: a hidden auto-fill path past a declined `OnTradeShow`.
- **Letting an unforced pass run after a step-aside**: the next bag update or conjure puts the items straight back in front of a partner who is buying. Only Fill clears `steppedAside`.
- **Counting the partner's slot 7 as an item put in**: it's their Will not be traded slot; the step-aside checks `MAX_TRADABLE_ITEMS` slots only.
- **Detecting a lockbox by item ID or item API**: none reports locked, and an opened copy of the same item isn't. Read the tooltip's `LOCKED` line.
- **Crediting the session ledger on a both-sides accept**: the partner-first case completes with no `(1, 1)` update.
- **Expecting a button to read a text box**: AceConfigDialog commits `input` only on Enter. Typed values must act in their own `set`.
- **A `select` keyed by ID with no `sorting`**: AceGUI sorts numeric-looking keys as numbers.
- **Hooking `OnTooltipSetUnit` / `OnTooltipSetItem` on Forever**: the script doesn't exist and the hook throws, killing the rest of login. Test `HasScript`, never `TooltipDataProcessor`'s presence (TBC ships it but `GameTooltip` ignores it).
- **Spelling a groupmate's key a second way**: Group Spares depends on `UnitKey` matching `CHAT_MSG_ADDON`'s sender spelling; any self-spelled lookup adds a silent failure.
- **Deriving the locale, LibDBIcon key or prefix from `ADDON_NAME`**: wrong spelling (`Water-Dispenser`). Use `ns.LOCALE_NAME` / `ns.ADDON_MESSAGE_PREFIX`.
- **Mixing `ADDON_TITLE` and `ADDON_SHORT_NAME`**: identical text in every locale today, so a wrong key goes unnoticed until a locale shortens one. Prints lead with the Short Name (`ns.BuildBrandedLine`).
- **Filling `{items}` with a `string.gsub` replacement string**: a `%` in an item name breaks the fill. `ComposeBody` passes a function.
- **Putting an announcement default in `Locales/`**: AceLocale loads only the client's own file, so an English client announcing in German would have no German text. Defaults live in `ns.MESSAGE_LANGUAGES`.
- **Using the UI's "and" in the announcement**: the list goes out in the message language. Pass `ns.GetAnnouncementAndWord()` to `ns.JoinList`; the status line keeps the UI's.
- **Overwriting `Announcements.Closing` on a language change**: the player's own wording would be lost. `ns.SetMessageLanguage` swaps only a still-default closing.
- **Truncating the closing line instead of the list**: a cut can break a link. `FitMacroBody` drops whole list parts; a closing line that can't fit one item falls back to the default closing, keeping what was typed.
- **Saving the list sentence, or letting the player edit it**: it carries `{items}` and comes from `ns.MESSAGE_LANGUAGES` every time; only the closing line is the player's.
- **Moving `Data/Message-Languages.lua` after `Default-Settings.lua`**: the defaults table calls `ns.GetDefaultClosing` at load.
- **Adding to the trade panel without `Relayout`**: the window's height is computed, not anchored, so a new row draws past the plate.
- **Expecting the trade panel back after its close button**: it stays hidden, conjure buttons too, until the next `TRADE_SHOW`. Fill and Clear aren't reachable meanwhile.
- **Measuring the macro body in characters**: always bytes (`#body`); ruRU is the widest. Truncate only at part boundaries.
- **Renaming `MACRO_NAME` past 16 characters**: the client silently truncates it.
- **Writing a setting without `ns.RefreshSettings`**: the open menu and the other copy of a feature switch keep showing the old value until something else redraws them.
- **Calling `NotifyChange` directly**: misses the menu. Go through `ns.RefreshSettings`.
- **Calling `ns.RefreshSettings` or `ns:OpenOptionsPanel` at Features file scope**: Options-Kit hasn't loaded. Look them up at call time.
- **Editing `Features/Menu-Kit.lua`, `Options/Options-Kit.lua` or `Diagnostics/Diagnostics-Kit.lua`**: CI fails the add-on on any byte that differs from Common-Core's kit. Change the add-on side (`Minimap-Menu.lua`, the panels, `Manifests.lua`); a kit change goes to Common-Core.
- **Filling in the LDB object's empty `OnLeave`**: deliberate. The menu closes itself after the cursor has left both button and menu for its close delay, so the cursor can cross from one to the other.
- **Giving the button a click outside the menu's entries**: the kit's `HandleClick` finds a click by the entry that names it, so the menu's click labels and the button's behavior stay one. Left-Click belongs to the kit (it toggles the menu).
- **Mixing a feature's `name` and `caption`**: `name` is the menu's compact label, `caption` the "Enable …" options switch and every tooltip title.
- **Calling a legacy global**: Forever lacks them; `C_Item`, `C_Spell`, `C_Container`, `C_AddOns` are called directly. Item stats and tooltip text, which need a per-client fallback, are read only by Diagnostics-Kit, which resolves them itself.
- **Translated words for game names**: never in `Locales/`, except a collection's `NameKey` (Conjured Food, a README-Notes exception). Collection labels come from `ns.COLLECTION_NAME_ITEM_ID`, conjure labels from `C_Spell.GetSpellName`, classes from `ns.GetClassName`. Language names in `ns.MESSAGE_LANGUAGES` are each in their own language, never translated.

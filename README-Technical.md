# Water Dispenser // Technical Reference

> Code map for working on Water Dispenser: where things live, how they connect, and the traps. Where this and the code disagree, the code wins.

## File Map

```text
Water-Dispenser/
├── .github/
│   ├── ISSUE_TEMPLATE/                config.yml per add-on; defect.yml, request.yml shared copies
│   └── workflows/
│       ├── ci.yml                     Calls Common-Core: shared-file, kit, syntax, luacheck and StyLua checks
│       ├── issue-labels.yml           Calls Common-Core: fills in missing issue labels
│       └── package.yml                Calls Common-Core: library refresh, then CurseForge and Wago upload on a tag
├── .gitattributes, .gitignore         Shared Common-Core copies
├── .luacheckrc                        Lint config
├── .pkgmeta                           Externals; ignore list also strips Data/Wrath, Data/Mainline
├── Water-Dispenser_Vanilla.toc        Classic Era; loads Data/Vanilla and Data/Discovery
├── Water-Dispenser_TBC.toc            TBC Anniversary
├── Water-Dispenser_Camelot.toc        WoW Forever
├── Water-Dispenser_Mists.toc          MoP Classic; untested in game
├── Data/
│   ├── Flavor.lua                     ns.FLAVOR from the TOC, ns.IS_DISCOVERY, ns.DATA_FOLDER
│   ├── Data.lua                       Locale init, identity constants, registry names, palette, classes, collection meta
│   ├── Default-Settings.lua           ns.DATABASE_DEFAULTS, profile scope only
│   └── {Vanilla,Discovery,TBC,Camelot,Mists,Wrath,Mainline}/Collections-{Folder}.lua
│                                      ns.COLLECTIONS + ns.HEALTHSTONE_TALENT_SPELLS; Wrath and Mainline are forward-prep, no TOC loads them
├── Diagnostics/                       Copied framework; Manifests.lua is this add-on's part
├── Features/
│   ├── Core.lua                       ns.State, version, event dispatcher, AceDB setup, other-client prune, login sequence
│   ├── Utilities.lua                  Combat and hidden-value guards, colors, collection reverse-lookups, amount readers, item gates
│   ├── Announcements.lua              Branded print lines (ns:PrintMessage), group-channel resolver, the "- Dispenser" macro
│   ├── Inventory-Scanner.lua          Bag scan and cache, rank pickers, macro and tooltip snapshots
│   ├── Bag-Moves.lua                  The only bag writes: merge, split, stow, post-trade restack
│   ├── Session-Ledger.lua             Per-partner session totals, partner key, cap-notice latch
│   ├── Trade-Status.lua               The trade panel's status line
│   ├── Stack-Shaping.lua              ns.ShapeStack, move ceilings, bounce check, settle window
│   ├── Dispenser.lua                  The fill, lockbox for rogues, mid-trade conjure placement, trade events, ns.SetDispense
│   ├── Trade-UI.lua                   Clear and Fill buttons and status line beside the trade window
│   ├── Conjure-Buttons.lua            Secure conjure buttons under Fill, ranked for the partner
│   ├── Group-Spares.lua               Addon-message broadcast of the offer, unit-tooltip block
│   ├── Item-Tooltips.lua              The bag-item tooltip line
│   ├── Menu-Kit.lua                   Shared Common-Core kit, never edited here
│   ├── Minimap-Menu.lua               What the mini-map menu holds
│   └── Minimap-Button.lua             LDB launcher handing hover and clicks to the menu
├── Includes/
│   ├── Images/                        Menu-Arrow.tga and Menu-Plate.tga (Menu-Kit), Water-Dispenser.tga (TOC icon)
│   └── Libraries/                     Vendored; refreshed from .pkgmeta on every tag
├── Locales/                           enUS.lua source; deDE esES esMX frFR itIT koKR ptBR ruRU zhCN zhTW
├── Options/
│   ├── Options-Kit.lua                Shared Common-Core kit, never edited here
│   ├── Options-Utilities.lua          Kit strings, ns.FEATURES, the Apply number-box widget, count parse/validate
│   ├── Options-General.lua            Root panel; Features section from ns.FEATURES
│   ├── Options-Dispenser.lua          Dispense switch and sub-toggles, Combat section
│   ├── Options-Dispensed-Items.lua    Item tree: per-class grid, amounts, gates, Add an Item
│   ├── Options-Announcements.lua      Macro switch and live preview
│   ├── Options-Group-Spares.lua       Inventory Tooltips panel
│   ├── Options-Profiles.lua           Stock AceDBOptions-3.0 table
│   ├── Options-Feedback-Support.lua
│   └── Options.lua                    Panel registration, /wd
├── LICENSE
└── README.md, README-Notes.md, README-Technical.md, README-Testing.md
```

- No `Tests/`, so CI runs no offline tests. The TOCs differ only in `## Interface`, `## X-Flavor` and their flavor-folder lines.
- `Diagnostics/Locale-Reports.lua` is the retired name of `Localization-Reports.lua`; don't bring it back.

## Architecture

### Load Order

- `Locales → Data → Features → Diagnostics → Options`, `Diagnostics/Options-Diagnostics.lua` just before `Options.lua`.
- `Data/Flavor.lua` first: on the Vanilla TOC the Vanilla and Discovery files both load and each returns early on `ns.IS_DISCOVERY`.
- Flavor data before `Features/Utilities.lua` and `Conjure-Buttons.lua`, which build lookups (`ns.ITEM_TO_COLLECTION`, `ns.SPELL_TO_ITEMS`, `ns.COLLECTION_NAME_ITEM_ID`, `RANKS`) at file scope.
- `Options-Kit.lua` loads after every Features file, so `ns.RefreshSettings` and `ns:OpenOptionsPanel` don't exist at Features file scope: `Minimap-Menu.lua` wraps `afterChange` in a closure for that reason. `ns.FEATURES` (`Options-Utilities.lua`) is read only when the menu builds.
- Nothing touches `ns.db` at file scope; all of it starts from the `PLAYER_LOGIN` handler in `Features/Core.lua`.

### Event Loop

- One hidden frame in `Core.lua`; modules register through `ns.RegisterEvent(event, handler, ...units)`. Handlers run in registration order = the `Init*` order in the `PLAYER_LOGIN` handler. Conjure Buttons' `TRADE_SHOW` must follow the dispenser's (it attaches the panel); Bag Moves' `TRADE_CLOSED` must follow the dispenser's (it clears `ns.State.Trade.Active`).
- Registration is `pcall`-guarded; the name joins `ns.EVENT_NAMES` first, so the Event Registration probe still reports an invalid one. Unit tokens switch to `RegisterUnitEvent`, filter fixed by the first registration.
- `ns.UnregisterEvent` releases the frame registration once no handler is left. `GET_ITEM_INFO_RECEIVED` is registered only while a Loading name is pending (Dispensed Items tree, trade status line). Menu-Kit watches it on a frame of its own, outside `ns.EVENT_NAMES`.
- No `PLAYER_REGEN_DISABLED` handler: protected paths check `ns.IsInCombat()` when they run. `LEARNED_SPELL_IN_TAB` is deliberately absent (redundant with `SPELLS_CHANGED`, invalid on TBC Anniversary).

### Combat Lockdown

- **Refused, never queued:** `ns.FillTrade` / `ns.ClearTrade` (print `CHAT_COMBAT_BLOCKED` with `CombatNotifications`; a trade window doesn't survive a fight), the conjure watch in `OnBagUpdate`, the post-trade restack (`CanRestack`), `ns:OpenOptionsPanel` (kit's Combat Guard), the unit-tooltip block.
- **Deferred to `PLAYER_REGEN_ENABLED`:** Conjure Buttons (`pendingHide`; ranks, attributes, visibility and position change only out of combat), Announcements (`pendingCombatUpdate`), Group Spares (`broadcastHeldForCombat`; `rosterChangedInCombat`, because Forever can hide roster names in combat and a prune then drops real groupmates).
- **Hidden values (Forever):** `ns.IsSecretValue` before use in `OnSpellcastSucceeded`, `OnAddonMessage`, `UnitKey`, the unit-tooltip hook and the event log.
- The trade side panel is insecure and parented to `UIParent`: no combat handling.

### Main Pipeline: Scan → Resolve → Fill

`ns.FillTrade(forced)` in `Dispenser.lua`, re-entered by every relevant bag update.

- **Entry.** `OnTradeShow` decides the automatic fill (stand-downs write a `TRADE_STATUS_*` note, not chat: `Dispense` off, the partner's `DispenseSolo/Group/Raid` off, `HoldForMasterLoot` as master looter in an instance). Fill (`forced`) bypasses that. In `FillTrade`: no trade, combat, or anything on the cursor (sets `ns.State.MissingStack` so the next drop re-runs) ends the pass.
- **Lockbox first** (`OfferLockbox`): partner is a rogue and `Dispense` + `LockboxForRogues` on → the first bag item whose tooltip shows the client's `LOCKED` line goes into the Will not be traded slot (`TRADE_ENCHANT_SLOT`), so it never changes hands. One pass per trade (`lockboxDone`); a lift that didn't take is retried next pass. It runs inside `FillTrade`, so a stood-down automatic fill offers no lockbox until Fill is pressed.
- **Scan** (`ns.ScanInventory`): every occupied carried slot, collection items tagged via `ns.ITEM_TO_COLLECTION`. Returns true only when changed versus `fillBaseline` (a lock change counts); non-forced passes stop on no change.
- **Resolve** per `ns.db.profile.Items` entry: `ns.IsItemActiveForPlayer`, `ns.IsItemDistributableNow` (where the player is), `ns.IsItemAllowedForPartner` (`GuildiesOnly`). Target = the partner's class count in the scope `PickScope` picks, minus what's in the window, clamped by the session cap. Built-ins cascade over `ns.UsableRankEntries` (partner-level cap intrinsic; `FactorLevel` is for user items only); the reserve guards only the player's top rank. Unknown partner level → player's level + 10.
- **Fill.** "In the window" = per key, the larger of `CountOffered` (lags a server round trip) and `PendingOffer` (`placedThisTrade`, pruned of unlocked slots). Locked slots are never candidates; extra locked slots mean moves in flight (`inFlight`, wait). Whole slots go in only when full or exactly owed (`PlaceStack` verifies before lifting). Still short → `ns.ShapeStack` builds an exact slot for the next pass. Short after that → `ns.State.MissingStack` and an opt-in `CHAT_MISSING_STACK`.
- `ns.State.MissingStack` is cleared in `OnTradeShow` and `OnTradeClosed`: `OnBagUpdate` fills on the flag alone.
- Empty-window notices are gated differently on purpose: combat (`CombatNotifications`), cap reached (ungated, latched per item per trade via `ns.ClaimSessionCapNotice`), missing stack and split-needs-full-stack (`MissingStackWarnings`), none active for class (forced fill, once per session). `Distribute` / `GuildiesOnly` print nothing; the status line says it.

### Caching

- `OnSpellsChanged` touches every collection item and user ID to warm `C_Item.GetItemInfo`. `ns.ITEM_LEVEL` overrides `itemMinLevel` for built-ins (some report 0). `BuildInventory` requests uncached items and distrusts that pass's other returns; uncached `StackSize` reads as full so a real full stack isn't skipped.
- Names are never stored: `ns.GetItemConfigName` returns the client's name, `L[NameKey]` for a collection whose `ns.COLLECTION_META` gives one (MageFood), or the `LOADING_ITEM` placeholder.
- `fillBaseline` moves only on the fill's own `ns.ScanInventory`; display reads use `ScanInventoryForDisplay` (one walk per frame) so they never make the fill read "no change". Group Spares caches its offer in `cachedOffer`, dropped only in `ScheduleBroadcast`.

### Trade Panel and Conjure Buttons

- `Trade-UI.lua`: Clear / Fill in a `UIParent` frame anchored right of `TradeFrame`. Attached when `ns.HasItemsForPlayer()`, even with `Dispense` off (Fill is then the manual path). `ns.ClearTrade` wipes `placedThisTrade`, so cleared still-locked slots read as in flight.
- `Conjure-Buttons.lua`: one `SecureActionButtonTemplate` per known built-in, rank from `ns.GetConjureSpell(key, partnerLevel)` (recorded in `ns.conjureChoices`), registered `"AnyUp", "AnyDown"`. The holder is positioned by screen coordinates under Fill (`PlaceHolder`), never anchored to it. Shown only beside the panel with `ConjureButtons` and `Dispense` on.

### Conjure During a Trade

`OnSpellcastSucceeded` → `WatchConjure` snapshots slots of `ns.SPELL_TO_ITEMS[spellId]`; the next `BAG_UPDATE` → `PlaceConjured` offers each slot that grew or appeared, bypassing reserve, cap and class counts (casting into an open trade is the instruction). `FillTrade` won't shape while `conjureWatch` is armed, since a merge would look like a cast.

### Bag Moves and Stack Shaping

- `Bag-Moves.lua` holds every bag write; `Stack-Shaping.lua` picks them. No move against a locked slot, none leaves the cursor full; callers re-scan on the next bag update.
- Portioning is `ns.SplitToCursor` + `ns.StowCursorItem`, always paired: the portion lands in a bag and the next pass places it whole.
- `ns.ShapeStack`: exact pair merge, else split from the smallest larger slot, else merge partials. Brakes, reset on `TRADE_SHOW` (`ns.ResetShaping`): `lastShape` (bounce check), `shapeSettling` (`SHAPE_SETTLE`; Forever lands splits slowly), `MAX_MOVES_PER_ITEM`, `MAX_MOVES_PER_TRADE`. Drop one and a bouncing move re-enters the fill forever.
- Post-trade restack (`RestackPass`): exists because the fill leaves remainders behind and conjured items land in a fresh slot every cast, which the game never merges. From `TRADE_CLOSED` only, after `RESTACK_SETTLE`, chaining while it merges. Built-ins and user IDs only.

### Session Ledger

`sessionGiven[configKey][partnerKey]`, never saved. Partner captured at `TRADE_SHOW`. `TRADE_ACCEPT_UPDATE` snapshots on the **player's** accept and `OnTradeClosed` credits it (a partner-first accept completes with no `(1, 1)` update). Every amount control calls `ns.ResetSessionLedger(key)`.

### Group Spares

- Offer = `ns.BuildTooltipSnapshot`: net of reserve, gated by `Distribute` and the class filter; `GuildiesOnly` and class counts deliberately not applied. Empty with `Dispense` off.
- Wire: `<chunk>/<total>|<itemId>:<count>[:0];...` on `ns.ADDON_MESSAGE_PREFIX`, plus `H:<rank>[:0]` for a warlock (none where `ns.HEALTHSTONE_TALENT_SPELLS` is empty, MoP). Debounced (`BROADCAST_DEBOUNCE`), never ungrouped or in combat, unchanged payloads not resent.
- Receive only `PARTY`, `RAID`, `INSTANCE_CHAT`; keys are `UnitKey`'s `Name-Realm`, which must match `CHAT_MSG_ADDON`'s sender spelling (a mismatch is silent; the Inventory Tooltips report flags `no roster match`).
- Hook path by `GameTooltip:HasScript("OnTooltipSetUnit")`: script hook on Era/TBC, Unit post-call on Forever (`ns.unitTooltipPath`).

### Bag Item Tooltips

`Item-Tooltips.lua`: one `TOOLTIP_WILL_DISPENSE` line, gated on `Dispense`, `ShowBagTooltips`, a config key and the class filter. Era/TBC hook `GameTooltip:SetBagItem`; Forever an Item post-call gated by `GetCarriedBagSlot` (`ns.bagTooltipPath`). Installed one frame after `PLAYER_LOGIN` so it lands outermost.

### Mini-map Button and Menu

- `Minimap-Button.lua`: LDB launcher under `ns.LOCALE_NAME`. Hover → `ns.Menu:Show(self, "hover")`; clicks → `ns.Menu:HandleClick`, where Left-Click pins the menu open and no other click has a job. `ns:ApplyMinimapButton` is the one show/hide path. On Camelot/Mainline the icon is fitted by hand.
- `Minimap-Menu.lua` hands the kit its words (`Kit.SetText`) and builds per render: header, Dispense block (Toggle row → `ns.SetDispense`), Dispense Report (README-Notes exception: `ns.BuildAnnouncementSnapshot(true)`, reserve not subtracted), More Features (every non-`block` `ns.FEATURES` record), Options row.
- Menu-Kit publishes `ns.RefreshMenu`, `ns.IsMenuShown`, `ns.ShowMenu`, `ns.HideMenu` and adds the menu frame to `UISpecialFrames`.

### Announcement Macro

- No `SendChatMessage` anywhere: one per-character macro, `MACRO_NAME`, kept in sync by the debounced `SyncMacroState`; the player fires it. Created silently, edited only when the body differs, deleted (with a print) when switched off.
- Sent form: channel slash + `ns.TARGET_MARKER` + head + items + tail + ` // ` + `ADDON_SHORT_NAME`. Branding is always added in code (`BrandedLine` for prints and tooltips too); locale strings hold only the message. `ANNOUNCEMENTS_BODY` is one sentence with one `%s`, split by `BodyTemplateParts`, which strips a trailing `.` / `。`.
- `ns.BuildAnnouncementMacroBody` measures bytes against `ns.CHAT_MESSAGE_MAX_LENGTH` and truncates only at part boundaries, closing with ` ...` and the suffix.

### Single Entry Points

- `ns.RefreshSettings` (Options-Kit): every setter ends here; repaints every `ns.OPTIONS_REGISTRY` panel and the open menu. Never call `NotifyChange` directly.
- `ns.RefreshGiveaways` (`Utilities.lua`): the macro and the group broadcast together.
- `ns.SetDispense` (`Dispenser.lua`): the only writer of `Dispense`; `ns.SetAnnouncementsEnabled` the same for the macro.
- `ns.FEATURES` (`Options-Utilities.lua`): `store` + dotted `setting`, `name` (menu label), `caption` / `desc` (switch and tooltips), `apply`. Dispense alone is `block = true`.

### Options Panels

- Built on Options-Kit (`ns.OptionsKit`): helpers, the grid (`Kit.TREE_*` for the tree pane), `Kit.RegisterPanel`, `ns:OpenOptionsPanel(key)` routed by captured category ID. `Options.lua` registers in tree order at `PLAYER_LOGIN` and stores `ns.optionsFrames` for Diagnostic Tools.
- Dispensed Items is the one `childGroups = "tree"` panel, rebuilt on every repaint: built-ins in `ns.BUILTIN_ORDER`, user items by name, Add an Item last; `Kit.PrepareTree` reopens on `ns.DispensedItemsHome`. User items' arg keys are `item_<id>` (`EncodeItemKey`). After add/remove, `ns.RefreshSettings` then `AceConfigDialog:SelectGroup`.
- Amounts are free-typed counts in `ns.NUMBER_BOX_WIDGET_TYPE` boxes (button relabelled Apply; its own widget type, never a library patch). The Everyone row writes every class in each box's own `set`. Tree-pane rows use `Kit.TREE_*` widths, and a caption/control pair stays flat args, never an inline group, whose narrower content would wrap it.

### Diagnostic Tools

- This add-on's surface: `Diagnostics/Manifests.lua` (`ns.DIAGNOSTIC_API_CHECKS`, `ns.DIAGNOSTIC_SPELLS`, `ns.DIAGNOSTIC_NAME_LOOKUPS`, `ns.DIAGNOSTIC_DATA_SOURCES`, four context reports) plus the filters in `Event-Log.lua`.
- Reports read through copy-returning getters (`ns.GetFillState`, `GetConjureButtonsState`, `GetRestackState`, `GetAnnouncementState`, `GetGroupSparesState`) and never call `ns.ScanInventory`; Trade & Fill walks the bags itself. Its lockbox scan tooltip has a name of its own, since each scan reads its lines by global name.
- The framework's Display Context report reads `ns.Menu`, `ns.IsMenuShown`, `ns.FEATURES`, `ns.optionsFrames`: renaming any blanks its lines. The fill logs its own trail via `ns:LogEventNow` while `BAG_UPDATE` is excluded.

## Files That Change Together

- **New built-in collection**: `ns.COLLECTIONS` in every flavor's Collections file (positional rows, read by index in `Utilities.lua` and `RowField` in `Manifests.lua`); `ns.COLLECTION_META` and `ns.BUILTIN_ORDER` in `Data/Data.lua`; a block under `ns.DATABASE_DEFAULTS.profile.Items`.
- **New registered event**: `ns.RegisterEvent` in the owning `Init*`; a firehose also needs `ns.MESSAGE_ID_FILTERED_EVENTS` + `CORRELATED_IDS` or `ns.DIAGNOSTIC_EVENT_EXCLUDE` (`Event-Log.lua`).
- **New setting**: `ns.DATABASE_DEFAULTS.profile` key, options row, locale keys in every locale; `ns.RefreshGiveaways()` in `set` if it changes the offer.
- **New feature switch**: an `ns.FEATURES` record plus its name, caption and desc keys; `Kit.FeatureSwitch(setting, order)` atop its panel. General panel and menu follow the list.
- **New per-item field**: each built-in block in `Default-Settings.lua` *and* the Add an Item literal in `Options-Dispensed-Items.lua`; readers tolerate nil.
- **New `Distribute` mode**: `ns.DISTRIBUTE_MODES`, `ns.IsItemDistributableNow`, an `OPTIONS_ITEM_DISTRIBUTE_<MODE>` key.
- **Lockbox detection**: `IsLockedBagItem` in `Dispenser.lua` and the Trade & Fill report's scan in `Manifests.lua` read the same `LOCKED` line.
- **Wire format**: `EncodeOffer` and `DecodeInto` in `Group-Spares.lua` together; a change splits groups across releases.

## Saved Variables

- `WaterDispenserDB` (`ns.SAVED_VARIABLES_NAME`) via AceDB-3.0 in `SetupDatabase` at `PLAYER_LOGIN`; `PruneOtherClientCharacters` right after `AceDB:New`.
- **Model: Simple.** Everything in `ns.db.profile`, `ns.db.global` unused; a new setting is a profile key. **Reset Profile clears everything**: mini-map position, every amount, every user-added item. `ns:ApplyProfile` re-stamps collection meta, refreshes giveaways and conjure buttons, re-points LibDBIcon, then `ns.RefreshSettings`.
- **No default-list seeding**: the three built-ins are AceDB table defaults, materialized by `ns.RefreshCollectionMeta` reading them, which is what puts them in `FillTrade`'s `pairs()` walk. Nothing refills on empty.
- `Items` is keyed by collection name or numeric item ID. `PlayerClasses` stores an unchecked class as explicit `false`. Retired `Distribute` values fold through `ns.NormalizeDistribute` without a rewrite.
- No migration chain at present.

## Pitfalls & Why

- **Anchoring the conjure holder to Fill**: protects the trade panel and `TradeFrame`. Position by screen coordinates.
- **One click stroke on a secure button**: never fires when `ActionButtonUseKeyDown` picks the other. Keep `"AnyUp", "AnyDown"`.
- **Acting from behind a hidden control**: a sub-option hides with its master, so its code reads both (`CanRestack`, `OfferLockbox`, Group Spares' broadcast, the conjure buttons).
- **Applying `GuildiesOnly` to an advertising surface**: no partner exists yet, so it hides the item from everyone.
- **Reading an amount or `Distribute` raw**: use `ns.GetItemReserve`, `ns.GetItemSessionCap`, `ns.NormalizeDistribute`.
- **Counting in stacks**: every number in config and the fill is individual items.
- **Reading the cursor's count or placing straight from a split**: neither is knowable. Portion into a bag; the next scan says what landed.
- **Retrying a split that looks refused**: hits the locked slot ("Couldn't split those items"). Only `SplitToCursor`'s nothing-on-cursor return is a refusal.
- **Pulling an item back out of a trade slot, trusting the trade API right after placing, or counting a locked slot**: strands items or double-counts. Verify before placing; keep `placedThisTrade` and its lock-based pruning.
- **Placing a loose slot because it fits**: spends a second trade slot on the remainder. Full or exact only.
- **Driving the restack off bag updates**: merges stacks the player just built. `TRADE_CLOSED` only.
- **Detecting a lockbox by item ID or item API**: none reports locked, and an opened copy of the same item isn't. Read the tooltip's `LOCKED` line.
- **Expecting a button to read a text box**: AceConfigDialog commits `input` only on Enter.
- **A `select` keyed by ID with no `sorting`**: AceGUI sorts numeric-looking keys as numbers.
- **Hooking `OnTooltipSetUnit` / `OnTooltipSetItem` on Forever**: the script doesn't exist and the hook kills the rest of login. Test `HasScript`, never `TooltipDataProcessor` (TBC ships it, its `GameTooltip` ignores it).
- **Deriving the locale, LibDBIcon key or prefix from `ADDON_NAME`**: wrong spelling (`Water-Dispenser`). Use `ns.LOCALE_NAME` / `ns.ADDON_MESSAGE_PREFIX`; `ADDON_NAME` still keys `GetAddOnMetadata` and `ns.OPTIONS_REGISTRY`.
- **Mixing `ADDON_TITLE` and `ADDON_SHORT_NAME`**: identical today, so a wrong key goes unnoticed until a locale shortens one.
- **Measuring the macro in characters**: always bytes; ruRU is widest. `MACRO_NAME` past 16 characters is silently truncated.
- **Calling `ns.RefreshSettings` or `ns:OpenOptionsPanel` at Features file scope**: Options-Kit hasn't loaded. Look them up at call time.
- **Editing `Menu-Kit.lua` or `Options-Kit.lua`**: CI fails on any byte that differs from Common-Core. Change the add-on side, or send the kit change to Common-Core.
- **Filling in the LDB object's empty `OnLeave`**: the menu closes itself once the cursor has left button and menu.
- **Calling a legacy global**: Forever lacks them. Only `ns.GetItemStats` and `ns.GetTooltipLines` resolve per client.
- **Translated words for game names**: never in `Locales/`, except a collection's `NameKey` (Conjured Food, a README-Notes exception). Labels come from `ns.COLLECTION_NAME_ITEM_ID`, `C_Spell.GetSpellName`, `ns.GetClassName`.

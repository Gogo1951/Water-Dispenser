# Water Dispenser // Notes

> Where Water Dispenser departs from the Gogo1951 add-on Style Guide, kept so no review raises it again.

## Exceptions

### Mini-map Dispense Report

- **Departs from:** MINIMAP MENU → Blocks Beyond Features, a report that belongs to one feature sitting inside that feature's block, between its description and Toggle.
- **Instead:** a Dispense Report heading of its own, after the Dispense block's Toggle row, lists what the player can give right now, each item's icon and name with its amount, and is left out when there is nothing to give.
- **Why:** how much a dispenser has left to give is the question its button is hovered for.

### Guildies Only Guild Line

- **Departs from:** OPTIONS PANEL → Helper Text Lives in the Tooltip.
- **Instead:** each Dispensed Items page shows a line under the Guildies Only toggle naming the player's guild, or saying they have none.
- **Why:** it names the live guild, and staying on the panel keeps the rows below it from shifting when it changes.

### Conjured Food Label

- **Departs from:** game names come from the client, never from `Locales/`.
- **Instead:** the mage food entry is labeled "Conjured Food", a translated string.
- **Why:** no game item names every food rank, and the rank-1 name, Conjured Muffin, reads as one rank only.

### Trade Window Title

- **Departs from:** WINDOWS, every window's title reads `Title // Short Name`.
- **Instead:** the window beside the trade window is titled with the add-on's name alone, in blue.
- **Why:** the window is as narrow as its buttons, and the full title runs under its close button.

### Trade Window Title Gap

- **Departs from:** WINDOWS, a window's body starts right under the title's line.
- **Instead:** the Trade Window Panel's buttons start a group's gap under the title.
- **Why:** the maintainer wants room under the title before the buttons start.

### Trade Window Foot

- **Departs from:** WINDOWS → Window-Menus and Side Panels, the Options line follows the body directly, with no spacer or separator above it.
- **Instead:** the window beside the trade window ends as the mini-map menu does, with a spacer, a separator, and the Options line, which opens the options panel on a click.
- **Why:** the maintainer wants the window's settings reached the same way as from the mini-map menu.

### Unstriped Amount Table

- **Departs from:** WINDOWS → Tables, a list of three or more rows stripes.
- **Instead:** the class rows of each Dispensed Items page's amount table carry no stripes.
- **Why:** the maintainer saw the stripes in game and had them taken out.

## Rejected Ideas

- **A Given This Session count** in the mini-map menu (or on player tooltips) totaling what was handed out since login. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Showing when you've run dry**, by dimming the mini-map button or printing a chat line when the last of an item goes. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **What your group needs**, the group's share of each item added up from your amounts and shown in the mini-map menu beside what you carry. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Choosing who gets served from the mini-map menu**, the Strangers, Party and Raid switches in a flyout beside Dispense or as rows in its block. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Answering whispers for water**, an automatic whisper back to anyone who asks for water, food or a healthstone while there is some to give. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Starting Maximum per Player counts over** before you log out or reload, either with a Start Over button beside Maximum per Player on each item's page or by letting each player's count run out an hour after their first trade. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Striping every second class in the amount table** on each Dispensed Items page. Answer: Take it out. Why: the maintainer saw it in game and turned it down.
- **An Only Give 1 Stack in Battlegrounds switch** on each item, on by default, trimming a battleground trade to one stack. Answer: A Battleground column in the amounts table instead, starting at one stack. Why: the maintainer picked the column over the switch in the Dispensed Items design round.
- **A list of players never to fill trades for**, names on the Dispense page whose trades open empty, with the trade panel saying why. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Counting friends with Guildies Only**, an Include Friends switch under Guildies Only on each item's page. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **A whisper to the trade partner after each trade**, or any other trade announcement sent by whisper. Answer: Keep as is. Why: GogoLoot handles trade announcements, not this add-on.

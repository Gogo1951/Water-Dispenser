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
- **Instead:** the mage food entry is labelled "Conjured Food", a translated string.
- **Why:** no game item names every food rank, and the rank-1 name, Conjured Muffin, reads as one rank only.

## Rejected Ideas

- **A Given This Session count** in the mini-map menu (or on player tooltips) totaling what was handed out since login. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Showing when you've run dry**, by dimming the mini-map button or printing a chat line when the last of an item goes. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **What your group needs**, the group's share of each item added up from your amounts and shown in the mini-map menu beside what you carry. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Choosing who gets served from the mini-map menu**, the Strangers, Party and Raid switches in a flyout beside Dispense or as rows in its block. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.
- **Answering whispers for water**, an automatic whisper back to anyone who asks for water, food or a healthstone while there is some to give. Answer: Keep as is. Why: the maintainer turned it down in the UX Review.

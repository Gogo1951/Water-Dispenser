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

### Announcements Preview

- **Departs from:** OPTIONS PANEL → Example Lines, the line drawn in the color chat would show it.
- **Instead:** the Announcements panel previews the live macro message in helper silver, with no Example label or chat-channel framing.
- **Why:** the preview changes with the bags, and in white it reads as the panel's own copy rather than a sample of what the macro will say.

### Conjured Food Label

- **Departs from:** game names come from the client, never from `Locales/`.
- **Instead:** the mage food entry is labelled "Conjured Food", a translated string.
- **Why:** no game item names every food rank, and the rank-1 name, Conjured Muffin, reads as one rank only.

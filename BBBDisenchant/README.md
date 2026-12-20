# BBB Disenchant Tooltip (v0.4.0)

Tells you what to do with a drop: vendor it, auction it, or disenchant it. Adds up to three lines
to item tooltips, priced live from BootyBayBroker data. Tooltip only: no scanning, posting,
auto-vendoring or auto-disenchanting. `/bbbde` hides/shows all of its lines.

```
Vendor: 1g 87s · Auction: ~12g 40s · Disenchant: ~4g 32s
Best: Auction (~12g 40s after cut)
Avg yield: Large Radiant Shard x1 · ...
```

Requires BootyBayBroker (+ BootyBayBroker Data) on WoW Forever.

## Install
Copy the `BBBDisenchant` folder into `_forever_/Interface/AddOns/` and restart the client
(or install via the CurseForge app).

## What the lines mean
- **Vendor** is the exact vendor sell price. Not shown for items that can't be vendored.
- **Auction** is the item's BBB price minus the 5% AH cut. It is an *estimate* (hence `~`).
  `Auction: no price data` means BBB has no price for this item; it is then left out of the
  comparison rather than guessed. Not shown at all for soulbound / bind-on-pickup items,
  since they can't be auctioned.
- **Disenchant** is the *expected* (average) value of the materials, also after the 5% AH cut.
  A single disenchant can yield more or less. Only shown for disenchantable gear.
- **Best** is the recommendation:
  - Auction or Disenchant is only recommended if it beats the vendor price by **at least 20%
    and at least 10 silver**. Otherwise it says Vendor: bag space and a certain price are worth
    a few silver.
  - Between Auction and Disenchant the higher one wins, except: if they are **within 10%** of
    each other and the item is **green (uncommon) armour/weapon**, Disenchant wins, because
    materials sell faster than random greens.
  - If neither auction nor disenchant value is known, no recommendation is shown.
- **Avg yield** is the average yield per disenchant of each material.

Plain vendor trash (no BBB price, not disenchantable) gets no extra lines.
If BBB's prices haven't loaded yet, only `Disenchant: no BBB price data yet` is shown.

## How it works
- Prices: `BootyBayBrokerAPI.GetItemPrice` (BBB's published API), read at hover time and
  refreshed when BBB reports a price update.
- Odds and eligibility: read at runtime from BootyBayBroker's own WoW Forever disenchant table
  via its `DisenchantBracket` method, so nothing is copied and odds stay current with BBB.
  That method is **not** part of BBB's published API (its `API.md` says the addon object isn't
  stable). If a BBB update changes it, the disenchant value silently disappears; update this addon.
- Soulbound detection compares the tooltip's lines with the client's own "Soulbound" /
  "Binds when picked up" strings, so it works in any client language.
- If BBB or its prices are missing, nothing errors.
- TOC `## Interface: 16001` (WoW Forever 1.60.1).
- The recommendation line starts with `Best:` rather than an arrow, because the default game
  font may not have an arrow glyph.
- Not tested in-game.

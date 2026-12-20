# BBB Disenchant Tooltip (v0.6.0)

Tells you what to do with a drop: vendor it, auction it, or disenchant it. Adds a few rows to
item tooltips, priced live from BootyBayBroker data. Tooltip only: no scanning, posting,
auto-vendoring or auto-disenchanting. `/bbbde` hides/shows all of its lines.

Each value gets its own row, label on the left and amount on the right, like the game's own
"Sell Price":

```
Vendor                              1g 87s
Auction (after 5% cut)            ~12g 40s
Disenchant (expected)              ~4g 32s
Best: Auction                     ~12g 40s
Avg yield: Large Radiant Shard x1 · ...
```

Hovering a stack (here 5 Pristine Scales) adds a header row and a deposit row. Values are per
item; **hold Shift** to price the whole stack, the same convention as the default UI and
Auctionator. The rows stay put, only the numbers change:

```
Per item                 hold Shift: stack of 5        Stack of 5          release Shift: per item
Vendor                                  3s 75c         Vendor                              18s 75c
Auction (after 5% cut)                ~84s 55c         Auction (after 5% cut)              ~4g 22s
  deposit at risk (24h)                  2s 25c          deposit at risk (24h)             11s 25c
Best: Auction                         ~84s 55c         Best: Auction                       ~4g 22s
```

In game, amounts use the gold/silver/copper coin icons; the examples above write them as
g/s/c. Below 1 gold the copper is shown (`18s 75c`); from 1 gold up copper is dropped.

Requires BootyBayBroker (+ BootyBayBroker Data) on WoW Forever.

## Install
Copy the `BBBDisenchant` folder into `_forever_/Interface/AddOns/` and restart the client
(or install via the CurseForge app).

## What the rows mean
- **Stacks:** values are per item by default. When you hover a stack (bags, bank, mail, loot)
  a grey header says `Per item` / `hold Shift: stack of N`; **hold Shift** and every value is for
  that whole stack, as you'd sell it: one vendor sale, one auction listing. The tooltip updates
  as you press or release Shift, and the same rows stay in the same places. It uses only the
  stack you're hovering, not everything you own. If the count can't be read it assumes 1 (and
  shows no header).
- **Vendor** is the exact vendor sell price (× stack size with Shift). Not shown for items that
  can't be vendored.
- **Auction** is the item's BBB price (× stack size with Shift) minus the 5% AH cut. It is an
  *estimate* (hence `~`). `no price data` means BBB has no price for this item; it is then left
  out of the comparison rather than guessed. Not shown at all for soulbound / bind-on-pickup
  items, since they can't be auctioned.
  - **deposit at risk (24h)** (stacks only) is the AH deposit for one listing: one item without
    Shift, the whole stack with it. Estimated as **60% of the vendor price × items listed**, the
    faction AH rate for a **24h listing** (2h is 5%, 8h is 20%; the neutral goblin AH charges more
    and isn't modelled). The deposit is refunded when the item sells, so it is only shown,
    **never subtracted** from the auction value or used in the recommendation. `unknown` if the
    item has no vendor price.
  - Single items show no deposit row; their maths is exactly as in v0.4.0.
- **Disenchant (expected)** is the average value of the materials, also after the 5% AH cut.
  A single disenchant can yield more or less. Only shown for disenchantable gear.
- **Best** is the recommendation:
  - Auction or Disenchant is only recommended if it beats the vendor price by **at least 20%
    and at least 10 silver**. With Shift held it compares stack totals: a cheap item whose
    single listing gains only a few silver says Vendor, while the same item as a stack clears
    the 10 silver bar and says Auction. Otherwise it says Vendor: bag space and a certain price
    are worth a few silver.
  - Between Auction and Disenchant the higher one wins, except: if they are **within 10%** of
    each other and the item is **green (uncommon) armour/weapon**, Disenchant wins, because
    materials sell faster than random greens.
  - If neither auction nor disenchant value is known, no recommendation is shown.
- **Avg yield** is the average yield per disenchant of each material.

Plain vendor trash (no BBB price, not disenchantable) gets no extra rows.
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
- The recommendation row starts with `Best:` rather than an arrow, because the default game
  font may not have an arrow glyph.
- Not tested in-game.

# BBB Disenchant Tooltip (v0.5.1)

Tells you what to do with a drop: vendor it, auction it, or disenchant it. Adds up to three lines
to item tooltips, priced live from BootyBayBroker data. Tooltip only: no scanning, posting,
auto-vendoring or auto-disenchanting. `/bbbde` hides/shows all of its lines.

```
Vendor: 1g 87s · Auction: ~12g 40s · Disenchant: ~4g 32s
Best: Auction (~12g 40s after cut)
Avg yield: Large Radiant Shard x1 · ...
```

Hovering a stack shows per-item values plus a hint; **hold Shift** to price the whole stack
(here 5 Pristine Scales), the same convention as the default UI and Auctionator:

```
Vendor: 3s 75c · Auction: ~84s 55c · Shift: stack of 5
Best: Auction (~84s 55c after cut)
```
```
Vendor: 18s 75c · Auction: ~4g 22s after cut (stack of 5, 11s 25c deposit at risk)
Best: Auction the stack (~4g 22s after cut)
```

In game, amounts use the gold/silver/copper coin icons; the examples above write them as
g/s/c. Below 1 gold the copper is shown (`18s 75c`); from 1 gold up copper is dropped.

Requires BootyBayBroker (+ BootyBayBroker Data) on WoW Forever.

## Install
Copy the `BBBDisenchant` folder into `_forever_/Interface/AddOns/` and restart the client
(or install via the CurseForge app).

## What the lines mean
- **Stacks:** values are per item by default. When you hover a stack (bags, bank, mail, loot)
  the line ends with `Shift: stack of N`; **hold Shift** and every value is for that whole stack,
  as you'd sell it: one vendor sale, one auction listing. The tooltip updates as you press or
  release Shift. It uses only the stack you're hovering, not everything you own. If the count
  can't be read it assumes 1 (and shows no hint).
- **Vendor** is the exact vendor sell price (× stack size with Shift). Not shown for items that can't be vendored.
- **Auction** is the item's BBB price (× stack size with Shift) minus the 5% AH cut. It is an *estimate*
  (hence `~`).
  - With Shift held on a stack, the line also shows the **deposit at risk** for one listing, estimated as
    **60% of the vendor price × stack size**: the faction AH rate for a **24h listing** (2h is
    5%, 8h is 20%; the neutral goblin AH charges more and isn't modelled). The deposit is
    refunded when the item sells, so it is only shown, **never subtracted** from the auction
    value or used in the recommendation. Items with no vendor price say `deposit unknown`.
  - Single items (and stacks without Shift) show no deposit, exactly as in v0.4.0.
  `Auction: no price data` means BBB has no price for this item; it is then left out of the
  comparison rather than guessed. Not shown at all for soulbound / bind-on-pickup items,
  since they can't be auctioned.
- **Disenchant** is the *expected* (average) value of the materials, also after the 5% AH cut. Not affected by stacks (gear doesn't stack).
  A single disenchant can yield more or less. Only shown for disenchantable gear.
- **Best** is the recommendation:
  - Auction or Disenchant is only recommended if it beats the vendor price by **at least 20%
    and at least 10 silver**. With Shift held it compares stack totals. That's the stack fix: a cheap item
    whose single listing gains only a few silver says Vendor, while the same item as a stack
    clears the 10 silver bar and says Auction. Otherwise it says Vendor: bag space and a certain price are worth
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

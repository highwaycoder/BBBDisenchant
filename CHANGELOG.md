# Changelog

## 0.5.1
- Money amounts in the tooltip use the game's gold/silver/copper coin icons instead of
  g/s/c letters.
- New layout: one row per value, label left and amount right (like the game's "Sell Price"),
  instead of one long dot-separated line. The recommendation is its own `Best:` row.
- Stack pricing now follows the usual Shift convention (default UI, Auctionator): values are
  per item by default, and holding Shift over a stack shows the whole-stack totals. Stacks get
  a grey `Per item` / `Stack of N` header and a `deposit at risk (24h)` row (for one item, or the
  whole stack with Shift). The tooltip updates live as Shift is pressed or released, and the
  rows stay in place: only the numbers change.
- BBB price updates now rebuild an open tooltip's lines instead of only re-showing it.

## 0.5.0
- Stack-aware: hovering a stack prices the whole stack (vendor, auction, disenchant) and the
  20%/10s recommendation threshold is applied to the stack totals, so a stack can say
  `Best: Auction the stack (~4g 22s after cut)` where a single of the same item says Vendor.
- Stacks also show the AH deposit for one 24h listing as money at risk (60% of vendor price ×
  stack, an estimate). It's refunded on sale, so it is never subtracted from the auction value.
- Single items behave exactly as in 0.4.0.
- Money below 1 gold now shows copper (`18s 75c`).

## 0.4.0
- New: tooltip compares Vendor, Auction (BBB price after 5% AH cut) and expected Disenchant
  value, and recommends one (`Best: ...`). Auction/Disenchant must beat vendor by 20% and 10s;
  within 10% of each other, green gear prefers Disenchant.
- Soulbound / bind-on-pickup items never recommend Auction.
- Items with a BBB price but no disenchant (e.g. trade goods) now get the comparison too;
  plain vendor trash still gets nothing.
- The old green/red colouring of the disenchant line is replaced by the recommendation.

## 0.3.1
- Fix: Lua error on comparison tooltips (ShoppingTooltip has no `GetItem`).
- Fix: Lua error from global `GetItemInfo` being nil on WoW Forever; uses `C_Item.GetItemInfo`.

## 0.3.0
- Disenchant value and average yield on weapon/armour tooltips, priced from BootyBayBroker.

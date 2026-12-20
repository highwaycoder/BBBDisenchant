# Changelog

## 0.5.0
- Stack-aware: hovering a stack prices the whole stack (vendor, auction, disenchant) and the
  recommendation compares stack totals, e.g. `Best: Auction the stack (~4g 11s)`.
- Auction value now subtracts the AH deposit for one 24h listing (60% of vendor price × stack,
  an estimate). A cheap single item can now say Vendor while its stack says Auction.
- Items with no vendor price: auction shows `deposit unknown` and uses the cut only.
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

# BBBDisenchant v0.4 — recommended action spec for Claude

Extend BBBDisenchant (currently v0.3.1, WoW Forever 1.60.1, MIT,
CurseForge project BootyBayBroker Disenchant Tooltip) with a tiny
recommended-action line: compare vendor, auction and disenchant values
and tell the player what to do with the item.

## Why

Chris (Chocolate Moon, EU Normal Alliance hunter, Enchanting 300) farms
open-world elites for gold and constantly decides per green/blue drop:
vendor it, auction it, or disenchant it. The addon already computes
expected disenchant value from BootyBayBroker prices. Adding the other
two values and one recommendation line answers the whole question at a
glance, no mental maths while zoning out on a farm.

## Requirements

1. **Three values, one recommendation.** On hover over a sellable item,
   show (compactly, two lines max including existing disenchant line):
   - Vendor: exact vendor sell price (from item info, no BBB needed)
   - Auction: BBB price (min buyout or market value, whichever the
     existing code already trusts) minus 5% AH cut
   - Disenchant: existing expected value, already net of 5% AH cut
   Then a recommendation line, e.g.:
   `→ Disenchant (~4g 32s expected)`
   `→ Vendor (1g 87s)`
   `→ Auction (~12g 40s after cut)`

2. **Margin threshold.** Only recommend auction or disenchant if it beats
   vendor by at least 20% AND at least 10 silver. Otherwise recommend
   vendor: bag space and certainty are worth a few silver. Between
   auction and disenchant, recommend the higher; if within 10% of each
   other, prefer disenchant for green armour/weapons (mats sell faster
   than random greens) — note this tie-break in the README.

3. **Honest labels.** Auction and disenchant values are estimates;
   keep the `~` and `(expected)` wording. Vendor is exact. If BBB has
   no price for the item, auction value is unknown: recommend between
   vendor and disenchant only, and say `Auction: no price data` rather
   than guessing. If BBB is absent/not ready, fall back to current
   behaviour, no errors.

4. **Scope guardrails.** Tooltip only, read-only. No auto-vendoring,
   no auto-disenchanting, no posting, no scanning. Only show the
   recommendation for items where at least one of auction/disenchant
   applies (i.e. disenchantable gear, or anything with a BBB price);
   plain vendor trash with no price data gets no new line, to avoid
   tooltip clutter. Soulbound items: auction value is impossible, so
   compare vendor vs disenchant only. Items with no vendor price
   (quest items etc.): compare auction vs disenchant only.

5. **Keep existing behaviour.** `/bbbde` toggle still works and hides
   all lines. Existing disenchant odds table and pricing code unchanged
   except where needed. Guard `tip.GetItem` and use `C_Item.GetItemInfo`
   as in the v0.3.1 patch (see bbbdisenchant-bug-handover-2026-12-19.md);
   do not regress those fixes.

6. **Version and packaging.** Bump to 0.4.0 in TOC and README. Update
   README with: what the recommendation means, the 20%/10s threshold,
   the disenchant tie-break, and that values are estimates. Zip the
   addon folder as before. Chris/Lena handle CurseForge upload.

## Acceptance criteria

- Hovering a green weapon/armour piece shows vendor, auction (if priced)
  and disenchant values plus one clear recommendation.
- A green whose disenchant value is within 20%/10s of vendor recommends
  Vendor.
- A soulbound blue never recommends Auction.
- An item with no BBB price shows `Auction: no price data` and still
  recommends sensibly between vendor and disenchant.
- Plain vendor trash (grey/white, no BBB price, not disenchantable)
  shows no new lines and no errors.
- `/bbbde` hides everything; toggling back restores it.
- No Lua errors in BugGrabber across bag, bank, AH and loot tooltips
  (including ShoppingTooltip comparison tooltips).

## Handover prompt for Claude (paste this, attach this spec + current addon folder)

> Extend my BBBDisenchant addon (attached, v0.3.1) per the attached
> spec: add vendor vs auction vs disenchant comparison and one
> recommended-action line, with the 20%/10-silver margin threshold.
> Keep it tiny and readable, tooltip only, no automation. Do not
> regress the v0.3.1 fixes (GetItem guard, C_Item.GetItemInfo).
> Bump to 0.4.0, update the README, zip the folder when done.

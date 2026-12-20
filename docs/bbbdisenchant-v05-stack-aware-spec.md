# BBBDisenchant v0.5 — stack-aware recommendation spec for Claude

Extend BBBDisenchant (v0.4.0, WoW Forever 1.60.1, MIT, CurseForge
project 1884084, repo highwaycoder/BBBDisenchant) so the
recommended-action line accounts for stack size and AH deposit fees.

## Why

Chris spotted the flaw on 20 Dec 2026 hovering a stack of 5 Pristine
Scales: vendor 3s 75c each, auction ~89s min buyout. The addon
compares single items. But the AH deposit is charged per listing, not
per item, so listing one cheap item can lose money to deposit + cut
while listing the whole stack is clearly profitable. The
recommendation should reflect how the player would actually sell:
the stack they're hovering.

## Requirements

1. **Stack count from the tooltip.** When the hovered item is a stack
   (bag/bank/mail/AH tooltip with a count), use that count. Single
   items behave exactly as v0.4.0. If count is unavailable, treat as 1.
   Do not use total owned across bags; only the hovered stack.

2. **Deposit in the maths.** Auction net for a stack =
   (price × count × 0.95) − deposit. Deposit depends on item vendor
   price, stack size and listing duration (Classic-era formula:
   deposit = vendor price × stack × duration factor; verify against
   Forever behaviour if a source exists, otherwise use the standard
   formula and label it an estimate). Assume 24h listing unless
   there's a reason to do otherwise; note the assumption in README.
   Vendor total = vendor price × count (exact). Disenchant stays
   per-item expected value (gear doesn't stack; if it somehow does,
   multiply).

3. **Recommendation uses stack totals.** Apply the existing margin
   threshold (beat vendor by 20% AND 10 silver) to the stack totals,
   not per-item values. This is the core fix: a stack that clears the
   threshold recommends Auction even if a single item wouldn't.

4. **Show your working, compactly.** Two lines max, e.g. for the
   Pristine Scale stack:
   `Vendor: 18s 75c · Auction: ~4g 20s after cut+deposit (stack of 5)`
   `→ Auction the stack (~4g 20s)`
   When count is 1, wording unchanged from v0.4.0. Keep `~` on
   estimates; vendor stays exact. If deposit can't be computed
   (no vendor price), say so rather than guessing, and fall back to
   cut-only maths with a note.

5. **Guardrails unchanged.** Tooltip only, read-only, no automation.
   Soulbound never recommends Auction. No BBB price → `Auction: no
   price data`, recommend between vendor and disenchant. Plain vendor
   trash with no price data gets no new line. `/bbbde` hides all.
   Do not regress v0.3.1 fixes (GetItem guard, C_Item.GetItemInfo).

6. **Version and packaging.** Bump to 0.5.0 in TOC, README and
   CHANGELOG.md (the release script feeds CHANGELOG.md to CurseForge).
   README: explain stack-aware maths, deposit assumption, 24h listing.
   Chris tags/releases via the auto-release script.

## Acceptance criteria

- Hovering a stack of 5 Pristine Scales (vendor 3s 75c, ~89s buyout)
  recommends Auction with stack totals shown.
- A cheap stackable where a single listing would lose to deposit but
  the stack clears 20%/10s recommends Auction; the same item as a
  single recommends Vendor.
- Single green/blue gear behaves exactly as v0.4.0.
- Soulbound stack never recommends Auction.
- No Lua errors in BugGrabber across bag, bank, AH, mail and loot
  tooltips, including ShoppingTooltip comparisons.

## Handover prompt for Claude (paste this, attach this spec)

> Extend BBBDisenchant to v0.5.0 per the attached spec: make the
> vendor/auction/disenchant recommendation stack-aware, including AH
> deposit per listing in the auction maths, threshold applied to
> stack totals. Keep it tiny, tooltip only, no automation, don't
> regress the v0.3.1 fixes. Update TOC, README and CHANGELOG.md.

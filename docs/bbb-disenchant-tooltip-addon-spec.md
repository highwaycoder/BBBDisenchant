# BBB Disenchant Tooltip — addon spec for Claude

A tiny WoW Forever addon that adds one line to item tooltips: the expected
disenchant value, priced live from BootyBayBroker data. Replaces the stale
Auctionator disenchant line (Auctionator only updates on manual scans;
BootyBayBroker Data updates daily and BBB auto-scans at the AH).

## Why

Chris (Chocolate Moon, EU Normal Alliance hunter, Enchanting 300) installed
BootyBayBroker + BootyBayBroker Data (EU pack) on 18 Dec 2026 for tooltip
prices. BBB shows min buyout/market value but no disenchant estimate.
Auctionator shows disenchant value but goes stale between manual scans.
No existing BBB companion adds disenchant values (checked CurseForge
18 Dec 2026). BBB publishes a public API for exactly this kind of addon.

## Requirements

1. **Tooltip line.** On hover over a disenchantable item (weapon/armour,
   uncommon or better), add one line, e.g.:
   `Disenchant: ~4g 32s (expected)`
   Optionally a second line breaking down the top outcomes, e.g.
   `75% Illusion Dust x2-5 · 20% Greater Eternal Essence · 5% Large Brilliant Shard`
   Keep it to two lines max; tooltips are already busy (BBB price lines,
   Auctionator lines may still be enabled).

2. **Live pricing via BBB API.** Use the published read-only API:
   - `BootyBayBrokerAPI.GetItemPrice(item)` — price in copper with source/age
   - `BootyBayBrokerAPI.PricesReady()`
   - `BootyBayBrokerAPI.RegisterForPriceUpdate(owner, callback)`
   - Add `## OptionalDeps: BootyBayBroker` to the TOC; check the table
     exists before use. Full reference is `API.md` in the BBB addon folder.
   - If BBB is absent or prices aren't ready, show the disenchant outcomes
     without a gold value, or hide the line. Never error.

3. **Disenchant odds table.** Expected value = sum over outcomes of
   chance × expected quantity × material price, using the WoW Forever
   disenchant table keyed by item level, quality, and weapon vs armour.
   - Reference sources: Auctionator's Forever disenchant tables (restored
     in Auctionator 348, 18 Nov 2026), and BootyBayBroker's own disenchant
     page (bootybaybroker.com/forever/crafting/disenchant), which documents
     odds and how well each is evidenced. Prefer BBB's evidenced odds where
     they differ; note the source in a comment.
   - Apply the 5% AH cut to the material value (net value), matching how
     BBB's disenchant page presents it. Label it as expected/average, not
     a guarantee.

4. **Scope.** WoW Forever client only (1.60.1). No settings UI needed for
   v1; a `/bbbde` toggle to hide/show the line is enough. No scanning, no
   posting, no automation — tooltip only, read-only.

5. **Install.** Plain folder addon Chris can drop into
   `_forever_/Interface/AddOns/` on his home PC (he plays via Steam Remote
   Play from a laptop; Alt+Esc switches windows on the host). Zip it up
   with install instructions in the README.

## Acceptance criteria

- Hovering a green/blue/epic weapon or armour piece shows the expected
  disenchant value in gold/silver, priced from current BBB data.
- Value updates when BBB prices update (no /reload needed), via
  RegisterForPriceUpdate or by pricing at hover time.
- No line (and no error) for non-disenchantable items, or when BBB is
  disabled/absent.
- Works alongside BBB and Auctionator tooltips without duplication or
  taint errors.

## Notes

- Chris is the user; keep the code small and readable, he may tinker.
- If the odds table is uncertain for some item-level bands, say so in the
  README rather than guessing silently.
- Stretch, only if trivial: colour the line green when expected disenchant
  value beats the item's BBB min buyout after AH cut, red when it doesn't.

## Handover prompt for Claude (paste this, attach this spec + API.md)

> Build me a tiny WoW Forever (1.60.1) addon from the attached spec.
> Also attached is `API.md` from my installed BootyBayBroker folder —
> code against that exact API, not your memory of it. Keep it small
> and readable, no settings UI, tooltip line only. If the disenchant
> odds for any item-level band are uncertain, flag it in the README
> instead of guessing silently. Zip the addon folder with install
> instructions when you're done.

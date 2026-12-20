# BBB Disenchant Tooltip

Adds expected disenchant value (after the 5% AH cut) to weapon/armour tooltips (green/blue/epic),
priced live from BootyBayBroker data. Tooltip only: no scanning or posting. `/bbbde` toggles it.
The value line is green if disenchanting beats the item's BBB price after AH cut, red if not.
The second line shows the average yield per disenchant of each material.

Requires BootyBayBroker (+ BootyBayBroker Data) on WoW Forever.

## Install
Copy the `BBBDisenchant` folder into `_forever_/Interface/AddOns/` and restart the client
(or install via the CurseForge app).

## How it works
- Prices: `BootyBayBrokerAPI.GetItemPrice` (BBB's published API).
- Odds and eligibility: read at runtime from BootyBayBroker's own WoW Forever disenchant table
  via its `DisenchantBracket` method, so nothing is copied and odds stay current with BBB.
  That method is **not** part of BBB's published API (its `API.md` says the addon object isn't
  stable). If a BBB update changes it, the line silently disappears; update this addon.
- If BBB or its prices are missing, nothing errors: the line is hidden or says "no BBB price data yet".
- TOC `## Interface: 16001` (WoW Forever 1.60.1).
- Not tested in-game.

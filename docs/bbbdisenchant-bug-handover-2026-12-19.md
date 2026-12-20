# BBBDisenchant bug handover — 19 Dec 2026

Installed v0.3.0 manually into `_forever_/Interface/AddOns/BBBDisenchant` while WoW was running. Note: `/reload` did load the new addon in the Forever client.

Two Lua errors from BugGrabber (session 297):

1. `Interface/AddOns/BBBDisenchant/Core.lua:50: attempt to call a nil value`
   - tip was ShoppingTooltip1, which has no `GetItem` method in this client.
   - Stack: Core.lua:50 in AddLines (from :48), via TooltipDataHandler securecallfunction, TooltipComparisonManager SetItemTooltip, SetBagItem.

2. `Interface/AddOns/BBBDisenchant/Core.lua:60: attempt to call a nil value`
   - tip was GameTooltip, item Hunting Spear (20083), bracket row {51, 55, 14343, 1000}, mat=14343 (Large Radiant Shard), qty=1.
   - Line 60 is `GetItemInfo(mat)` — global GetItemInfo is nil in Forever; use `C_Item.GetItemInfo`.
   - Stack: Core.lua:60 in AddLines, via TooltipDataHandler, SetBagItem, ContainerFrame OnEnter.

Lena's local patch (deployed to Chris's PC for testing, not yet in the CurseForge zip):
- Guard `if not tip.GetItem then return end` in AddLines, and same guard in the price-update handler.
- Replace `GetItemInfo(mat)` with `(C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(mat)) or (GetItemInfo and GetItemInfo(mat))`.

Please review, bump version, and rebuild the zip for CurseForge once Chris confirms the tooltip line appears without errors.

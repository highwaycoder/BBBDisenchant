local ADDON = ...
BBBDisenchantDB = BBBDisenchantDB or {}

local AH_CUT = 0.95   -- 5% auction house cut (BBB's CRAFT_AH_CUT_BPS = 500)
-- AH deposit per listing: 60% of vendor price x stack size for a 24h listing on a faction AH
-- (Classic/Forever rates: 2h 5%, 8h 20%, 24h 60%; Forever's minimum is 1 copper). An estimate,
-- shown for stacks as money at risk only; it is refunded on sale, so it's never in the maths.
local DEPOSIT_24H = 0.60

local function api()
  local a = _G.BootyBayBrokerAPI
  if a and a.GetItemPrice then return a end
end

-- Copper for an item id or link, or nil. GetItemPrice returns copper, source, age.
local function Price(item)
  local a = api()
  if not a then return end
  if a.PricesReady and not a.PricesReady() then return end
  local ok, copper = pcall(a.GetItemPrice, item)   -- dot call, as API.md requires
  if ok and type(copper) == "number" and copper > 0 then return copper end
end

-- The game's coin icons, sized to the font (0:0) with a 2px gap after the number.
local GOLD   = [[|TInterface\MoneyFrame\UI-GoldIcon:0:0:2:0|t]]
local SILVER = [[|TInterface\MoneyFrame\UI-SilverIcon:0:0:2:0|t]]
local COPPER = [[|TInterface\MoneyFrame\UI-CopperIcon:0:0:2:0|t]]

-- e.g. 12[g] 40[s], 18[s] 75[c], 9[c]: copper is dropped once there's gold.
local function Money(c)
  local sign = c < 0 and "-" or ""
  c = math.floor(math.abs(c) + 0.5)
  local g, s, cu = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  if g > 0 then return sign .. g .. GOLD .. " " .. s .. SILVER end
  if s > 0 then return sign .. s .. SILVER .. " " .. cu .. COPPER end
  return sign .. cu .. COPPER
end

local function ItemId(link) return tonumber(link:match("item:(%d+)")) end

-- BBB's addon object (not part of its published API contract, so every use is guarded).
-- It holds the WoW Forever odds and the eligibility checks; we read them rather than copy them.
local function BBBAddon()
  local stub = _G.LibStub
  local ace = stub and stub("AceAddon-3.0", true)
  return ace and ace:GetAddon("BootyBayBroker", true)
end

-- Returns the bracket row {minIlvl, maxIlvl, matId, weight, ...}, or nil if the item
-- can't be disenchanted (or BBB doesn't offer its table). Weights are expected quantity
-- per disenchant in thousandths.
local function Bracket(link, id)
  local bbb = BBBAddon()
  if not bbb or type(bbb.DisenchantBracket) ~= "function" then return end
  local ok, row = pcall(bbb.DisenchantBracket, bbb, id, link)
  if ok and type(row) == "table" then return row end
end

-- Global GetItemInfo is nil in Forever; C_Item.GetItemInfo is the real one. Same returns.
local function ItemInfo(item)
  if C_Item and C_Item.GetItemInfo then return C_Item.GetItemInfo(item) end
  if GetItemInfo then return GetItemInfo(item) end
end

local function PricesReady()
  local a = api()
  if not a then return false end
  if not a.PricesReady then return true end
  local ok, ready = pcall(a.PricesReady)
  return ok and ready and true or false
end

-- Bound items (or bind-on-pickup loot) can't be auctioned. The client's own strings are
-- compared against the tooltip's text lines, so this works in any locale.
local BOUND = {}
for _, k in ipairs({"ITEM_SOULBOUND", "ITEM_BIND_ON_PICKUP", "ITEM_BIND_QUEST", "ITEM_ACCOUNTBOUND",
                    "ITEM_BNETACCOUNTBOUND", "ITEM_BIND_TO_ACCOUNT", "ITEM_BIND_TO_BNETACCOUNT"}) do
  if type(_G[k]) == "string" then BOUND[_G[k]] = true end
end
local function IsBound(tip)
  local name = tip.GetName and tip:GetName()
  if not name or not tip.NumLines then return false end
  for i = 2, tip:NumLines() do
    local fs = _G[name .. "TextLeft" .. i]
    local text = fs and fs:GetText()
    if text and BOUND[text] then return true end
  end
  return false
end

-- Size of the hovered stack (not total owned), from the frame the tooltip is anchored to.
-- Bag slots: ask the container API. Other item buttons (bank, mail, loot, merchant) keep the
-- count SetItemButtonCount stored on them. Anything else: 1.
local function StackCount(tip)
  local owner = tip.GetOwner and tip:GetOwner()
  if type(owner) ~= "table" then return 1 end
  if owner.GetBagID and owner.GetID and C_Container and C_Container.GetContainerItemInfo then
    local ok, info = pcall(function() return C_Container.GetContainerItemInfo(owner:GetBagID(), owner:GetID()) end)
    if ok and type(info) == "table" and type(info.stackCount) == "number" and info.stackCount >= 1 then
      return info.stackCount
    end
  end
  local n = rawget(owner, "count")
  if type(n) == "number" and n >= 1 then return math.floor(n) end
  return 1
end

-- Recommendation rule (see README): auction/disenchant must beat vendor by >= 20% AND >= 10s.
-- Between auction and disenchant take the higher, but within 10% prefer disenchant for greens.
local MARGIN, MIN_GAIN, TIE = 1.2, 1000, 0.1
local function Recommend(vendor, auction, de, preferDE)
  local function beats(v) return v and (not vendor or (v >= vendor * MARGIN and v - vendor >= MIN_GAIN)) end
  local a, d = beats(auction) and auction, beats(de) and de
  if a and d then
    if preferDE and math.abs(a - d) <= TIE * math.max(a, d) then return "Disenchant", d end
    if a > d then return "Auction", a end
    return "Disenchant", d
  end
  if a then return "Auction", a end
  if d then return "Disenchant", d end
  if vendor and (auction or de) then return "Vendor", vendor end   -- nothing estimated: no advice
end

local function AddLines(tip)
  if BBBDisenchantDB.hidden or tip.bbbdeDone then return end
  if not tip.GetItem then return end
  local _, link = tip:GetItem()
  if not link then return end
  local id = ItemId(link)
  if not id then return end
  local row = Bracket(link, id)             -- nil unless disenchantable (and BBB is loaded)
  local ready = PricesReady()
  local bound = IsBound(tip)
  local own = ready and not bound and (Price(link) or Price(id))   -- per item
  if not row and not own then return end   -- plain vendor trash: no new lines
  tip.bbbdeDone = true
  -- Per item by default; holding Shift prices the whole hovered stack (as the default UI and
  -- Auctionator do).
  local stack = StackCount(tip)
  local count = (IsShiftKeyDown and IsShiftKeyDown()) and stack or 1

  -- Disenchant: expected material value after AH cut; nil if any material is unpriced.
  local de, parts
  if row then
    local total, priced = 0, true
    parts = {}
    for i = 3, #row, 2 do
      local mat, qty = row[i], row[i + 1] / 1000   -- expected quantity per disenchant
      local name = ItemInfo(mat) or ("item " .. mat)
      parts[#parts + 1] = ("%s x%.2g"):format(name, qty)
      local p = Price(mat)
      if p then total = total + qty * p else priced = false end
    end
    if priced then de = total * AH_CUT * count end   -- gear doesn't stack; if it does, multiply
  end

  if not ready then   -- BBB prices not loaded yet: v0.3 behaviour, disenchant line only
    tip:AddLine("Disenchant: no BBB price data yet", 0.6, 0.6, 0.6)
  else
    -- Values are for `count` items: 1, or the whole hovered stack while Shift is held.
    local _, _, quality, _, _, _, _, _, _, _, sell = ItemInfo(link)
    local unit = type(sell) == "number" and sell > 0 and sell or nil
    local vendor = unit and unit * count
    local auction = own and own * count * AH_CUT or nil   -- net of the 5% cut only

    -- One row per value, label left and amount right like the game's own "Sell Price".
    -- Which rows appear depends only on the item, never on Shift, so pressing Shift changes
    -- numbers in place instead of reshuffling the tooltip.
    local L, V, G = {0.4, 0.8, 1}, {1, 1, 1}, {0.6, 0.6, 0.6}
    local function Row(label, amount, lc, vc)
      lc, vc = lc or L, vc or V
      tip:AddDoubleLine(label, amount, lc[1], lc[2], lc[3], vc[1], vc[2], vc[3])
    end

    if stack > 1 then
      if count > 1 then Row(("Stack of %d"):format(stack), "release Shift: per item", G, G)
      else Row("Per item", ("hold Shift: stack of %d"):format(stack), G, G) end
    end
    if vendor then Row("Vendor", Money(vendor)) end
    if not bound then
      if auction then Row("Auction (after 5% cut)", "~" .. Money(auction))
      else Row("Auction", "no price data", L, G) end
      -- Deposit for one 24h listing: refunded on sale, so shown as money at risk and never
      -- subtracted. Stacks only (in both Shift states, so the row doesn't come and go).
      if stack > 1 and auction then
        Row("  deposit at risk (24h)", unit and Money(math.max(1, math.floor(unit * count * DEPOSIT_24H))) or "unknown", G, G)
      end
    end
    if row then
      if de then Row("Disenchant (expected)", "~" .. Money(de)) else Row("Disenchant", "no price data", L, G) end
    end

    local action, value = Recommend(vendor, auction, de, row and quality == 2)
    if action then
      local gold = {1, 0.82, 0}
      Row("Best: " .. action, (action == "Vendor" and "" or "~") .. Money(value), gold, gold)
    end
  end
  if parts then tip:AddLine("Avg yield: " .. table.concat(parts, " · "), 0.7, 0.7, 0.7, true) end
  tip:Show()
end

local function Hook(tip)
  if tip:HasScript("OnTooltipSetItem") then tip:HookScript("OnTooltipSetItem", AddLines) end
  tip:HookScript("OnTooltipCleared", function(t) t.bbbdeDone = nil end)
end
for _, name in ipairs({"GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2"}) do
  local t = _G[name]; if t then Hook(t) end
end
if TooltipDataProcessor and Enum and Enum.TooltipDataType then
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddLines)
end

-- Rebuild the item tooltip that's showing, so our lines are recomputed (prices, Shift state).
-- RefreshData where the client has it; otherwise re-run the hovered frame's OnEnter.
local function Refresh()
  local tip = GameTooltip
  if not (tip and tip:IsShown() and tip.GetItem and tip:GetItem()) then return end
  tip.bbbdeDone = nil
  if tip.RefreshData then pcall(tip.RefreshData, tip) return end
  local owner = tip:GetOwner()
  local onEnter = owner and owner.GetScript and owner:GetScript("OnEnter")
  if onEnter and owner:IsMouseOver() then pcall(onEnter, owner) end
end

-- Prices are read at hover time, so nothing is cached; refresh on price updates and Shift.
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("MODIFIER_STATE_CHANGED")
f:SetScript("OnEvent", function(_, event, key)
  if event == "MODIFIER_STATE_CHANGED" then
    if key == "LSHIFT" or key == "RSHIFT" then Refresh() end
    return
  end
  local a = api()
  if a and a.RegisterForPriceUpdate then a.RegisterForPriceUpdate(ADDON, Refresh) end
end)

SLASH_BBBDE1 = "/bbbde"
SlashCmdList.BBBDE = function()
  BBBDisenchantDB.hidden = not BBBDisenchantDB.hidden
  print("BBB Disenchant lines: " .. (BBBDisenchantDB.hidden and "hidden" or "shown"))
end

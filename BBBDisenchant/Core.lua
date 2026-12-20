local ADDON = ...
BBBDisenchantDB = BBBDisenchantDB or {}

local AH_CUT = 0.95   -- 5% auction house cut (BBB's CRAFT_AH_CUT_BPS = 500)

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

local function Money(c)
  c = math.floor(c + 0.5)
  local g, s = math.floor(c / 10000), math.floor(c / 100) % 100
  if g > 0 then return ("%dg %ds"):format(g, s) end
  if s > 0 then return ("%ds"):format(s) end
  return ("%dc"):format(c)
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

local function AddLines(tip)
  if BBBDisenchantDB.hidden or tip.bbbdeDone then return end
  if not tip.GetItem then return end
  local _, link = tip:GetItem()
  if not link then return end
  local id = ItemId(link)
  local row = id and Bracket(link, id)
  if not row then return end
  tip.bbbdeDone = true

  local total, priced, parts = 0, true, {}
  for i = 3, #row, 2 do
    local mat, qty = row[i], row[i + 1] / 1000   -- expected quantity per disenchant
    local name = (C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(mat)) or (GetItemInfo and GetItemInfo(mat)) or ("item " .. mat)
    parts[#parts + 1] = ("%s x%.2g"):format(name, qty)
    local p = Price(mat)
    if p then total = total + qty * p else priced = false end
  end

  if priced then
    local net = total * AH_CUT
    local r, g, b = 0.4, 0.8, 1
    local own = Price(link) or Price(id)
    if own then
      if net > own * AH_CUT then r, g, b = 0.2, 1, 0.2 else r, g, b = 1, 0.3, 0.3 end
    end
    tip:AddLine(("Disenchant: ~%s (expected, after AH cut)"):format(Money(net)), r, g, b)
  else
    tip:AddLine("Disenchant: no BBB price data yet", 0.6, 0.6, 0.6)
  end
  tip:AddLine("Avg yield: " .. table.concat(parts, " · "), 0.7, 0.7, 0.7, true)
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

-- Prices are read at hover time, so nothing is cached; re-show the tooltip on updates.
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  local a = api()
  if a and a.RegisterForPriceUpdate then
    a.RegisterForPriceUpdate(ADDON, function()
      local tip = GameTooltip
      if tip and tip:IsShown() and tip.GetItem and tip:GetItem() then tip.bbbdeDone = nil; tip:Show() end
    end)
  end
end)

SLASH_BBBDE1 = "/bbbde"
SlashCmdList.BBBDE = function()
  BBBDisenchantDB.hidden = not BBBDisenchantDB.hidden
  print("BBB Disenchant line: " .. (BBBDisenchantDB.hidden and "hidden" or "shown"))
end

-- Incremental, positive-only ownership. No native inventory/journal enumeration.
local M = {}
local items = require('iconic-items')
local keys = {}
-- These exact records also belong to playable replacements in flashbacks.
-- Legacy positives have no owner. Keep them intact, but require a new V/stash
-- observation for these three identities, even after the story moves forward.
local shared = {
  ['Items.Preset_Knife_Kurtz_1']=true,
  ['Items.Preset_Metel_Kurt']=true,
  ['Items.Preset_Silverhand_3516']=true,
}
for _, item in ipairs(items) do
  keys[item.itemId] = shared[item.itemId] and item.key:gsub('_item_', '_vi_item_') or item.key
end
function M.key(id) return keys[id] end
-- Older saves can hold the crafted tier instead of the original pickup.
-- Match only exact tier records present in the native iconic index.
function M.attachTiers(items)
  for _,item in ipairs(items) do
    local id=item.itemId or item.item
    if keys[id] and not shared[id] and not item.journalShard and not (item.reference and item.journal)
      and not item.rewardUncertain and not item.sourceUncertain then
      for _,suffix in ipairs({'_Rare','_Epic','_Legendary'}) do
        local tier=id..suffix
        if keys[tier] then
          local aliases=item.itemAliases or {}
          local found=false
          for _,alias in ipairs(aliases) do if alias==tier then found=true;break end end
          if not found then aliases[#aliases+1]=tier end
          item.itemAliases=aliases
        end
      end
    end
  end
end

local function equipped(ts,player)
  local weapon=ts:GetItemInSlot(player,TweakDBID.new('AttachmentSlots.WeaponRight'))
  if weapon then return ItemID.GetTDBID(weapon:GetItemID()) end
end
function M.inHand(frame,ts,player,record)
  if not frame.handChecked then
    frame.handChecked=true
    local ok,id=pcall(equipped,ts,player)
    if ok then frame.hand=id end
  end
  return frame.hand~=nil and frame.hand==record
end
function M.cardKey(item)
  if shared[item.itemId] then return keys[item.itemId] end
  return 'hc_finder_v1_seen_'..tostring(item.id)
end
-- Same check as UIInventoryScriptableSystem.OnPlayerAttach. Both callers
-- are protected by pcall, so a failed bridge call cannot award anything.
function M.isV(player)
  if not player then return false end
  if player.IsReplacer then return player:IsReplacer() == false end
  if player.GetRecordID then return player:GetRecordID() == TweakDBID.new('Character.Player_Puppet_Base') end
  return type(player)=='table' -- plain Lua adapters without native identity methods
end
function M.observed(item, read)
  local ids = {item.itemId}
  for _, id in ipairs(item.itemAliases or {}) do ids[#ids + 1] = id end
  for _, id in ipairs(ids) do
    if keys[id] then
      local ok, value = pcall(read, keys[id])
      if ok and value == 1 then return true end
    end
  end
  return false
end
function M.step(cursor, count, read, write, hasItem)
  cursor = cursor or 1
  for _ = 1, math.min(count or 8, #items) do
    local item = items[cursor]
    cursor = cursor % #items + 1
    local ok, seen = pcall(read, keys[item.itemId])
    if ok and type(seen) == 'number' and seen == 0 then
      local found, owned = pcall(hasItem, item.itemId)
      if found and owned == true then pcall(write, keys[item.itemId], 1) end
    end
  end
  return cursor
end
return M

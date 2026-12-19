-- Ordinary shards UI requires a carried crackable item and an Inactive onscreen.
local allowed={}
for _,item in ipairs(require('decryption-routes'))do
  for _,id in ipairs(item.decryptionItemIds or {item.decryptionItemId})do allowed[id]=item.journalShard end
end
local M={}
function M.probe(game,item)
  if not item or allowed[item.decryptionItemId]~=item.journalShard or not item.decryptionItemId then return 'unknown' end
  local ok,state=pcall(function()
    local manager=game.GetJournalManager()
    local entry=manager:GetEntryByString(item.journalShard,'gameJournalOnscreen')
    if not entry then return 'unknown' end
    if manager:GetEntryState(entry)~=Enum.new('gameJournalEntryState','Inactive') then return 'unknown' end
    local player=game.GetPlayer();if not player then return 'unknown' end
    local unknown=false
    for _,id in ipairs(item.decryptionItemIds or {item.decryptionItemId})do
      if allowed[id]~=item.journalShard then return 'unknown' end
      local good,quantity=pcall(function()return game.GetTransactionSystem():GetItemQuantity(player,ItemID.CreateQuery(TweakDBID.new(id)))end)
      if not good or type(quantity)~='number' or quantity%1~=0 or quantity<0 or quantity>2147483647 then unknown=true
      elseif quantity>0 then return 'available' end
    end
    return unknown and 'unknown' or 'unavailable'
  end)
  return ok and state or 'unknown'
end
-- Try the saved owner ID even when the object isn't streamed. The two
-- adjacent cases share a sector, so query both for the exact item.
local pair={'12458774955679890150','11886723188131577186'}
local sources={
  ['Items.we_ep1_05_drone_shard_001']=pair,
  ['Items.we_ep1_05_drone_shard_003']=pair,
  ['Items.we_ep1_05_drone_shard_002']={'7408122124511255813'},
  ['Items.sts_ep1_10_crackable_shard']={'15324079625047555541'},
}
local hashes={}
for _,ids in pairs(sources) do
  for _,id in ipairs(ids) do
    local compile=loadstring or load
    local literal=compile('return '..id..'ULL')
    if literal then hashes[id]=literal() end
  end
end
function M.inWorld(game,id)
  if not sources[id] then return false end
  for _,key in ipairs(sources[id]) do
    local ok,found=pcall(function()
      if not hashes[key] then return false end
      local owner=EntityID.new({hash=hashes[key]})
      local tx=game.GetTransactionSystem()
      local query=ItemID.CreateQuery(TweakDBID.new(id))
      local live,entity=pcall(function()return game.FindEntityByID(owner)end)
      local n
      if live and entity then
        n=tx:GetItemQuantity(entity,query)
      else
        local data=tx:GetItemDataByOwnerEntityId(owner,query)
        if not data then return false end
        n=data:GetQuantity()
      end
      return type(n)=='number' and n>0 and n%1==0 and n<=2147483647
    end)
    if ok and found then return true end
  end
  return false
end
return M

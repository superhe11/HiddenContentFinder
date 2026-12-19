-- Exact positive inventory additions supplement periodic scans, including fast crafting/equipping.
local parts=require('collection-targets')
local iconic=require('iconic-ownership')
local M={}
function M.build(items)
  local byId,rows={},{}
  local function add(id,key)
    if not id then return end
    local row=byId[id]
    if not row then row={id=id,keys={}};byId[id]=row;rows[#rows+1]=row end
    row.keys[key]=true
  end
  for _,item in ipairs(items)do
    if not item.reference and not item.journalShard then
      local key=iconic.cardKey(item)
      add(item.itemId,key)
      for _,alias in ipairs(item.itemAliases or {})do add(alias,key)end
    end
    for _,target in ipairs(item.collectionTargets or {})do add(target.itemId,parts.keyFor(item,target))end
  end
  for _,item in ipairs(require('iconic-items'))do add(item.itemId,iconic.key(item.itemId))end
  return rows
end
function M.capture(game,rows,owner,event)
  local ok,count=pcall(function()
    local player=game.GetPlayer()
    if not owner or not event or not iconic.isV(player) then return 0 end
    local hash=owner:GetEntityID().hash
    local kind=type(hash)
    if (kind~='number' and kind~='cdata') or hash==0 then return 0 end
    if kind=='number' and (hash~=hash or hash>9007199254740991 or hash<0 or hash%1~=0) then return 0 end
    if hash~=player:GetEntityID().hash then return 0 end
    local quantity=event.currentQuantity
    if type(quantity)~='number' or quantity~=quantity or quantity<=0 or quantity>2147483647 or quantity%1~=0 then return 0 end
    if ItemID.IsValid(event.itemID)~=true then return 0 end
    local id=ItemID.GetTDBID(event.itemID)
    local facts=game.GetQuestsSystem();local written=0
    for _,row in ipairs(rows)do
      if not row.value then row.value=TweakDBID.new(row.id)end
      if id==row.value then
        for key in pairs(row.keys)do
          local known,value=pcall(function()return facts:GetFactStr(key)end)
          if known and value==0 then
            local saved=pcall(function()facts:SetFactStr(key,1)end)
            if saved then written=written+1 end
          end
        end
      end
    end
    return written
  end)
  return ok and count or 0
end
return M

-- Encrypted previews also set visited. Only fresh, unencrypted native read events
-- can record these readings; old visited flags alone are ambiguous.
local M={}
local protected={}
for _,item in ipairs(require('decryption-routes'))do protected[item.journalShard]=item end
function M.protects(path)return path~=nil and protected[path]~=nil end
local function key(item)return 'hc_finder_v1_read_c_'..item.id:gsub('^c_','') end
function M.observed(game,path)
  local item=protected[path];if not item then return false end
  local ok,value=pcall(function()return game.GetQuestsSystem():GetFactStr(key(item))end)
  return ok and value==1
end
local function hash(value)
  if type(value)~='number' or value%1~=0 or value< -2147483648 or value>4294967295 then return nil end
  return value%4294967296
end
function M.capture(game,data,popup)
  local ok=pcall(function()
    if not data then return end
    local wanted
    if popup then
      if data.isCrypted~=false or not data.entry then return end
      wanted=hash(game.GetJournalManager():GetEntryHash(data.entry))
    else
      if data.m_group~=false or not data.m_data or data.m_data.m_isCrypted~=false then return end
      wanted=hash(data.m_data.m_hash)
    end
    if not wanted then return end
    local manager=game.GetJournalManager()
    for _,item in ipairs(require('decryption-routes'))do
      local entry=manager:GetEntryByString(item.journalShard,'gameJournalOnscreen')
      if entry and hash(manager:GetEntryHash(entry))==wanted
        and manager:GetEntryState(entry)==Enum.new('gameJournalEntryState','Active')
        and manager:IsEntryVisited(entry)==true then
        game.GetQuestsSystem():SetFactStr(key(item),1)
        return
      end
    end
  end)
  return ok
end
function M.install(observe,game)
  if type(observe)~='function' then return end
  observe('ShardsMenuGameController','OnShardSelectedEvent',function(_,event)M.capture(game,event,false)end)
  observe('PopupsManager','OnShardRead',function(_,event)M.capture(game,event,true)end)
end
return M

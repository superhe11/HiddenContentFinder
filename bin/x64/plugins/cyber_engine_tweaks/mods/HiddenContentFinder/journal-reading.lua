-- Native shards UI lists Active onscreens; IsEntryVisited separately proves opening.
local M={}
function M.probe(game,path)
  local info={}
  if not path then return info end
  local ok,manager,entry=pcall(function()
    local manager=game.GetJournalManager()
    return manager,manager:GetEntryByString(path,'gameJournalOnscreen')
  end)
  if not ok or not manager or not entry then return info end
  local good,visited=pcall(function()return manager:IsEntryVisited(entry)end)
  if good and type(visited)=='boolean' then info.visited=visited end
  local known,available=pcall(function()
    local state=manager:GetEntryState(entry)
    if state==Enum.new('gameJournalEntryState','Active') then return true end
    for _,name in ipairs({'Inactive','Succeeded','Failed'})do
      if state==Enum.new('gameJournalEntryState',name) then info.inactive=name=='Inactive';return false end
    end
  end)
  if known and type(available)=='boolean' then info.available=available end
  return info
end
-- Called only by the user's Read button; never activates or marks a journal entry.
function M.open(game,path)
  if not path then return false end
  local ok,queued=pcall(function()
    local manager=game.GetJournalManager()
    local entry=manager:GetEntryByString(path,'gameJournalOnscreen')
    if not entry or manager:GetEntryState(entry)~=Enum.new('gameJournalEntryState','Active') then return false end
    local event=NewObject('NotifyShardRead')
    event.entry=entry
    event.title=entry:GetTitle()
    event.text=entry:GetDescription()
    event.m_imageId=entry:GetIconID()
    event.isCrypted=false
    game.GetUISystem():QueueEvent(event)
    return true
  end)
  return ok and queued==true
end
return M

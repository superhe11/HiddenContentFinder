-- Explicit user navigation only. Native quest progress is never changed here.
local data=require('quest-navigation-data')
local M={}
local bunker='ep1/quests/main_quest/q305_bunker'
function M.withoutMap(item)
  return item.collectionQuest==bunker or item.weaponQuest==bunker or item.mapDuring==bunker
end
local function binding(item)
  if type(item)~='table' or item.journalShard then return nil end
  if item.reference then
    local path=item.navigationQuest
    if not item.journal and path and data.referenceQuests[item.vehicle]==path then return path end
    return nil
  end
  if item.objective then
    local quest=data.objectives[item.objective]
    if quest then return quest,item.objective end
    return nil
  end
  local quest=item.collectionQuest or item.weaponQuest or item.branchQuest or item.journal
  if quest and data.quests[quest] then return quest end
end
function M.pathFor(item)
  if type(item)~='table' then return nil end
  if item.hintOnly or M.withoutMap(item) then return nil end
  return binding(item)
end
-- A hidden-condition hint retires when the game reveals its own objective.
-- Only exact generated same-quest disclosure bindings may be read here.
function M.disclosureState(game,item)
  if type(item)~='table' then return 'unknown' end
  local guard=item.untilObjective
  if not guard then return 'hidden' end
  local root=item.collectionQuest or item.disclosureQuest
  local owner=data.objectives[item.objective] or (root and data.quests[root] and root)
  if not owner or not data.disclosureObjectives or data.disclosureObjectives[guard]~=owner then return 'unknown' end
  local ok,result=pcall(function()
    local manager=game.GetJournalManager()
    local entry=manager:GetEntryByString(guard,'gameJournalQuestObjective')
    if not entry then return 'unknown' end
    local value=manager:GetEntryState(entry)
    for _,name in ipairs({'Active','Succeeded','Failed','Inactive'})do
      local state=Enum.new('gameJournalEntryState',name)
      if state~=nil and value==state then return name=='Inactive' and 'hidden' or 'disclosed' end
    end
    return 'unknown'
  end)
  return ok and result or 'unknown'
end
-- Read-only eligibility for an exact optional-objective reminder.
function M.objectiveState(game,item)
  if type(item)~='table' then return 'unknown' end
  if item.untilObjective then
    local state=M.disclosureState(game,item)
    if state~='hidden' then return state=='disclosed' and 'inactive' or 'unknown' end
  end
  local path,specific=binding(item)
  if not path or not specific then return 'unknown' end
  local row
  for _,candidate in ipairs(data.quests[path] or {})do if candidate.path==specific then row=candidate;break end end
  if not row then return 'unknown' end
  local ok,result=pcall(function()
    local manager=game.GetJournalManager()
    local active=Enum.new('gameJournalEntryState','Active')
    if not manager or active==nil then return 'unknown' end
    local function state(p,kind)
      local entry=manager:GetEntryByString(p,kind)
      if not entry then return 'unknown' end
      local value=manager:GetEntryState(entry)
      if value==active then return 'active' end
      for _,name in ipairs({'Inactive','Succeeded','Failed'})do
        local closed=Enum.new('gameJournalEntryState',name)
        if closed~=nil and value==closed then return 'inactive' end
      end
      return 'unknown'
    end
    local objective=state(specific,'gameJournalQuestObjective')
    if objective~='active' then return objective end
    local quest=state(path,'gameJournalQuest')
    if quest~='active' then return quest end
    for _,container in ipairs(row.containers)do
      local phase=state(container,'gameJournalQuestPhase')
      if phase~='active' then return phase end
    end
    return 'active'
  end)
  return ok and result or 'unknown'
end
function M.request(game,item)
  if type(item)~='table' then return 'unavailable' end
  if item.hintOnly then return 'unavailable' end
  if item.untilObjective then
    if M.disclosureState(game,item)~='hidden' then return 'unavailable' end
    if item.objective and M.objectiveState(game,item)~='active' then return 'unavailable' end
  end
  local path,specific=M.pathFor(item)
  if not path then return 'unavailable' end
  local ok,result=pcall(function()
    local manager=game.GetJournalManager()
    local active=Enum.new('gameJournalEntryState','Active')
    if active==nil then return 'unavailable' end
    local cache={}
    local function entry(p,kind)
      if cache[p]~=nil then return cache[p] or nil end
      local e=manager:GetEntryByString(p,kind)
      if not e or manager:GetEntryState(e)~=active then cache[p]=false;return nil end
      cache[p]=e;return e
    end
    local quest=entry(path,'gameJournalQuest')
    if not quest then return 'unavailable' end
    local first,firstRow
    for _,row in ipairs(data.quests[path])do
      if not specific or row.path==specific then
        local available=true
        for _,container in ipairs(row.containers)do
          if not entry(container,'gameJournalQuestPhase') then available=false;break end
        end
        local objective=available and entry(row.path,'gameJournalQuestObjective') or nil
        if objective then
          local tracked=manager:IsEntryTracked(objective)
          if type(tracked)~='boolean' then return 'unavailable' end
          if tracked then return 'already_tracked' end
          if not first then first,firstRow=objective,row end
        end
      end
    end
    if not first then return 'unavailable' end
    -- Recheck at the action boundary, not a stale drawing-time availability flag.
    if manager:GetEntryState(quest)~=active or manager:GetEntryState(first)~=active then return 'unavailable' end
    for _,container in ipairs(firstRow.containers)do
      if manager:GetEntryState(cache[container])~=active then return 'unavailable' end
    end
    if item.untilObjective and M.objectiveState(game,item)~='active' then return 'unavailable' end
    manager:TrackEntry(first)
    return manager:IsEntryTracked(first)==true and 'tracked' or 'not_confirmed'
  end)
  return ok and result or 'unavailable'
end
return M

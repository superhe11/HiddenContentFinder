-- The solo route leaves the rooftop objective active, even in the epilogue.
-- One More Gig reloads an earlier save. Give that save a lineage key before
-- Embers and keep only confirmed solo completions across the rollback.
local M={}
local root='quests/meta/02_sickness'
local solo='quests/meta/09_solo'
local key='hc_finder_v1_finale_lineage'
local fileName='solo-history.txt'
local history
local function readHistory()
  local seen={}
  local f=io.open(fileName,'r')
  if f then
    local text=f:read('*a') or ''
    f:close()
    for token in text:gmatch('[^\r\n]+') do
      if token:match('^%d+$') then seen[token]=true end
    end
  end
  return seen
end
local function remember(id)
  if history[id] then return end
  local f=io.open(fileName,'a')
  if not f then return end
  f:write(id..'\n')
  f:close()
  history[id]=true
end
local function soloState(journal)
  local ok,state=pcall(journal,solo)
  if ok then return state end
end
function M.started(read,journal)
  local ok,value=pcall(read,'q115_v_johnny_solo_ending')
  if ok and type(value)=='number' and value>0 then return true end
  local state=soloState(journal)
  return state=='active' or state=='succeeded'
end
function M.pastChoice(read,journal)
  if read and (read('q115_02b_made_final_choice') or 0)>0 then return true end
  if M.started(read,journal) then return true end
  for _,q in ipairs({'q115_afterlife','q115_rogues_last_flight','q114_01_nomad_initiation','q113_rescuing_hanako','q116_cyberspace'}) do
    local state=journal('quests/main_quest/act_01/'..q)
    if state=='active' or state=='succeeded' then return true end
  end
  return false
end
local function check(read,journal)
  local id=read(key)
  if type(id)~='number' then return false end
  local recovered=false
  if id==0 and journal(root..'/q115/02_meet_hanako','gameJournalQuestObjective')=='active'
    and read('q115_point_of_no_return')==0 and read('sq032_johnny_friend')==1
    and not M.pastChoice(read,journal) then
    history=history or readHistory()
    local migrate=require('content-sources').importedSolo
    recovered=migrate and migrate(read) or false
    repeat id=math.random(100000000,999999999) until not history[tostring(id)]
    local q=Game.GetQuestsSystem()
    q:SetFactStr(key,id)
    if q:GetFactStr(key)~=id then return false end
  end
  if id>0 then
    history=history or readHistory()
    if recovered or soloState(journal)=='succeeded' then remember(tostring(id)) end
    if history[tostring(id)] then return true end
  end
  return false
end
function M.completed(read,journal)
  local ok,recorded=pcall(check,read,journal)
  return (ok and recorded) or M.started(read,journal)
end
return M

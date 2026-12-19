local i18n = require('i18n')
local iconicPickups = require('iconic-pickups')
local data = require('missable-warnings')
local soloEnding = require('solo-ending')
local voodooEntryRoutes = require('voodoo-entry-routes')
local weaponBranches = require('weapon-branches')
-- Warn while a quest with missable hidden content is running (data: missable-warnings.lua).
-- Decision warnings name the mutually exclusive rewards before the choice.
local M = {}
-- Send the actual pickup instruction in the native notification.
local pickups={}
for _,row in ipairs(iconicPickups) do
  pickups[row.id:gsub('^c_', '')]=row.hint
end
local twins='ep1/quests/main_quest/q304_netrunners'
local roof='quests/meta/02_sickness'
local listen,download='c_voodoo_eavesdrop','c_voodoo_download'
local function nextTwinCard(journal,read)
  if not read or read('q304_05_slider_stash_info_downloaded')>0 or read('q304_05_downloads_done')>0 then return end
  if read('q304_04_netrunner_intel')>0 then return download end
  local state=journal(twins..'/04_entering_stadium/06b_take_control_of_the_car','gameJournalQuestObjective')
  if state=='inactive' or state=='active' then return listen end
end

-- Keep the actual saved selection intact so picking a different card clears it.
function M.twinStage(warnings)
  for _,w in ipairs(warnings) do if w.path==twins then return w.cards[1] end end
end

-- readJournal(path) -> 'active' | 'inactive' | 'succeeded' | 'failed' | 'unknown'
-- isOpen(id) -> true when the card exists in the mod and is not done yet.
function M.active(readJournal, isOpen, readFact)
  local out = {}
  for _, quest in ipairs(data) do
    local branch=weaponBranches
    if readJournal(quest.path) == 'active' and (quest.path~=roof or
      (branch.focus(roof,readJournal) and not soloEnding.pastChoice(readFact,readJournal))) then
      local open = {}
      local stage=quest.path==twins and nextTwinCard(readJournal,readFact)
      for _,id in ipairs(quest.cards) do
        if (quest.path~=twins or id==stage) and isOpen(id) then open[#open+1]=id end
      end
      local message=readFact and branch.warning(quest.path,readFact)
      -- A later reward can still be lost even if the stadium pickups are owned.
      if #open>0 or message then
        out[#out+1]={path=quest.path,title=quest.title,cards=open,informationOnly=#open==0,
          message=message,stage=stage,focus=message and branch.focus(quest.path,readJournal)}
      end
    end
  end
  if readFact then
    for _,warning in ipairs(weaponBranches.additional(readJournal,readFact))do out[#out+1]=warning end
  end
  return out
end

function M.message(warning)
  if warning.stage then
    for _,step in ipairs(voodooEntryRoutes) do
      if step.id==warning.stage or 'c_'..step.id==warning.stage then return i18n.t(step.hint) end
    end
  end
  if warning.message then return i18n.t(warning.message) end
  for _,id in ipairs(warning.cards or {}) do
    local hint=pickups[id:gsub('^c_', '')]
    if hint then return i18n.t(hint) end
  end
  return i18n.f('В задании «%s» есть то, что легко пропустить. Подсказка — в окне мода.', warning.title)
end

-- Native on-screen warning (the same blackboard the game's own UI warnings use).
function M.notify(text)
  return pcall(function()
    local msg = SimpleScreenMessage.new()
    msg.isShown = true
    msg.duration = 8
    msg.message = text
    local defs = GetAllBlackboardDefs()
    Game.GetBlackboardSystem():Get(defs.UI_Notifications):SetVariant(defs.UI_Notifications.WarningMessage, ToVariant(msg), true)
  end)
end

-- The native channel holds a single message. Prefer the imminent decision
-- and remind once at its objective even if we already warned at quest start.
function M.step(readJournal, isOpen, warned, readFact)
  local list = M.active(readJournal, isOpen, readFact)
  local best,priority=nil,0
  for _,w in ipairs(list)do
    local key=w.stage or w.focus and w.path..'#choice' or w.path
    local rank=(w.focus or w.stage) and 3 or w.message and 2 or 1
    if not warned[key] and rank>priority then best,priority=w,rank end
  end
  if best and M.notify(M.message(best)) then
    warned[best.stage or best.path]=true
    if best.focus then warned[best.path..'#choice']=true end
  end
  return list
end

return M

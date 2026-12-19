local M={}
local endings={
 'ep1/contacts/mws_cz_14_robot/mws_cz_14_ending1/mws_cz_14_ending1_01_help_request',
 'ep1/contacts/mws_cz_14_robot/mws_cz_14_ending2/mws_cz_14_ending2_01_robot_status_update',
 'ep1/contacts/mws_cz_14_robot/mws_cz_14_ending3/mws_cz_14_ending3_01_robot_recovered',
}
-- The wipe-memory photo points inside the factory, not the public market.
local factory='ep1/quests/street_stories/sts_ep1_07'
function M.factory(read,journal,objective)
 local state=journal(factory)
 if state=='succeeded' or state=='failed' or read('sts_ep1_07_finished')>0 or read('sts_ep1_07_main_location_cleanup_done')>0 then
  return 'closed','Тайник был на заводе во время заказа «Путь к искуплению».'
 end
 if state=='inactive' then
  if read('q304_done')>0 then return 'conditions','Возьми заказ «Путь к искуплению» на стадионе и поговори с Нел Спрингер.' end
  return 'later','После «Судного дня» возьми заказ «Путь к искуплению» на стадионе.'
 end
 if state~='active' then return 'unknown' end
 local function at(suffix)return objective(factory..'/sts_ep1_07/'..suffix,'gameJournalQuestObjective')end
 local inside=at('get_inside')
 if inside=='active' or inside=='succeeded' or at('01b_talk_with_the_client')=='succeeded' then return 'available' end
 return 'conditions','Поговори с Нел Спрингер на стадионе, чтобы получить код от завода.'
end
function M.closed(item,read,message)
 if item.id~='c_ironclad_reward_1' and item.id~='c_ironclad_reward_2' then return end
 local outcome=read('hc_finder_v1_ironclad_outcome')
 if outcome==0 and message then
  for i,path in ipairs(endings)do
   local state=message(path)
   if state=='active' or state=='succeeded' then outcome=i;break end
  end
 end
 if outcome>0 and item.id~='c_ironclad_reward_'..outcome then return 'Награда другого исхода решения с роботом.' end
end
function M.done(item,read)
 if item.id=='c_ironclad_return' then
  local outcome=read('hc_finder_v1_ironclad_outcome')
  return outcome==1 or outcome==2 or outcome==3
 end
 if item.id~='c_ironclad_files' then return false end
 for i=1,3 do
  local ok,value=pcall(read,'mws_cz_14_outro_file_'..i..'_read')
  if not ok or type(value)~='number' or value<=0 then return false end
 end
 return true
end
return M

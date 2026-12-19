-- Quest prerequisites traced in ep1_minor_quests / ep1_street_stories and native
-- journal roots. These rules classify access; they never complete a quest.
local i18n=require('i18n')
local titles=require('quest-titles')
local M={}
local factQuests={
 sts_ep1_08_finished='ep1/quests/street_stories/sts_ep1_08',
 sts_ep1_03_finished='ep1/quests/street_stories/sts_ep1_03',
 q304_done='ep1/quests/main_quest/q304_deal',
 mq304_finished='ep1/quests/minor_quest/mq304_succession',
}
function M.quest(item)
 for _,rule in ipairs(item.pre or {})do
  if rule.type=='fact' and ((rule.op=='Equal' and rule.value==1) or (rule.op=='GreaterOrEqual' and rule.value>=1)) and factQuests[rule.name] then return factQuests[rule.name] end
 end
end
local optional={
 ['ep1/quests/minor_quest/mq303_addict']='minor',
 ['ep1/quests/minor_quest/mq305_combat_zone_report']='minor',
 ['ep1/quests/street_stories/sts_ep1_03']='tier2',
 ['ep1/quests/street_stories/sts_ep1_08']='tier2',
}
function M.optional(path,state,read)
 if state~='inactive' or not optional[path] or not read then return end
 local ok,ready=pcall(function()
  if optional[path]=='tier2' then
   return read('sts_ep1_tier_2')>0 or read('debug_sts_start')>0 or read('q303_hands_scene_done')>0
  end
  return read('sts_ep1_tier_1')>0 and (read('q301_failed')>0 or read('q303_hands_scene_done')>0 or read('q302_failed')>0 or read('ep1_fail')>0)
 end)
 if not ok then return 'conditions' end
 if ready then return 'conditions',i18n.f('Нужно начать задание «%s».',titles[path] or path)end
 return 'later','Сначала заверши встречу с Хэндсом в задании «Рука руку моет».'
end
return M

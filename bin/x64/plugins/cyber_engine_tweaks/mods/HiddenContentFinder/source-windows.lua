local M={}
local windows={
 ["cbj_ep1_10_active"]="cbj_ep1_10_finished",
 ["cbj_ep1_11_active"]="cbj_ep1_11_finished",
}
function M.closed(item,read,journal)
 if journal and (item.id=='c_voodoo_eavesdrop' or item.id=='c_voodoo_download') then
  local root='ep1/quests/main_quest/q304_netrunners'
  local control=journal(root..'/04_entering_stadium/06b_take_control_of_the_car','gameJournalQuestObjective')
  if read('q304_04_netrunner_intel')==0 and (control=='succeeded' or control=='failed' or journal(root)=='succeeded') then
   return 'Разговор близнецов прервался до упоминания тайника Слайдера.'
  end
  if item.id=='c_voodoo_download' and read('q304_05_slider_stash_info_downloaded')==0 and
    (read('q304_05_downloads_done')>0 or journal(root)=='succeeded') then
   return 'Подключение к Авроре завершено без файла Blind_n_Dead.'
  end
 end
 if (item.id=='r_4' or item.id=='r_5') and read('q005_done')>0 then
  return 'Исходное место в «Компэки-плаза» недоступно после «Пропуска в высшую лигу».'
 end
 if item.id=='c_pacifica_canto_janitor' and read('mws_pac_05_janitor_eliminated')>0 then return 'Уборщик уже устранён.' end
 if item.id=='c_wellsprings_lost_key' and read('mws_hey_02_done')>0 then return 'Мини-история уже завершена без возврата ключа.' end
 for _,rule in ipairs(item.pre or {})do
  local finished=rule.type=='fact' and rule.op=='Equal' and rule.value==1 and windows[rule.name]
  if finished then
   local ok,closed=pcall(function()return read(rule.name)==0 and read(finished)>0 end)
   if ok and closed then return 'Это событие уже завершено.' end
  end
 end
end
return M

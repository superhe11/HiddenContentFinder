-- Puzzle route: vehicle ownership alone does not prove the full event was seen.
local M = {}
local church={x=-3452.357,y=-4051.7979,z=74.130554}
local site={x=2569.811,y=-1815.939,z=88.857}
-- {name, point, hint, game fact that proves the step (Arasaka Tower 3D arcade, mws_se5_03)}
local steps={
 {'church',church,'У Protein Farms найди заброшенную церковь, прочитай сообщения ноутбука и запусти Arasaka Tower 3D.','mws_se5_03_game_started'},
 {'arcade_entry',church,'На этаже 52 осмотри комнату 940204 и нишу с этим числом. Затем в комнате 941229 дождись значка замка около T−270.','mws_se5_03_secret_level_unlocked'},
 {'maze',church,'В комнате с пронумерованными нишами войди в них в порядке 240891. Лифтом спустись на −10, пройди лабиринт и заверши аркаду.','mws_se5_03_level_-1_completed'},
 {'tyromanta',{x=1200.8964,y=-1511.8367,z=49.39361},'На свалке в Пустошах осмотри ноутбук с необычными символами.'},
 {'servers',church,'В церкви введи коды терминалов слева направо: 00255, 00006, 00181, 00051, 00091, 00240, 00270, 00420.'},
 {'success',church,'Снова открой ноутбук в церкви и прочитай новый файл SUCCESS с координатами.'},
 {'mattress',site,'Отойди от матраса на 80 м и дождись 04:00 утра. Затем вернись на матрас и стой на нём 7 реальных минут без паузы.'},
 {'logs',site,'После события у матраса осмотри появившийся рядом ноутбук и прочитай новые записи.'},
}
-- Arcade session flags reset on exit/restart. Keep positive step receipts in the save.
local function receipt(step)return 'hc_finder_v1_ff06_'..step[1]..'_done'end
function M.observe(game)
 for _,step in ipairs(steps)do
  if step[4] then
   pcall(function()
    local q=game.GetQuestsSystem()
    if q:GetFactStr(receipt(step))==0 and q:GetFactStr(step[4])>0 then
     q:SetFactStr(receipt(step),1)
    end
   end)
  end
 end
end
function M.done(item,read)
 -- Completing the maze also proves access to the secret floor.
 if item.id=='c_ff06_arcade_entry' or item.id=='c_ff06_church' then
  return read('hc_finder_v1_ff06_maze_done')==1 or read('hc_finder_v1_ff06_arcade_entry_done')==1
 end
 return false
end
-- q110_shards.questphase, phase 7. Node 67 joins all eight terminals.
-- It enables the church file and sets mainframe_used. Node 13 waits for
-- the read counter (it can exceed 1). The junkyard clue is optional.
local dump,servers,success,mat='c_ff06_tyromanta','c_ff06_servers','c_ff06_success','c_ff06_mattress'
function M.progress(done,read)
 local function positive(key)
  local ok,value=pcall(read,key)
  return ok and type(value)=='number' and value>=1
 end
 local file=positive('mq006_rollercoaster_file_003_read')
 if not file and not positive('mq006_mainframe_used') then return end
 -- Only the full terminal path requires the maze. A vehicle shortcut does not.
 done.c_ff06_church,done.c_ff06_arcade_entry,done.c_ff06_maze=true,true,true
 done[dump],done[servers]=true,true
 if file then done[success]=true end
end
function M.follow(states,done)
 if not done[servers] or done.r_147 then return end
 local current
 for id,state in pairs(states) do
  if state==1 then
   if current or not done[id] or (id~=dump and id~=servers and id~=success) then return end
   current=id
  end
 end
 local nextId=done[success] and mat or success
 if current and states[nextId]==0 then return current,nextId end
end
function M.apply(catalog,sources)
 local final
 for _,source in ipairs(sources)do
  if source.id==147 and source.vehicle=='Vehicle.v_utility4_thorton_mackinaw_bmf_player' and type(source.pre)=='table' then final=source end
 end
 if not final then return false end
 local previous
 local total=#steps+1 -- the vehicle is the last step
 for index,step in ipairs(steps)do
  local id='ff06_'..step[1]
  local label='FF:06:B5, шаг '..index..' из '..total..': '
  local item={id=id,kind='quest',x=step[2].x,y=step[2].y,z=step[2].z,hint=label..step[3],
   after='quests/main_quest/act_01/q101_resurrection',
   chainName='FF:06:B5',chainStep=index,
   doneFact=step[4] and receipt(step) or nil,nativeDoneFact=step[4]}
  if id=='ff06_maze' then
   item.hintFact='mws_se5_03_secret_level_unlocked'
   item.repeatHint=label..'секретный уровень открыт: лифтом спустись на −10, пройди лабиринт и заверши аркаду.'
  end
  -- Keep the terminal guide accessible even if the player skips the clue.
  if id=='ff06_tyromanta' then item.terminalGuide=servers end
  if previous then item.chainPrev='c_'..previous end
  if index>3 then item.routeReward='r_'..final.id end
  catalog[#catalog+1]=item
  if step[4] then previous=id end
 end
 if not final.x then final.x,final.y,final.z=site.x,site.y,site.z end
 final.kind='vehicle'
 final.chainName,final.chainStep,final.chainPrev='FF:06:B5',total,'c_'..previous
 final.hint='FF:06:B5, шаг '..total..' из '..total..': у матраса (место из файла SUCCESS) найди рядом пикап Thorton Mackinaw и сядь в него, чтобы он стал твоим.'
 final.priority=5147
 return true
end
return M

local soloEnding = require('solo-ending')
local vendorStaticCheck = require('vendor-static-check')
local weaponWindow = require('weapon-window')
-- Positive branch evidence only. A zero flag never proves a lost choice.
local M={}
local MAIN='quests/main_quest/act_01/'
local EP='ep1/quests/main_quest/'
local rogue={c_pride=true,c_prejudice=true,c_caretaker_spade=true}
local reed={c_fang=true,c_crowbar=true,c_erebus_blueprint=true,c_canto_blueprint=true,c_cerberus_component=true,c_cynosure_hazmat=true,c_erebus=true,c_craft_canto=true}
local song={c_pariah=true,c_murphy_market_pickup=true}
local function fact(read,name)
  local ok,value=pcall(read,name)
  if ok and type(value)=='number' then return value end
end
local function active(read,path,kind)
  local ok,value=pcall(read,path,kind)
  return ok and value=='active'
end
-- Vendor rules establish stock eligibility only, never actual ownership.
function M.routeStatus(item,read,journal)
  if item.pickupSource then return weaponWindow.pickup(item,read,journal) end
  if item.id=='c_doom_doom' then
    local market=vendorStaticCheck.check(item.itemId,read)
    local follow=journal(item.followupQuest)
    local patricia=(fact(read,'sq011_patricia_peaceful_path') or 0)>0 or (fact(read,'sq011_patricia_combat_path') or 0)>0
    if market=='static_conditions_met' then
      return 'conditions','Проверь ассортимент Герольда на стадионе в Пёсьем городе.'
    end
    if market=='static_conditions_not_met' and fact(read,'nova_doom_doom_owned')==0 then
      if patricia then return 'closed','В «Тотентанце» была Патриция. Револьвер у Герольда недоступен. Для встречи с Дум-Думом вернись к сохранению до сделки с Ройсом.' end
      if (fact(read,'q003_royce_dead') or 0)>0 and journal(item.story)=='succeeded' then
        return 'closed','Ройс погиб в прологе. Для встречи с Дум-Думом вернись к сохранению до сделки с Ройсом.'
      end
    end
    if follow=='succeeded' or follow=='failed' then
      return 'unknown','Проверь инвентарь и тайник после «Нового поворота».'
    end
    if follow=='inactive' and journal(item.story)=='succeeded' then return 'later','В задании «Новый поворот».' end
  elseif item.marketAlternative and (fact(read,'q304_songbirds_path') or 0)>0 then
    if vendorStaticCheck.check(item.itemId,read)=='static_conditions_met' then
      return 'conditions','Проверь ассортимент Герольда на стадионе в Пёсьем городе.'
    end
    return 'conditions','После «Судного дня» проверь чёрный рынок на стадионе.'
  end
end
local rogueRoute='В «По ком звонит колокол» на крыше у Мисти доверь тело Джонни и выбери штурм с Бестией.'
local reedRoute='В «Судном дне» помоги Риду поймать Сойку. Затем в задании «Взгляд в бездну» спустись в бункер.'
function M.route(item)
  local id=item.id
  if rogue[id] or id=='r_249' then return rogueRoute end
  if id=='c_amnesty' then return 'В «По ком звонит колокол» на крыше у Мисти позвони Панам и попроси помощи у Альдекальдо.' end
  if id=='c_pariah' then return 'В «Судном дне» помоги Сойке сбежать. В «Угасающей звезде» у шаттла не отдавай её Риду и отправь на Луну.' end
  if id=='c_murphy_market_pickup' then return 'В «Судном дне» помоги Сойке сбежать. Осмотри Мёрфи на рынке по пути к выходу.' end
  if item.marketAlternative then return 'В «Судном дне» выбери Рида для боя с Хансеном. На ветке Сойки проверь Герольда после задания.' end
  if reed[id] and id~='c_fang' then return reedRoute end
end
function M.finale(item) return rogue[item.id] or item.id=='c_amnesty' end
function M.closed(item,read,journal,owns)
  local id=item.id
  if id=='c_amnesty' and ((fact(read,'sq027_failed') or 0)>0 or (fact(read,'sq027_panam_ratted_out') or 0)>0) then
    return 'Ветка Панам закрыта: Amnesty в этом сохранении недоступен.'
  end
  if id=='c_pacifica_canto_janitor' and owns then
    if owns({id='c_craft_canto'}) then return nil end
    return M.closed({id='c_craft_canto'},read,journal,owns)
  end
  if reed[id] or song[id] then
    if (fact(read,'q301_failed') or 0)>0 or (fact(read,'q302_failed') or 0)>0 or (fact(read,'ep1_fail') or 0)>0 then
      if id=='c_murphy_market_pickup' then return 'Сюжетный источник закрыт. «Закон Мёрфи» проверь у Герольда на чёрном рынке.' end
      return 'Основная линия Phantom Liberty провалена: этот сюжетный источник закрыт.'
    end
    local helpSong,alexDead=fact(read,'q304_songbirds_path'),fact(read,'q304_alex_dead')
    -- Conflicting or unavailable facts cannot establish a closed branch.
    if helpSong and alexDead then
      if helpSong>0 and alexDead==0 and reed[id] then
        return 'В «Судном дне» выбрана Сойка. Этот предмет доступен на ветке Рида.'
      end
      if alexDead>0 and helpSong==0 and song[id] then
        if id=='c_murphy_market_pickup' then return 'На ветке Рида Мёрфи не встретится на рынке. Для «Закона Мёрфи» выбери Сойку в «Судном дне».' end
        return 'В «Судном дне» выбран Рид. Этот предмет доступен на ветке Сойки.'
      end
    end
  end
  if id=='c_pariah' and (fact(read,'q306_finale_deal_done') or 0)>0 and fact(read,'q306_reed_killed')==0 then
    return 'Сойка передана Риду: Pariah можно получить только с его тела.'
  end
  if M.finale(item) then
    local committed=(fact(read,'q115_no_return') or 0)>0 and (fact(read,'q115_02b_made_final_choice') or 0)>0
    local panam=active(journal,MAIN..'q114_01_nomad_initiation') or active(journal,MAIN..'q114_02_maglev_line_assault')
      or active(journal,MAIN..'q114_03_attack_on_arasaka_tower')
    local withRogue=active(journal,MAIN..'q115_afterlife') or active(journal,MAIN..'q115_rogues_last_flight')
    local other=active(journal,MAIN..'q113_rescuing_hanako') or active(journal,MAIN..'q113_corpo')
      or active(journal,EP..'q307_tomorrow')
    local solo=(fact(read,'q115_v_johnny_solo_ending') or 0)>0
    if committed then
      panam=panam or (fact(read,'q115_02_panam_help') or 0)>0
      other=other or (fact(read,'q115_02_hanako_help') or 0)>0 or (fact(read,'q115_suicide_ending') or 0)>0
    end
    if (rogue[id] and (panam or other or solo)) or (id=='c_amnesty' and (other or solo or withRogue)) then
      return 'Другая ветка текущего финала. Для этого оружия вернись к сохранению до выбора финала.'
    end
  end
  if owns and (id=='c_erebus' or id=='c_craft_canto') then
    local opposite=id=='c_erebus' and {id='c_craft_canto',itemId='Items.HauntedCyberdeck_Legendary',itemAliases=M.cantoAliases}
      or {id='c_erebus',itemId='Items.Preset_Borg4a_HauntedGun',itemAliases=M.erebusAliases}
    if owns(opposite) then
      if owns({itemId='Items.Q305_Cerberus_core_cracked'}) or owns({itemId='Items.Q305_Cerberus_core_uncracked'}) then return nil end
      return 'Единственный компонент «Цербера» уже израсходован на другой предмет: Эреб или Canto.'
    end
  end
end
M.erebusAliases={'Items.Common_Borg4a_HauntedGun','Items.Epic_Borg4a_HauntedGun','Items.Legendary_Borg4a_HauntedGun','Items.Rare_Borg4a_HauntedGun','Items.Uncommon_Borg4a_HauntedGun'}
M.cantoAliases={'Items.HauntedCyberdeck','Items.HauntedCyberdeck_Epic','Items.HauntedCyberdeck_EpicPlus','Items.HauntedCyberdeck_LegendaryPlus','Items.HauntedCyberdeck_LegendaryPlusPlus','Items.HauntedCyberdeck_Rare','Items.HauntedCyberdeck_RarePlus'}
function M.apply(items)
  for _,item in ipairs(items)do
    if item.id=='c_erebus' then
      item.weaponQuest=nil
      item.craftTargets={'Items.Preset_Borg4a_HauntedGun'}
      for _,alias in ipairs(M.erebusAliases)do item.craftTargets[#item.craftTargets+1]=alias end
      item.requiredItemId='Items.Q305_Cerberus_core_cracked'
      item.hint='Эреб: создай оружие по изученному чертежу. Для расшифровки компонента «Цербера» пройди «Артефакт бездны».'
      item.condition='Нужны чертёж Эреба и расшифрованный компонент «Цербера». Его хватит на один предмет: Эреб или Canto.'
    end
  end
end
M.messages={
 [EP..'q304_deal']='Сохранись перед выбором. Рид — «Потрошитель» (Fang), оружие Хансена, Эреб или Canto. Сойка — «Закон Мёрфи» и путь к «Парии» (Pariah).',
 [EP..'q306_devils_bargain']='Pariah: если передашь Сойку Риду, пистолет не получить. Он остаётся на теле Рида после боя у шаттла.',
}
function M.warning(path,read)
  if path==EP..'q304_deal' and ((fact(read,'q304_songbirds_path') or 0)>0 or (fact(read,'q304_alex_dead') or 0)>0) then return nil end
  if path==EP..'q306_devils_bargain' and ((fact(read,'q306_finale_deal_done') or 0)>0 or (fact(read,'q306_reed_killed') or 0)>0) then return nil end
  return M.messages[path]
end
local roof='quests/meta/02_sickness'
local finale='На крыше выбери Джонни и Бестию для «Гордости», «Предубеждения» и Лопаты ключника. Для «Амнистии» позови Панам. Сохранись до выбора.'
local prologue='Для «Звезды Дум-Дума» оставь в живых Ройса и Дум-Дума. Сделка за свои деньги позволяет избежать боя.'
local objective='gameJournalQuestObjective'
function M.focus(path,journal)
  local function at(suffix)return active(journal,path..'/'..suffix,objective)end
  if path==roof then return at('q115_ripperdoc/01_3_follow_misty') or at('q115_ripperdoc/01_4_sit') or at('q115_ripperdoc/01_decide_johnny') end
  if path==EP..'q304_deal' then return at('06b_lab/01_follow_songbird') or at('06b_lab/02_talk_to_songbird') or at('06b_lab/03_connect_to_core') or at('06b_lab/04_work_with_songbird') or at('06b_lab/05_decide') end
  if path==EP..'q306_devils_bargain' then return at('06_finale/01_talk_to_songbird') or at('06_finale/02_carry_songbird') or at('06_finale/03_talk_to_reed') end
  return false
end
function M.additional(journal,read)
  local rows={}
  local focus=M.focus(roof,journal)
  if focus and not soloEnding.pastChoice(read,journal) then
    rows[#rows+1]={informationOnly=true,focus=focus,path='choice_finale_weapons',title='Выбор финала',cards={'c_amnesty','c_pride','c_prejudice','c_caretaker_spade'},message=finale}
  end
  if active(journal,'quests/main_quest/prologue/q003_maelstrom') and (fact(read,'q003_royce_dead') or 0)==0 and (fact(read,'q003_dumdum_dead') or 0)==0 then
    rows[#rows+1]={informationOnly=true,path='choice_doom',title='Сделка с Ройсом',cards={'c_doom_doom'},message=prologue}
  end
  if active(journal,'quests/side_quest/sq011_johnny/04_nancy/01_get_to_totentanz',objective) and (fact(read,'q003_royce_dead') or 0)==0 and (fact(read,'q003_dumdum_dead') or 0)==0 then
    rows[#rows+1]={informationOnly=true,focus=true,path='choice_doom_club',title='Новый поворот',cards={'c_doom_doom'},message='«Звезда Дум-Дума» доступна в «Тотентанце». Чтобы забрать её, выбери бой с бандой и обыщи Дум-Дума до выхода.'}
  end
  if active(journal,EP..'q305_postcontent') then
    rows[#rows+1]={informationOnly=true,path='choice_cerberus_core',title='Компонент «Цербера»',cards={'c_erebus','c_craft_canto'},
      message='Эреб или Canto: оба чертежа можно забрать, но единственного компонента «Цербера» хватит только на один предмет.'}
  end
  return rows
end
return M

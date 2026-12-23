local ironcladProgress = require('ironclad-progress')
local sourceGuide = require('source-guide')
local vendorStaticCheck = require('vendor-static-check')
-- Fallbacks only. Run after positive receipts and live availability.
local M={}
local ep='ep1/quests/main_quest/'
local function flag(ctx,key)
  if not ctx.fact then return nil end
  local ok,value=pcall(ctx.fact,key)
  if ok and type(value)=='number' and value>=0 and value%1==0 then return value end
end
local function yes(ctx,key)return (flag(ctx,key) or 0)>0 end

-- The closed Konpeki pickup is only one possible source of Nehan.
local vendors={r_4='Nehan',r_70='Cocktail Stick',r_190='Errata'}
function M.market(item,ctx)
  if not vendors[item.id] then return end
  if ctx.fact and vendorStaticCheck.check(item.item,ctx.fact)=='static_conditions_met' then
    return 'conditions','Проверь этот предмет у Герольда на чёрном рынке стадиона.'
  end
end

-- A positive hack flag is not a read receipt. A missing item is not proof
-- of a missed opportunity without evidence that its source has gone away.
local function shard(item,ctx)
  if not ctx.encrypted or ctx.encrypted(item)~='unavailable' then return 'unknown' end
  local id=item.decryptionItemId
  if sourceGuide.cracked(id,ctx) then return 'unknown' end
  if ctx.stored and ctx.stored(id) then return 'conditions','Забери чип из тайника Ви и взломай его в разделе «Журнал» → «Чипы».' end
  if id=='Items.q003_chip' then
    if yes(ctx,'q003_militech_virus_uploaded') then return 'closed','Ты расплатился заражённым чипом. Чтобы взломать его, загрузи сохранение до сделки с Ройсом.' end
    if yes(ctx,'q003_militech_chip') then return 'unknown' end
  end
  -- Cleanup locks the station even if its container still holds the shard.
  if id=='Items.sts_ep1_10_crackable_shard' and yes(ctx,'sts_ep1_10_cleanup_done') then
    return 'closed','После заказа «Акробатические трюки» участок заперт.'
  end
  local present=ctx.inWorld and ctx.inWorld(id)
  if present then
    if id=='Items.sts_ep1_10_crackable_shard' then
      return 'pickup','Забери платёжный чип из футляра у компьютера на первом этаже участка.'
    end
    if id=='Items.we_ep1_05_drone_shard_002' then
      return 'pickup','Забери «Шифрованные данные» из дрона у входа на базу «Вудуистов».'
    end
    return 'pickup','Забери «Шифрованные данные» из футляров у ящиков с патронами на базе «Вудуистов».'
  end
  if id=='Items.Q306_message_shard_encrypted' then
    if yes(ctx,'q301_failed') or yes(ctx,'q302_failed') or yes(ctx,'ep1_fail') then
      return 'closed','Основная линия Phantom Liberty провалена: этот сюжетный источник закрыт.'
    end
    if yes(ctx,'q304_alex_dead') and flag(ctx,'q304_songbirds_path')==0 then
      return 'closed','Для сообщения Сойки нужно было помочь ей сбежать в «Судном дне».'
    end
    local state=ctx.journal(ep..'q306_devils_bargain')
    if flag(ctx,'q306_done')==0 and (state=='inactive' or state=='active') then
      return 'later','Помоги Сойке сбежать в «Судном дне». Сообщение ищи после «Угасающей звезды».'
    end
    if state~='succeeded' and not yes(ctx,'q306_done') then return 'unknown' end
    return 'conditions','После «Угасающей звезды» вернись туда, где Сойка припарковала фургон.'
  end
  if id=='Items.mq015_wizardbook_encrypted' and yes(ctx,'mq015_tablet_sold') and flag(ctx,'mq015_decrypted_wizardbook')==0 then
    return 'closed','Книга уже продана. Расшифруй её до продажи в «Сетевой магии».'
  end
  if id=='Items.mq024_sandra_data_carrier' and yes(ctx,'mq024_done') and flag(ctx,'mq024_hacked_data_carrier')==0
    and ctx.journal('quests/minor_quest/mq024_sandra')=='succeeded' then
    return 'closed','Носитель уже у Сандры. В «Секретных материалах» расшифруй его до передачи.'
  end
  if id=='Items.sq006_conspiracy_note_uncracked' then
    if yes(ctx,'sq006_done') and ctx.journal('quests/side_quest/sq006_dream_on')=='succeeded' then
      return 'closed','В «Бунраку» после погони нужно было забрать «Шифрованную записку» у пассажира фургона.'
    end
    return 'conditions','В «Бунраку» осмотри пассажира фургона на стоянке после погони.'
  end
  if id=='Items.sts_ep1_10_crackable_shard' then
    if yes(ctx,'sts_ep1_10_finished') then return 'unknown','Проверь футляр у компьютера на первом этаже участка. Внутри ищи «Платёжный чип для служебных расходов».' end
    return 'conditions','В заказе «Акробатические трюки» забери платёжный чип из футляра рядом с компьютером на первом этаже участка.'
  end
  if id:match('^Items%.we_ep1_05_drone_shard_00[123]$') then
    local status=yes(ctx,'we_ep1_05_finished') and 'unknown' or 'conditions'
    if id=='Items.we_ep1_05_drone_shard_002' then
      return status,'Проверь дрон у входа на базу «Вудуистов». В нём ищи чип «Шифрованные данные».'
    end
    return status,'Внутри базы «Вудуистов» проверь два соседних футляра у ящиков с патронами. Оба чипа называются «Шифрованные данные».'
  end
  if id=='Items.wst_ep1_13_shard_001_crackable' and yes(ctx,'wst_ep1_13_active') then
    return 'conditions','Корпо-плаза. У полицейской ленты возле тела найди футляр с чипом «Шифрованные данные».'
  end
  if id=='Items.wat_kab_glamdoc_01_shard_crack' then
    return 'conditions','Кабуки, верхний уровень. Ищи футляр «Кодовая фраза» у мешков с мусором и канистр с водой.'
  end
  return 'unknown',sourceGuide.missing(id)
end

function M.blocked(item,ctx)
  local id=item.id
  if id=='c_ironclad_reward_1' and ctx.messageReached and ctx.messageReached(item.requiredMessage) then
    return ironcladProgress.factory(ctx.fact,ctx.journal,ctx.objective)
  end
  if item.ncpd then
    -- A police activity is a search location, never a receipt for its spec or result.
    if not item.ncpd.activity:find('ma_wat_',1,true) and not yes(ctx,'q101_enable_side_content')
      and ctx.journal('quests/main_quest/act_01/q101_resurrection','after')~='succeeded' then
      return 'later','После снятия блокады Уотсона.'
    end
    local known=ctx.recipeKnown(item.craftTargets)
    if known==true then return 'conditions',item.hint end
    return known==false and 'pickup' or 'unknown',item.ncpd.hint
  end
  if id=='c_skippy_returned_reward' then
    if yes(ctx,'mq007_done') then return 'conditions','Дождись сообщения Реджины о Скиппи.' end
    return 'conditions','Верни Скиппи Реджине и дождись её сообщения.'
  end
  if item.decryptionItemId then return shard(item,ctx) end
  if id=='c_iguana_home' and yes(ctx,'q005_done') and flag(ctx,'mws_wat_02_egg_placed')==0
    and flag(ctx,'mws_wat_02_iguana_hatched')==0 and flag(ctx,'hc_finder_v1_seen_r_5')==0
    and ctx.missing and ctx.missing('Items.q005_iguana_egg') then
    return 'closed','Яйца нет у Ви. Его можно было забрать из террариума в пентхаусе «Компэки-плаза».'
  end
  if id=='c_erebus' or id=='c_craft_canto' or id=='c_pacifica_canto_janitor' then
    local janitor=id=='c_pacifica_canto_janitor'
    if janitor and ctx.done({id='c_craft_canto'}) then return 'conditions','Установи «Канто» у рипера и подойди к уборщику в Пасифике.' end
    if flag(ctx,'q305_done')==0 and ctx.journal(ep..'q305_bunker')=='inactive'
      and not ctx.done({id='c_cerberus_component'}) and not ctx.done({id='c_canto_blueprint'}) and not ctx.done({id='c_erebus_blueprint'}) then
      return 'later','На ветке Рида доберись до бункера в задании «Взгляд в бездну».'
    end
    if janitor then return 'conditions','Создай и установи «Канто». Уборщик реагирует на установленную деку.' end
  end
  if id=='r_55' and ctx.missing and ctx.missing('Keycards.q116_smasher_keycard') and flag(ctx,'q116_smasher_defeated')==0 and flag(ctx,'q116_done')==0 and flag(ctx,'q116_01_defeated_smasher')==0 then
    return 'later','Пройди финал с боем против Смэшера. После возвращения в город проверь ключ-карту и каюту на «Эбунике».'
  end
  if id=='r_69' and yes(ctx,'q105_done') then
    return 'unknown'
  end
  if id=='r_260' and flag(ctx,'cbj_ep1_10_active')==0 and flag(ctx,'cbj_ep1_10_finished')==0 then
    return 'conditions','Примерно в 500 м к югу от метро «Стадион» дождись начала столкновения и проверь противника с датападом.'
  end
end
function M.closedReason(item,ctx)
  if item.id=='r_278_need' and yes(ctx,'sts_ep1_08_katya_killed') then return 'Катя погибла в заказе «Агент в джунглях».' end
  if item.id=='c_bandit_free_choice' and yes(ctx,'q103_helped_panam') then
    return 'Ты помог Панам с Нэшем. Бесплатный Bandit от Бестии уже не получить.'
  end
  if item.id=='c_malina_mobile_choice' and yes(ctx,'mq303_finale_cia') then
    return 'На съёмке выбран сценарий со спецслужбами. Для мотоцикла нужен вариант с сестрой.'
  end
  if item.id=='c_bonewrecker_choice' and yes(ctx,'sq027_done') and flag(ctx,'sq027_panam_ratted_out')==0 then
    return 'Ты сохранил план Панам в тайне. Сол уже не подарит машину.'
  end
  if item.id=='c_barry_optional_talk' and flag(ctx,'mq010_asked_about_andrew')==0 then
    return 'Разговор с Барри завершён без вопроса об Эндрю.'
  end
end

local foundTitles={
  c_crowbar="Лом",
  c_erebus_blueprint="Чертёж «Эреба»",
  c_cynosure_hazmat="Защитный костюм «Киносуры»",
  c_canto_blueprint="Чертёж Militech Canto Mk.6",
  c_cerberus_component="Компонент поведенческой системы «Цербера»",
  r_77='Грант-авеню · Тело в синем контейнере',
  r_278_need='Сделка с Катей в заказе «Агент в джунглях»',
  c_rollercoaster_ride='Американские горки в Пасифике',
  r_69='Cottonmouth',
  c_voodoo_eavesdrop='Разговор близнецов о тайнике Слайдера',
  c_voodoo_download='Blind_n_Dead',
  c_ff06_church='FF:06:B5 · Arasaka Tower 3D',
  c_ff06_arcade_entry='FF:06:B5 · Секретный этаж',
  c_ff06_maze='FF:06:B5 · Лабиринт',
  c_ff06_tyromanta='FF:06:B5 · Ноутбук на свалке',
  c_ff06_servers='FF:06:B5 · Терминалы в церкви',
  c_ff06_success='FF:06:B5 · Файл SUCCESS',
  c_ff06_mattress='FF:06:B5 · Матрас в Пустошах',
  c_ff06_logs='FF:06:B5 · Записи у матраса',
  r_147='FF:06:B5 · Thorton Mackinaw «Демиург»',
}
function M.title(item,status,labels)
  if status~='available' then
    if item.ncpd then return item.ncpd.label end
    if item.id=='c_skippy_returned_reward' then return 'Скиппи без ИИ' end
  end
  if item.pickupSource and (status=='done' or status=='conditions' or status=='unknown') then return item.pickupName end
  if item.id=='r_196' and status~='available' and labels then return labels[item.journal] end
  if status=='done' then
    if item.decryptionItemId and labels then return labels[item.journalShard] end
    if item.id=='r_278' and labels then return labels[item.journal] end
    return foundTitles[item.id]
  end
  if status=='available' then return end
  if item.id=='c_ironclad_reward_1' then return 'Тайник 1R-0NC-LAD на заводе стадиона' end
  if item.decryptionItemId then return labels[item.journalShard] or (item.hint or ''):match('«(.*)»') end
  if status=='conditions' then return vendors[item.id] end
  if status=='closed' and item.id=='c_iguana_home' then return 'Игуана в квартире Ви' end
  if status=='later' and item.id=='r_55' then return 'Ba Xing Chong' end
end
return M


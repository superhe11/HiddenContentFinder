local i18n = require('i18n')
local vendorStaticCheck = require('vendor-static-check')
-- Search locations are separate from receipts, pickup coordinates and quest progress.
local M={}
local market={x=-1401.84,y=-2007.07,z=71.86,label='Чёрный рынок на стадионе'}
local drones={x=-1478.24,y=-2609.03,z=85.79,label='Футляры на базе «Вудуистов»'}
local droneLoot={x=-1545.93,y=-2603.35,z=85.50,label='Дрон у входа на базу'}
local sources={
  ['Items.we_ep1_05_drone_shard_002']=droneLoot,
  ['Items.wat_kab_glamdoc_01_shard_crack']={x=-1085.259,y=1408.076,z=21.771,label='Кабуки, «Кодовая фраза»'},
  ['Items.wst_ep1_13_shard_001_crackable']={x=-1605.552,y=-109.266,z=8.267,label='Корпо-плаза, место происшествия'},
  ['Items.sts_ep1_10_crackable_shard']={x=-2206.858,y=-2262.917,z=17.787,label='Платёжный чип у компьютера'},
  ['Items.ma_wat_nid_15_shard_mls']={x=-1531.4,y=2510.3,z=7.1,label='Нортсайд, место ритуала'},
  ['Items.ma_wat_lch_06_corpo_shard_hackable']={x=-2051.4,y=1228.8,z=3.9,label='Уотсон, место нападения'},
}
sources['Items.ma_wat_nid_15_shard_psycho']=sources['Items.ma_wat_nid_15_shard_mls']
local droneNames={
  ['Items.we_ep1_05_drone_shard_001']='№578935',
  ['Items.we_ep1_05_drone_shard_003']='№349412',
}
local missing={
  ['Items.ma_wat_lch_06_corpo_shard_hackable']='В Уотсоне на месте нападения ищи чип «Отчёт».',
  ['Items.ma_wat_nid_15_shard_mls']='На месте ритуала в Нортсайде обыщи участника ритуала. Нужен чип мальстрёмовца-культиста.',
  ['Items.ma_wat_nid_15_shard_psycho']='На месте ритуала в Нортсайде найди чип Зарии.',
  ['Items.mq015_wizardbook_encrypted']='В «Сетевой магии» получи «Книгу заклинаний». Взломай её до продажи.',
  ['Items.mq024_sandra_data_carrier']='В «Секретных материалах» найди «Модуль памяти». Взломай его до передачи Сандре.',
  ['Items.mq026_conspiracy_loot']='В «Скрытой истине» после встречи заговорщиков забери «Загадочный чип».',
  ['Items.mq061_shard_crack']='Ищи чип во время задания «Добро пожаловать в рай».',
  ['Items.q003_chip']='В «Низвержении в Мальстрём» возьми у Мередит Стаут «Модуль памяти».',
  ['Items.q005_saburo_data_carrier']='В пентхаусе «Компэки-плаза» проверь «Модуль памяти» в летательном аппарате Сабуро на крыше.',
  ['Items.sa_ep1_33_shard_002']='В Виста-дель-Рей ищи «Шифрованные данные» у дрона курьеров из Пёсьего города.',
  ['Items.sts_ep1_03_jason_shard']='В заказе «Человек, который убил Джейсона Формана» нужен зашифрованный чип Джейсона.',
  ['Items.wst_ep1_13_shard_001_crackable']='На Корпо-плаза ищи место происшествия с журналистом. Чип лежит в футляре у полицейской ленты.',
}
function M.missing(id)return missing[id] end
local decryptFacts={
  ['Items.q003_chip']='q003_militech_virus_removed',
  ['Items.we_ep1_05_drone_shard_002']='we_ep1_05_drone_shard_002_cracked',
  ['Items.q005_saburo_data_carrier']='q005_hacked_saburo_data_carrier',
  ['Items.sts_ep1_03_jason_shard']='sts_ep1_03_shard_cracked',
  ['Items.mq026_conspiracy_loot']='mq026_chip_hacked',
  ['Items.mq015_wizardbook_encrypted']='mq015_decrypted_wizardbook',
  ['Items.ma_wat_nid_15_shard_mls']='ma_wat_nid_15_shard_mls_hacked',
  ['Items.mq024_sandra_data_carrier']='mq024_hacked_data_carrier',
  ['Items.sts_ep1_10_crackable_shard']='sts_ep1_10_shard_cracked',
  ['Items.sts_ep1_08_katya_data']='sts_ep1_08_katya_data_cracked',
  ['Items.Q306_message_shard_encrypted']='q306_msg_shard_decrypted',
  ['Items.wst_ep1_13_shard_001_crackable']='wst_ep1_13_shard_001_cracked',
  ['Items.we_ep1_05_drone_shard_003']='we_ep1_05_drone_shard_003_cracked',
  ['Items.wat_kab_glamdoc_01_shard_crack']='wat_kab_glamdoc_shard_cracked',
  ['Items.we_ep1_05_drone_shard_001']='we_ep1_05_drone_shard_001_cracked',
  ['Items.sa_ep1_33_shard_002']='sa_ep1_33_shard_002_cracked',
  ['Items.ma_wat_lch_06_corpo_shard_hackable']='ma_wat_lch_06_chip_hacked',
  ['Items.ma_wat_nid_15_shard_psycho']='ma_wat_nid_15_shard_psycho_hacked',
  ['Items.mq061_shard_crack']='mq061_shard_cracked',
}
function M.cracked(id,ctx)
  local key=decryptFacts[id]
  if not key or not ctx.fact then return false end
  local known,value=pcall(ctx.fact,key)
  return known and value==1
end
local markets={r_4=true,r_70=true,r_190=true,c_doom_doom=true}
local check={r_260=true,r_69=true,r_77=true}
function M.point(item,status,ctx)
  if status~='conditions' and status~='unknown' and status~='pickup' then return end
  if item.ncpd and (status=='pickup' or status=='unknown') then return item.ncpd end
  if status=='conditions' and (markets[item.id] or item.marketAlternative or item.pickupSource) and ctx.fact('ep1_side_content')>0
    and vendorStaticCheck.check(item.item or item.itemId,ctx.fact)=='static_conditions_met' then
    return market
  end
  if check[item.id] and item.x and item.y and item.z then
    return {x=item.x,y=item.y,z=item.z,label=item.landmark}
  end
  local id=item.decryptionItemId
  if id=='Items.wst_ep1_13_shard_001_crackable' and ctx.fact('wst_ep1_13_active')~=1 then return end
  if not id or not (sources[id] or droneNames[id]) or ctx.encrypted(item)~='unavailable' then return end
  if M.cracked(id,ctx) or (ctx.stored and ctx.stored(id)) then return end
  return droneNames[id] and drones or sources[id]
end
function M.isDrone(entry)
  return entry and entry.source==drones
end
function M.group(list,cache)
  local first,numbers,filtered=nil,{},{}
  for _,row in ipairs(list) do
    if M.isDrone(cache[row.id]) then
      numbers[#numbers+1]=droneNames[row.decryptionItemId]
      if not first then first=row;filtered[#filtered+1]=row end
    else filtered[#filtered+1]=row end
  end
  if #numbers<2 then return list end
  return filtered,first,i18n.f('Журналы полёта дронов «Милитех Виверна» %s',table.concat(numbers,', '))
end
function M.target(row,entry)
  local p=entry.source
  return {id='source_'..row.id,sourceId=row.id,source=p,x=p.x,y=p.y,z=p.z,label=p.label,hint=entry.reason or entry.hint}
end
function M.valid(target,cache)
  local entry=cache[target.sourceId]
  local p=entry and entry.source
  return p and p.x==target.x and p.y==target.y and p.z==target.z
end
function M.shop()return market end
return M

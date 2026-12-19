-- What a card depends on in an earlier or running quest, so the player hears about it in time.
--   item    the card needs an item that another quest gives. The card says whether the player has it;
--           if not, it leads to that quest (journal), or says it has not opened yet / is over. A tip
--           card for the giving quest is added and announced there as easy to miss.
--   choice  the card opens only after a choice in a quest (a game fact). A tip card for that quest
--           says what to choose; it is announced from the quest's start, before the choice, and is
--           done once the game sets the fact (doneFact), or when the quest is over.
--   window  the card can only be done inside a quest (no choice): that quest announces it.
-- Every link below was traced in the quest files (fact writers, scene choices); see the handoff.
local M = {}

local ACT1 = 'quests/main_quest/act_01/'
-- This reminder is about preserving Judy's continuation, not obtaining Mox.
-- A zero branch flag is meaningful only after the choice's quest succeeded.
function M.outcome(item,readFact,readJournal)
  if item.id=='r_278_need' then
    local killed=readFact('sts_ep1_08_katya_killed')
    if killed==1 then return 'closed' end
    if killed==0 and readFact('sts_ep1_08_finished')==1 and readJournal(item.collectionQuest)=='succeeded' then
      return 'done'
    end
    return nil
  end
  -- The recording on its own does not prove which answer V gave.
  if item.id=='c_lizzy_truth_choice' and readFact('mq019_05_recording_sent')==1
    and readFact('mq019_05_didnt_tell_lizzy')==0 and readFact('mq019_full_story')==1
    and (readFact('mq019_liam_disposed')==1 or
      readJournal('quests/minor_quest/mq019_paparazzi/06_finale/03_talk_with_client','gameJournalQuestObjective')=='succeeded') then
    return 'done'
  end
  if item.id=='c_lizzy_keep_gift_choice' and readFact('mq019_liam_disposed')==1
    and readFact('mq019_liam_disposed_failed')==0
    and readJournal(item.untilObjective,'gameJournalQuestObjective')=='succeeded' then
    return 'done'
  end
  if item.id=='c_takemura_hidden_return' then
    local rescue=readJournal(item.untilObjective,'gameJournalQuestObjective')
    if rescue=='succeeded' then return 'done' end
    if rescue=='failed' then return 'closed' end
    if readJournal(ACT1..'q112_04_hideout')=='succeeded' and readFact('q112_takemura_dead')==1 then return 'closed' end
    return nil
  end
  if item.id=='c_jackie_hidden_address_choice' then
    for _,key in ipairs({'q005_jackie_to_mama','q005_jackie_stay_notell','q005_14_body_at_victors'}) do
      if readFact(key)==1 then return 'done' end
    end
    return nil
  end
  if item.id=='c_bandit_free_choice' and readJournal(ACT1..'q103_warhead')=='succeeded' then
    if readFact('q103_helped_panam')==1 then return 'closed' end
    if readFact('q103_helped_panam')==0 and readFact('archer_bandit_owned')==1 then return 'done' end
    return 'unknown'
  end
  if item.id~='c_mox_need' then return nil end
  local ok,result=pcall(function()
    local nextQuest=readJournal('quests/side_quest/sq030_judy_romance')
    if nextQuest=='active' or nextQuest=='succeeded' then return 'done' end
    if readFact('sq030_judy_lover')>0 or readFact('sq030_friendship')>0 then return 'done' end
    if readJournal(item.collectionQuest)~='succeeded' then return nil end
    local side,money=readFact('sq026_side_maiko'),readFact('sq026_13_maiko_money')
    if side==0 and money==0 then return 'done' end
    if type(money)=='number' and money>0 then return 'closed' end
    return 'unknown'
  end)
  if ok then return result end
  -- Failure to read an outcome cannot establish a missed choice.
  return 'unknown'
end
M.list = {
  {
    kind = 'item', card = 'c_gris_gris',
    itemId = 'Keycards.q303_vdb_storage_keycard', -- "Slider's hideout storage room key"
    what = 'ключ от кладовой Слайдера',
    quest = 'ep1/quests/street_stories/sts_ep1_12', -- Treating Symptoms: native "Look for the keycard"
    tip = 'В заказе Treating Symptoms найди и забери ключ-карту от кладовой Слайдера: позже она откроет кладовую с Gris-Gris.',
  },
  {
    -- q105_01a_bouncer.scene: q105_01_door_open is set only after asking the bouncer about Judy.
    kind = 'choice', card = 'r_33', quest = ACT1 .. 'q105_dollhouse', doneFact = 'q105_01_door_open',
    tip = 'У входа в «Лиззис» спроси вышибалу о Джуди («Джуди здесь?» или «Где сейчас Джуди?»), а не об Эвелин: так откроется подвал, где потом можно забрать пистолет Lizzie.',
  },
  {
    -- sq021_07_ride_back.scene: sq021_afterbd_river_in_car is set by choosing Edgewood Farm.
    kind = 'choice', card = 'r_142', quest = 'quests/side_quest/sq021_sick_dreams', doneFact = 'sq021_afterbd_river_in_car',
    tip = 'Когда с Ривером будете выбирать ферму, выбери «Поищем на ферме «Эджвуд»» и поезжай с ним: там можно найти прут Питера Пэна.',
  },
  {
    -- sts_ep1_08_phase: the shard and Katya's stash message need sts_ep1_08_katya_killed = 0.
    kind = 'choice', card = 'r_278', routeReward = 'r_278', quest = 'ep1/quests/street_stories/sts_ep1_08',
    tip = 'В заказе «Агент в джунглях» не убивай Катю, договорись с ней миром. Через пару дней после заказа появятся запись «Архивный диалог: Катя Карелина и Оля Сергеева» и её сообщение с координатами тайника.',
  },
  {
    -- sq026.questphase: sq026_end 'no_romance' -> sq026_sq030_msg_judy_left_city (Judy leaves, no sq030);
    -- sq026_15_end.scene exit 'judy_pissed' follows siding with Maiko in the penthouse.
    kind = 'choice', card = 'c_mox', quest = 'quests/side_quest/sq026_04_hiromi',
    tip = 'В «Дворцовом перевороте» на встрече с боссами «Тигриных когтей» не вставай на сторону Майко. Иначе Джуди обидится и уедет из города: не будет задания «Отпусти меня, глубина», а с ним Mox и комплекта «Макс-так».',
  },
  {
    -- sq030_hut: the morning scene sets sq030_judy_lover (romance) or sq030_friendship; the MaxTac
    -- outfit needs the romance, Mox comes on either path.
    kind = 'choice', card = 'c_judy_maxtac_clothes', quest = 'quests/side_quest/sq030_judy_romance', doneFact = 'sq030_judy_lover',
    tip = 'Комплект «Макс-так» Джуди оставит, только если вы станете парой: ночью в домике ответь на её чувства (роман с Джуди доступен женской Ви с женским голосом и телом). Mox будет и при дружбе.',
  },
  -- Windows: the card itself is announced while its quest runs.
  { kind = 'window', card = 'r_70', quest = ACT1 .. 'q105_dollhouse' },             -- Cocktail Stick, Clouds
  { kind = 'window', card = 'r_190', quest = ACT1 .. 'q105_03_braindance_studio' },  -- Errata, the old power plant
  { kind = 'window', card = 'r_144', quest = ACT1 .. 'q114_01_nomad_initiation' },   -- during the initiation
}

-- Adds the tip cards and the quest warnings. Returns {card id -> item need} for the overlay.
function M.apply(items)
  local byCard, warned = {}, {}
  local present = {}
  for _, item in ipairs(items) do present[tostring(item.id)] = item end
  for _, need in ipairs(M.list) do
    if present[need.card] then
      if need.kind == 'item' then byCard[need.card] = need end
      if need.kind == 'window' then
        warned[#warned + 1] = { quest = need.quest, card = need.card }
      else
        local id = need.card .. '_need'
        need.tipId = id
        -- An item/choice card (not a weapon card): it is about acting during that quest.
        items[#items + 1] = {
          id = id, kind = 'item', hint = need.tip, itemId = need.itemId, doneFact = need.doneFact,
          collectionQuest = need.quest, needFor = need.card, routeReward = need.routeReward,
        }
        warned[#warned + 1] = { quest = need.quest, card = id }
      end
    end
  end
  local warnings = require('missable-warnings')
  local titles = require('quest-titles')
  for _, w in ipairs(warned) do
    local row
    for _, existing in ipairs(warnings) do if existing.path == w.quest then row = existing end end
    if not row and titles[w.quest] then
      row = { path = w.quest, title = titles[w.quest], cards = {} }
      warnings[#warnings + 1] = row
    end
    if row then
      local listed = false
      for _, id in ipairs(row.cards) do if id == w.card then listed = true end end
      if not listed then table.insert(row.cards, 1, w.card) end
    end
  end
  return byCard
end

return M

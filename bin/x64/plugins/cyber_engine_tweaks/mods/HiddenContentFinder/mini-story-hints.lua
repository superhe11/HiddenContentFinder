-- Native mws_pac_06: phase nodes 18 -> 3 -> 4 and child 6 -> 13.
-- First hidden approach only. No map pin, reward promise or gameplay mutation.
return {{
  id = "pacifica_trauma_team_approach",
  doneFact = "mws_pac_06_started",
  kind = "quest",
  hintOnly = true,
  miniStoryEntryHint = true,
  hiddenCategory = "unmarked_discovery",
  hiddenReason = "Открывается входом в скрытый триггер, а не целью журнала.",
  requiredFacts = {

    { name = "mq025_done", minimum = 1 },
    { name = "mws_pac_06_started", value = 0 },
    { name = "mws_pac_06_done", value = 0 },
  },
  hint = "В Пасифике, в Коаствью, подойди к аэродину «Траума тим», который атакуют вудуисты.",
}, {
  -- mws_pac_05 [36] 8 -> 10 -> 11 -> 7: proximity, pause, fact, janitor scene.
  id = "pacifica_canto_janitor",
  doneFact = "mws_pac_05_janitor_triggered",
  kind = "quest",
  hintOnly = true,
  miniStoryEntryHint = true,
  hiddenCategory = "unmarked_discovery",
  hiddenReason = "Скрытая реакция на «Канто» запускается рядом с уборщиком.",
  requiredFacts = {
    { name = "haunted_deck_equipped", minimum = 1 },
    { name = "mws_pac_05_janitor_triggered", value = 0 },
    { name = "mws_pac_05_janitor_eliminated", value = 0 },
  },
  hint = "В Пасифике с установленным «Канто» подойди к уборщику и задержись рядом.",
}, {
  -- mws_hey_02: phase 15 waits for Items.mws_hey_02_loot -> 28 started -> scene 17
  -- (choice mws_hey_ch_giveback sets mws_hey_02_loot_back=1) -> 18 -> 14 done=1.
  -- Key entity #mws_hey_02_ent_loot_spawn, sector quest_e44fd0c2f841d791, 11 m below
  -- the crying woman's workspot (-2645.51, -584.59, 6.04). No journal entry or map pin.
  id = "wellsprings_lost_key",
  doneFact = "mws_hey_02_loot_back",
  kind = "quest",
  miniStoryEntryHint = true,
  hiddenCategory = "unmarked_discovery",
  hiddenReason = "Мини-история без журнала и метки: сцена с выбором «Отдать» начинается, только если поднять ключ, упавший уровнем ниже.",
  x = -2645.24, y = -592.94, z = -5.07,
  requiredFacts = {
    { name = "q101_enable_side_content", minimum = 1 },
    { name = "mws_hey_02_done", value = 0 },
    { name = "mws_hey_02_loot_back", value = 0 },
  },
  untilFact = "mws_hey_02_loot_back",
  hint = "Уэллспрингс, около 200 м к западу от Консервной площади: наверху плачет женщина. Её ключ упал на уровень ниже — подними его и отдай ей.",
  condition = "Если оставить ключ себе, вернуть его потом не получится.",
}}


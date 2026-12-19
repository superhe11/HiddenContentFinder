-- Native Firestarter: q304_08b_escape_songbird_combat [46,59], 60 -> 63 -> 72.
-- The market objective licenses visibility, not completion or acquisition.
return {{
  id = "murphy_market_pickup",
  kind = "weapon",
  itemId = "Items.Preset_Baton_Murphy",
  objective = "ep1/quests/main_quest/q304_deal/07a_songbird_escape/03_cross_the_market",
  requiredFacts = {{ name = "q304_09b_prep_vehicle_room_gameplay", minimum = 1 }},
  hintOnly = true,
  hiddenCategory = "unmarked_optional_loot",
  hiddenReason = "Штатная цель ведёт через рынок, но не предлагает обыскать противника с культовой дубинкой.",
  hint = "Пока Сойка ведёт тебя через стадионный рынок, обыщи противника с дубинкой «Закон Мёрфи» перед уходом.",
}, {
  id = "tsumetogi_hiromi_pickup",
  kind = "weapon",
  itemId = "Items.Preset_Katana_Hiromi",
  objective = "quests/side_quest/sq026_04_hiromi/02_penthouse/leave",
  requiredFacts = {{ name = "sq026_hiromi_loot", minimum = 1 }},
  hintOnly = true,
  hiddenCategory = "unmarked_optional_loot",
  hiddenReason = "Цель ведёт из пентхауса, а доступная для подбора катана в кабинете отдельно не отмечена.",
  hint = "Перед уходом из пентхауса Хироми забери «Цумэтоги» в кабинете.",
}}

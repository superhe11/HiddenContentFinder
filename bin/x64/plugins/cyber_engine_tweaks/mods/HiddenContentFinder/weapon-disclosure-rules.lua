-- Explicit native goal handoff; exact approved sources, never item-title grouping.
local M={rules={{item="Items.Preset_Liberty_Rogue", sourceIds={"pride", "c_pride", 249, "r_249"}, owner="quests/main_quest/act_01/q115_rogues_last_flight", objective="quests/main_quest/act_01/q115_rogues_last_flight/07_mikoshi/02b_rogue_gun", batchGroup="pride-smasher-pickup", itemAliases={"Items.Preset_Liberty_Rogue_Stash"}, requiredFacts={{name="q116_active", value=1}, {name="q116_rogue_dead", value=1}}, position={x=-1403.5352, y=148.2636, z=-26.380424}}, {item="Items.Preset_Kolac_Tiny_Mike", sourceIds={"hypercritical", "c_hypercritical"}, owner="quests/street_stories/watson/kabuki/sts_wat_kab_01", objective="quests/street_stories/watson/kabuki/sts_wat_kab_01/sts_wat_kab_01/pick_up_weapon"}}}
function M.apply(items)
  for _,item in ipairs(items)do
    for _,rule in ipairs(M.rules)do
      if (item.itemId or item.item)==rule.item then
        for _,id in ipairs(rule.sourceIds)do
          if item.id==id then
            item.disclosureQuest=rule.owner;item.untilObjective=rule.objective;item.hintOnly=true
            if rule.batchGroup then item.batchGroup=rule.batchGroup end
            if rule.position then
              item.x,item.y,item.z=rule.position.x,rule.position.y,rule.position.z
              item.navigationOnly=true;item.condition='Координаты приблизительные.'
            end
            if rule.requiredFacts then
              item.requiredFacts=item.requiredFacts or {}
              for _,required in ipairs(rule.requiredFacts)do
                local found=false
                for _,existing in ipairs(item.requiredFacts)do
                  if existing.name==required.name and existing.value==required.value then found=true;break end
                end
                if not found then item.requiredFacts[#item.requiredFacts+1]=required end
              end
            end
            if rule.itemAliases then
              item.itemAliases=item.itemAliases or {}
              for _,alias in ipairs(rule.itemAliases)do
                local found=false
                for _,existing in ipairs(item.itemAliases)do if existing==alias then found=true;break end end
                if not found then item.itemAliases[#item.itemAliases+1]=alias end
              end
            end
          end
        end
      end
    end
  end
  return items
end
return M

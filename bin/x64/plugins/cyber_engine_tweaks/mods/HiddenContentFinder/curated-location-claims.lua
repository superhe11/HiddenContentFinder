-- These two source records are the same bat/pool with alternative dialogue flags.
-- Keep the existing curated native-quest rule; borrow only the verified shared point.
local M = {}
local function claimDenny(catalog, sources)
  local target, first, second
  for _, item in ipairs(catalog) do
    if item.id=='c_denny_bat' and item.itemId=='Items.Preset_Baseball_Bat_Denny'
      and item.weaponQuest=='quests/side_quest/sq011_johnny' then target=item end
  end
  for _, item in ipairs(sources) do
    if item.id==85 then first=item elseif item.id==86 then second=item end
  end
  if not target or not first or not second then return {} end
  if first.item~=target.itemId or second.item~=target.itemId then return {} end
  if type(first.x)~='number' or type(first.y)~='number' or type(first.z)~='number' then return {} end
  if first.x~=second.x or first.y~=second.y or first.z~=second.z then return {} end
  target.x,target.y,target.z=first.x,first.y,first.z
  target.landmark=first.landmark
  target.sourceIds={85,86}
  return {[first]=true,[second]=true}
end
local function claimCaretaker(catalog, sources)
  local target, source
  for _, item in ipairs(catalog) do
    if item.id=='c_caretaker_spade' and item.itemId=='Items.Preset_Shovel_Caretaker'
      and item.weaponQuest=='quests/main_quest/act_01/q115_rogues_last_flight' then target=item end
  end
  for _, item in ipairs(sources) do if item.id==250 then source=item end end
  if not target or not source or source.item~='Items.w_melee_shovel' then return {} end
  if type(source.x)~='number' or type(source.y)~='number' or type(source.z)~='number' then return {} end
  -- Installed TweakDB: both weapon records share LocKey 40465, type and IconicWeapon tag.
  target.x,target.y,target.z=source.x,source.y,source.z
  target.landmark,target.sourceIds=source.landmark,{250}
  target.itemAliases=target.itemAliases or {}
  local present=false
  for _, alias in ipairs(target.itemAliases) do if alias==source.item then present=true end end
  if not present then target.itemAliases[#target.itemAliases+1]=source.item end
  return {[source]=true}
end
local function claimChingona(catalog, sources)
  local target, source
  for _, item in ipairs(catalog) do
    if item.id=='c_la_chingona_dorada' and item.itemId=='Items.Preset_Nue_Jackie_Iconic'
      and item.weaponQuest=='quests/side_quest/sq018_jackie' then target=item end
  end
  for _, item in ipairs(sources) do if item.id==215 then source=item end end
  if not target or not source or source.item~='Items.Preset_Nue_Jackie' then return {} end
  if type(source.x)~='number' or type(source.y)~='number' or type(source.z)~='number' then return {} end
  -- Raw sector read: two sq018_jackies_gun entities on the ofrenda table at this point
  -- (gem-world-objects.json). Both records belong to the Nue_Jackie iconic family.
  target.x,target.y,target.z=source.x,source.y,source.z
  target.landmark,target.sourceIds=source.landmark,{215}
  target.itemAliases=target.itemAliases or {}
  local present=false
  for _, alias in ipairs(target.itemAliases) do if alias==source.item then present=true end end
  if not present then target.itemAliases[#target.itemAliases+1]=source.item end
  return {[source]=true}
end
function M.apply(catalog, sources)
  local claims=claimDenny(catalog,sources)
  for source in pairs(claimCaretaker(catalog,sources)) do claims[source]=true end
  for source in pairs(claimChingona(catalog,sources)) do claims[source]=true end
  local heist
  for _,item in ipairs(catalog)do
    if item.id=='c_heist_yorinobu_clothes' and item.collectionQuest=='quests/main_quest/prologue/q005_heist' then heist=item end
  end
  if heist then
    local targets={};for _,target in ipairs(heist.collectionTargets or {})do targets[target.itemId]=true end
    local expected={[6]='Items.Q005_Steel_Dragons_Coat',[7]='Items.Q005_Yorinobu_FormalPants'}
    for _,source in ipairs(sources)do
      if expected[source.id] and source.item==expected[source.id] and targets[source.item] and not source.journal then claims[source]=true end
    end
  end
  return claims
end
return M

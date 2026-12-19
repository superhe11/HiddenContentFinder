local i18n = require('i18n')
local questTitles = require('quest-titles')
local membership = require('vendor-membership')
local vendorStaticCheck = require('vendor-static-check')
-- Quest state establishes an opportunity, not permanent loss or past ownership.
local M = {}
function M.assess(item, state)
  if not item.marketAlternative and membership[item.itemId] ~= 'absent_from_snapshot' then return 'unknown' end
  if state == 'active' then return 'available' end
  if state == 'succeeded' or state == 'failed' then return 'review' end
  if state == 'inactive' then return 'pending' end
  return 'unknown'
end
-- A shop listing is a recovery option, not proof of purchase or a reason
-- to suppress the original quest. Only nil here exposes the primary route.
function M.pickup(item,read,journal)
  local source=item.pickupSource
  local quest=item.weaponQuest
  local state=quest and journal(quest)
  if state=='active' then return end
  local shop=vendorStaticCheck.check(item.itemId,read)
  local stadium=read('ep1_side_content')>0
  local otherPath=item.id=='c_apparition' and read('q000_corpo_background')==0
  if source=='quest' and not otherPath and state=='inactive' and shop~='static_conditions_met' then
    if item.id=='c_crimestopper' then
      if read('q304_done')>0 then return 'conditions','Возьми заказ «С тяжёлым сердцем» и зайди в «Тяжёлые сердца».' end
      return 'later','После «Судного дня» возьми заказ «С тяжёлым сердцем» у Хэндса.'
    end
    if item.id=='c_hercules_3ax' then
      if read('q304_done')>0 then return 'conditions','Возьми заказ «Путь к искуплению» на стадионе.' end
      return 'later','После «Судного дня» возьми заказ «Путь к искуплению» на стадионе.'
    end
    return 'later',i18n.f('В задании «%s».',questTitles[quest] or quest)
  end
  if shop=='static_conditions_met' then
    if stadium then return 'conditions','Проверь ассортимент Герольда на стадионе в Пёсьем городе.' end
    return 'later','Проверь чёрный рынок, когда откроется вход на стадион.'
  end
  if source=='drop' then
    if stadium then return end
    return 'later','Доберись до Пёсьего города.'
  end
  return 'unknown'
end
return M

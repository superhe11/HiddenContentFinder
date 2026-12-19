-- Static stock checks are not proof of permanent unavailability.
local M = {}
function M.classify(item, ownedNow, storyState, readFact, checkVendor)
  if ownedNow then return 'owned' end
  local ok, prior = pcall(readFact, item.ownedFact)
  if not ok or type(prior) ~= 'number' then return 'unknown' end
  if prior > 0 then return 'previously_acquired' end
  if storyState == 'inactive' or storyState == 'active' then return 'route_upcoming' end
  local shop = checkVendor(item.itemId, readFact)
  if shop == 'unknown' then return 'unknown' end
  if shop == 'static_conditions_met' then return 'shop_candidate' end
  if shop ~= 'static_conditions_not_met' then return 'unknown' end
  if storyState ~= 'succeeded' then return 'unknown' end
  return 'route_review'
end
return M

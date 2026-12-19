-- Pure decision logic; callers must supply verified observations.
local M = {}
function M.assess(rule, state)
  if rule.quest then
    local target = state(rule.quest)
    if target == 'succeeded' then return 'completed' end
    if target == 'failed' then return 'missed' end
    if target == 'active' then return 'active' end
    if target ~= 'inactive' then return 'unknown' end
  end
  if rule.before then
    local before = state(rule.before)
    if before == 'succeeded' then return 'missed' end
    if before ~= 'inactive' then return 'unknown' end
  end
  if rule.after then
    local after = state(rule.after)
    if after == 'inactive' or after == 'active' then return 'pending' end
    if after ~= 'succeeded' then return 'unknown' end
  end
  return 'possible'
end
return M

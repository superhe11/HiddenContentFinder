-- Static generation prerequisites only. Does not inspect dynamic vendor queries.
local M = {}
local rules = require('vendor-rules')
function M.check(itemId, readFact)
  local conditions = rules[itemId]
  if not conditions then return 'unknown' end
  local met = true
  for _, condition in ipairs(conditions) do
    local ok, value = pcall(readFact, condition.fact)
    if not ok or type(value) ~= 'number' then return 'unknown' end
    if condition.op == 'GreaterOrEqual' then
      if value < condition.value then met = false end
    elseif condition.op == 'LessOrEqual' then
      if value > condition.value then met = false end
    else return 'unknown' end
  end
  return met and 'static_conditions_met' or 'static_conditions_not_met'
end
return M

-- Minimum source predicates only. Passing these never proves a reward was received.
local M={}
local function predicate(rule,readFact,readStat)
  local ok,value
  if rule.fact and not rule.stat then ok,value=pcall(readFact,rule.fact)
  elseif rule.stat and not rule.fact then ok,value=pcall(readStat,rule.stat) end
  if not ok or type(value)~='number' or value~=value or value==math.huge or value==-math.huge
      or (rule.fact and value%1~=0) then return 'unknown' end
  if (rule.value~=nil and value==rule.value) or (rule.value==nil and value>=(rule.minimum or 1)) then return 'available' end
  return 'unavailable'
end
local function conjunction(rule,readFact,readStat)
  if type(rule.all)~='table' or #rule.all==0 or rule.fact or rule.stat then return 'unknown' end
  local unknown=false
  for _,condition in ipairs(rule.all)do
    local state=predicate(condition,readFact,readStat)
    if state=='unavailable' then return state end
    if state=='unknown' then unknown=true end
  end
  return unknown and 'unknown' or 'available'
end
function M.any(rules,readFact,readStat)
  if not rules or #rules==0 then return 'available' end
  local unknown=false
  for _,rule in ipairs(rules)do
    local state=rule.all~=nil and conjunction(rule,readFact,readStat) or predicate(rule,readFact,readStat)
    if state=='available' then return state end
    if state=='unknown' then unknown=true end
  end
  return unknown and 'unknown' or 'unavailable'
end
return M

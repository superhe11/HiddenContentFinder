-- Persist an observation after installation; prior elapsed time is unknowable.
local M = {}
function M.ready(id, amount, readDay, readStart, writeStart)
  local ok, now = pcall(readDay)
  if not ok or type(now) ~= 'number' or now < 0 or now ~= math.floor(now) then return nil end
  local key = 'hc_finder_v1_startday_' .. tostring(id)
  local got, start = pcall(readStart, key)
  if not got or type(start) ~= 'number' or start < 0 then return nil end
  if start == 0 then
    local saved, result = pcall(writeStart, key, now + 1)
    if not saved or result == false then return nil end
    return amount <= 0
  end
  local first = start - 1
  if now < first then return nil end
  return now - first >= amount
end
return M

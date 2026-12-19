-- Conditions and completion are read from the installed mws_wat_02 quest phase.
local M = {}
function M.iguana(readFact, hasEgg)
  local function read(name)
    local ok, value = pcall(readFact, name)
    if ok and type(value)=='number' then return value end
    return nil
  end
  local hatched = read('mws_wat_02_iguana_hatched')
  if hatched and hatched>=1 then return 'complete' end
  if hatched==nil then return 'unknown' end
  local placed = read('mws_wat_02_egg_placed')
  if placed and placed>=1 then return 'waiting' end
  if placed==nil then return 'unknown' end
  local act = read('q101_done')
  if act==nil then return 'unknown' end
  if act<1 then return 'pending' end
  local ok, owned = pcall(hasEgg)
  if ok and owned==true then return 'place' end
  return 'unknown'
end
return M

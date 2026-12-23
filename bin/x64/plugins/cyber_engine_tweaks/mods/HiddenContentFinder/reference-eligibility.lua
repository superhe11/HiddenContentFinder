-- No writes to game facts; an unknown prerequisite never becomes available.
local M = {}
local function compare(read, condition)
  local ok, actual = pcall(read, condition.name)
  if not ok or type(actual) ~= 'number' then return nil end
  if condition.op == 'Equal' then return actual == condition.value end
  if condition.op == 'Greater' then return actual > condition.value end
  if condition.op == 'GreaterOrEqual' then return actual >= condition.value end
  return nil
end
function M.assess(item, readFact, hasItem, shardRead, readStat, dayReady, vehicleUnlocked, knowsRecipe, shardAvailable)
  -- Conflicting location/source data cannot establish access, even with an item.
  if item.sourceUncertain then return 'unknown' end
  -- Placing the Konpeki egg consumes it. Hatching is a separate home card.
  if item.item=='Items.q005_iguana_egg' and not item.journal and not item.rewardUncertain then
    for _,key in ipairs({'mws_wat_02_egg_placed','mws_wat_02_iguana_hatched'}) do
      local ok,value=pcall(readFact,key)
      if ok and type(value)=='number' and value>=1 then return 'complete' end
    end
  end
  if item.item and not item.journal and not item.rewardUncertain then
    local ok, found = pcall(hasItem, item.item)
    if ok and found == true then return 'complete' end
  end
  if not item.journal and not item.rewardUncertain then
    for _, alias in ipairs(item.itemAliases or {}) do
      local ok, found=pcall(hasItem,alias)
      if ok and found==true then return 'complete' end
    end
    if item.recipeTargets and type(knowsRecipe)=='function' then
      local ok, known=pcall(knowsRecipe,item.recipeTargets)
      if ok and known==true then return 'complete' end
    end
  end
  if item.journal then
    local ok, found = pcall(shardRead, item.journal)
    if ok and found == true then return 'complete' end
    if type(shardAvailable)=='function' then
      local known,available=pcall(shardAvailable,item.journal)
      if known and available==true then return 'available_reading' end
    end
  end
  if not item.journal and item.vehicle and type(vehicleUnlocked) == 'function' then
    local ok, unlocked = pcall(vehicleUnlocked, item.vehicle)
    if ok and unlocked == true then return 'complete' end
  end
  if not item.journal and item.postFact and compare(readFact, item.postFact) == true then return 'complete' end
  if item.hiddenDuring then
    local started = compare(readFact, {name=item.hiddenDuring.started, op='Greater', value=0})
    local finished = compare(readFact, {name=item.hiddenDuring.finished, op='Greater', value=0})
    if started == true and finished == false then return 'unavailable' end
    if started == nil or finished == nil then return 'unknown' end
  end
  if item.doneFact and compare(readFact, {name=item.doneFact, op='GreaterOrEqual', value=1}) == true then return 'complete' end
  local dayConditions = {}
  for _, condition in ipairs(item.pre or {}) do
    if condition.type == 'item' then
      local ok, found = pcall(hasItem, condition.name)
      -- A failed lookup or missing item is not proof it was never obtained.
      if not ok or found ~= true then return 'unknown' end
    elseif condition.type == 'fact' then
      local value = compare(readFact, condition)
      if value == nil then return 'unknown' end
      if not value then return 'unavailable' end
    elseif condition.type == 'streetCred' then
      if type(readStat) ~= 'function' then return 'unknown' end
      local value = compare(readStat, condition)
      if value == nil then return 'unknown' end
      if not value then return 'unavailable' end
    elseif condition.type == 'days' then
      dayConditions[#dayConditions + 1] = condition
    else
      return 'unknown'
    end
  end
  -- Start the clock only after all other prerequisites are true.
  for _, condition in ipairs(dayConditions) do
    if type(dayReady) ~= 'function' then return 'unknown' end
    local ok, ready = pcall(dayReady, item.id, condition.value)
    if not ok or ready == nil then return 'unknown' end
    if not ready then return 'unavailable' end
  end
  return 'available_completion_unknown'
end
return M

local M = {}
function M.choose(gems, get, x, y, limit, isOwned, isResolved, wasNearby, isOpportunity, batchGroup)
  local active, candidates, postponed, resolved = {}, {}, {}, {}
  local nearby = {}
  local urgent = {}
  local groups,covered={},{}
  for _, g in ipairs(gems) do
    local s = get(g.id)
    if batchGroup then
      local ok,key=pcall(batchGroup,g)
      if ok and type(key)=='string' and key~='' then
        groups[g.id]=key
        if s==1 or s==2 or s==3 or s==4 then covered[key]=true end
      end
    end
    if s == 1 then
      if isResolved and isResolved(g) then resolved[#resolved + 1] = g
      else active[#active + 1] = g end
    elseif s == 0 and (not isOwned or not isOwned(g)) then
      candidates[#candidates + 1] = g
      if isOpportunity then
        local ok,value=pcall(isOpportunity,g)
        urgent[g.id]=ok and value==true
      end
      if wasNearby then
        local ok, value = pcall(wasNearby, g.id)
        nearby[g.id] = ok and value == 1
      end
    elseif s == 3 then postponed[#postponed + 1] = g end
  end
  table.sort(active, function(a,b) return tostring(a.id) < tostring(b.id) end)
  table.sort(candidates, function(a,b)
    if urgent[a.id]~=urgent[b.id] then return urgent[a.id]==true end
    if a.hint and not b.hint then return true end
    if b.hint and not a.hint then return false end
    if a.hint and b.hint then
      local rank = { quest = 1, weapon = 2, item = 3, pet = 3, vehicle = 3 }
      local ar, br = rank[a.kind] or 4, rank[b.kind] or 4
      if ar ~= br then return ar < br end
      local ap, bp = a.priority or math.huge, b.priority or math.huge
      if ap ~= bp then return ap < bp end
      return tostring(a.id) < tostring(b.id)
    end
    if nearby[a.id] ~= nearby[b.id] then return nearby[a.id] ~= true end
    local da=(a.x-x)^2+(a.y-y)^2
    local db=(b.x-x)^2+(b.y-y)^2
    if da == db then return tostring(a.id) < tostring(b.id) end
    return da < db
  end)
  local opportunities={}
  for _,candidate in ipairs(candidates)do
    local group=groups[candidate.id]
    if urgent[candidate.id] and (not group or not covered[group]) then opportunities[#opportunities+1]=candidate end
  end
  local nextItems, deferred = {}, {}
  local remaining = math.max(0, limit-#active)
  local function close(a, b)
    if not (a.x and a.y and b.x and b.y) then return false end
    if a.z and b.z and math.abs(a.z-b.z) > 8 then return false end
    local dx, dy = a.x-b.x, a.y-b.y
    return dx*dx + dy*dy < 20*20
  end
  for _, candidate in ipairs(candidates) do
    local key=groups[candidate.id]
    if not key or not covered[key] then
    local tooClose = false
    for _, item in ipairs(active) do if close(candidate, item) then tooClose = true; break end end
    if not tooClose then
      for _, item in ipairs(nextItems) do if close(candidate, item) then tooClose = true; break end end
    end
    if #nextItems < remaining and not tooClose then
      nextItems[#nextItems+1] = candidate
      if key then covered[key]=true end
    elseif tooClose then
      deferred[#deferred+1] = candidate
    end
    end
  end
  -- Never permanently exclude a separate place solely because it is nearby.
  for _, candidate in ipairs(deferred) do
    if #nextItems >= remaining then break end
    local key=groups[candidate.id]
    if not key or not covered[key] then
      nextItems[#nextItems+1] = candidate
      if key then covered[key]=true end
    end
  end
  return active, nextItems, postponed, resolved, opportunities
end
return M

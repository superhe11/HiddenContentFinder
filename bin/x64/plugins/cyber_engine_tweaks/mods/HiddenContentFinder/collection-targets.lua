-- Each part remembers only its own positive observation, scoped to the current save.
local M={}
local function key(item,target)
  assert(type(item.id)=='string' and item.id:match('^[a-z0-9_]+$'))
  assert(type(target.key)=='string' and target.key:match('^[a-z0-9_]+$'))
  return 'hc_finder_v1_part_'..item.id..'_'..target.key
end
function M.keyFor(item,target)return key(item,target)end
local function seen(item,target,read)
  local ok,value=pcall(read,key(item,target))
  return ok and value==1
end
function M.priorObserved(target,read)
  for _,name in ipairs(target.priorOwnershipFacts or {})do
    if type(name)=='string' and name:match('^hc_finder_v1_seen_[a-z0-9_]+$')then
      local ok,value=pcall(read,name)
      if ok and value==1 then return true end
    end
  end
  return false
end
function M.observe(item,read,write,owns)
  for _,target in ipairs(item.collectionTargets or {}) do
    if not seen(item,target,read) then
      local prior=M.priorObserved(target,read)
      local ok,owned=false,false
      if not prior then ok,owned=pcall(owns,target)end
      if prior or (ok and owned==true) then pcall(write,key(item,target),1) end
    end
  end
end
function M.complete(item,read)
  if not item.collectionTargets or #item.collectionTargets==0 then return false end
  if item.collectionMode=='any' then
    for _,target in ipairs(item.collectionTargets)do if seen(item,target,read) then return true end end
    return false
  end
  for _,target in ipairs(item.collectionTargets) do if not seen(item,target,read) then return false end end
  return true
end
function M.missing(item,read)
  if item.collectionMode=='any' and M.complete(item,read) then return {} end
  local labels={}
  for _,target in ipairs(item.collectionTargets or {}) do
    if not seen(item,target,read) then labels[#labels+1]=target.label end
  end
  return labels
end
return M

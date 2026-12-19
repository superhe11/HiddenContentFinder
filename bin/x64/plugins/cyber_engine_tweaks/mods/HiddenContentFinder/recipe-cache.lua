-- Whitelisted result identities; cache only booleans, never native book handles.
local M={}
function M.new(items,probe)
  local ids,allowed,values={}, {}, {}
  for _,item in ipairs(items)do
    for _,field in ipairs({'craftTargets','recipeTargets','recipePickupTargets'})do
      for _,id in ipairs(item[field] or {})do
        if type(id)=='string' and id:find('Items.',1,true)==1 and not allowed[id] then
          allowed[id]=true;ids[#ids+1]=id
        end
      end
    end
  end
  table.sort(ids)
  local cursor=1
  local cache={}
  function cache.any(targets)
    if type(targets)~='table' or #targets==0 then return nil end
    local unknown=false
    for _,id in ipairs(targets)do
      if allowed[id] and values[id]==true then return true end
      if not allowed[id] or values[id]~=false then unknown=true end
    end
    if unknown then return nil end
    return false
  end
  function cache.step(book)
    for _=1,math.min(8,#ids)do
      local id=ids[cursor];cursor=cursor%#ids+1
      local ok,value=pcall(probe,id,book)
      if ok and type(value)=='boolean' then values[id]=value else values[id]=nil end
    end
  end
  function cache.reset()values={};cursor=1 end
  return cache
end
return M

-- CET exposes no coroutine library. Queue explicit per-item jobs instead.
local M = {}
function M.new(clock, budget, limit)
  clock, budget, limit = clock or os.clock, budget or .002, limit or 64
  local stages, cursor, cycle
  local api = {completed=0}
  function api.busy() return stages ~= nil end
  function api.cancel() stages,cursor,cycle=nil,nil,nil end
  function api.start(build)
    if stages then return false end
    stages,cursor,cycle={},1,{slices=0,total=0,maximum=0}
    build(function(run) stages[#stages+1]={run=run} end,
      function(items,run) stages[#stages+1]={items=items,run=run,index=1} end)
    return true
  end
  function api.step()
    if not stages then return true end
    local start, snapshot = clock(), stages
    for _ = 1, limit do
      local stage=stages[cursor]
      if not stage then break end
      local ok,err=true,nil
      if stage.items then
        local item=stage.items[stage.index]
        if item then
          stage.index=stage.index+1
          ok,err=pcall(stage.run,item)
        else cursor=cursor+1 end
      else
        cursor=cursor+1
        ok,err=pcall(stage.run)
      end
      if not ok then api.cancel();return false,err end
      if stages~=snapshot then return true end
      if clock()-start>=budget then break end
    end
    local elapsed=math.max(0,clock()-start)
    cycle.slices=cycle.slices+1
    cycle.total=cycle.total+elapsed
    cycle.maximum=math.max(cycle.maximum,elapsed)
    if not stages[cursor] then
      api.completed=api.completed+1;api.last=cycle;api.cancel()
    end
    return true
  end
  return api
end
return M

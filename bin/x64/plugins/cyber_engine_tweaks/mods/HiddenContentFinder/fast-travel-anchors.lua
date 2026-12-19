-- Read existing fast-travel mappins only. Does not register/unlock/travel or change native pins.
local M = {}
local function validPosition(p)
  if not p then return nil end
  local x,y,z=tonumber(p.x),tonumber(p.y),tonumber(p.z)
  if not x or not y or not z or x~=x or y~=y or z~=z then return nil end
  if math.abs(x)>100000 or math.abs(y)>100000 or math.abs(z)>10000 then return nil end
  if x==0 and y==0 and z==0 then return nil end
  return {x=x,y=y,z=z}
end
function M.resolve(items, game)
  local result,wanted={},{}
  for _,item in ipairs(items) do
    local ok,id=pcall(function()return TweakDBID.new(item.anchorRecord)end)
    if ok and id then wanted[#wanted+1]={item=item,record=id,ep1=item.anchorEP1~=false} end
  end
  if #wanted==0 then return result end
  local ok,points,system=pcall(function()
    local travel=game.GetScriptableSystemsContainer():Get('FastTravelSystem')
    return travel:GetFastTravelPoints(),game.GetMappinSystem()
  end)
  if not ok or type(points)~='table' or not system then return result end
  local positions,ambiguous={},{}
  for _,point in ipairs(points) do
    local good,record,pos,ep1=pcall(function()
      if not point:IsValid() or not point:ShouldShowMappinOnWorldMap() then return end
      local ep1=point:IsAnEP1Node()
      local record=point:GetPointRecord()
      local matched=false
      for _,entry in ipairs(wanted) do if record==entry.record and ep1==entry.ep1 then matched=true;break end end
      if not matched then return end
      local id=point.mappinID
      if not id or id.value==nil or id.value==0 then return end
      local mappin=system:GetMappin(id)
      if not mappin then return end
      return record,validPosition(mappin:GetWorldPosition()),ep1
    end)
    if good and record and pos then
      for _,entry in ipairs(wanted) do
        if record==entry.record and ep1==entry.ep1 then
          local previous=positions[entry.item.id]
          if previous and (math.abs(previous.x-pos.x)>1 or math.abs(previous.y-pos.y)>1 or math.abs(previous.z-pos.z)>1) then
            ambiguous[entry.item.id]=true
          elseif not previous then positions[entry.item.id]=pos end
        end
      end
    end
  end
  for id,pos in pairs(positions) do if not ambiguous[id] then result[id]=pos end end
  return result
end

function M.nearest(game, target)
  local travel = game.GetScriptableSystemsContainer():Get('FastTravelSystem')
  if not travel or not travel:IsFastTravelEnabled() then return end
  local system = game.GetMappinSystem()
  local nearest, nearestDistance
  for _, point in ipairs(travel:GetFastTravelPoints()) do
    local ok, position, marker = pcall(function()
      if not point:IsValid() or not point:ShouldShowMappinOnWorldMap() then return end
      local mappin = system:GetMappin(point.mappinID)
      if mappin then return validPosition(mappin:GetWorldPosition()), point:GetMarkerRef() end
    end)
    if ok and position and marker then
      local dx, dy, dz = position.x - target.x, position.y - target.y, position.z - target.z
      local distance = dx * dx + dy * dy + dz * dz
      if not nearestDistance or distance < nearestDistance then
        nearest, nearestDistance = {position=position, marker=marker}, distance
      end
    end
  end
  return nearest
end
return M

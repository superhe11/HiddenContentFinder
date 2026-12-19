-- Read only the reward records referenced by local guidance; no account requests.
local allowed={}
for _,item in ipairs(require('my-rewards-routes'))do allowed[item.rewardRecord]=true end
for _,item in ipairs(require('my-rewards-clothing-routes'))do allowed[item.rewardRecord]=true end
local M={}
function M.probe(game,path)
  if not path or not allowed[path] then return 'unknown' end
  local ok,result=pcall(function()
    local record=TweakDBInterface.GetGOGRewardRecord(TweakDBID.new(path))
    if not record then return 'unknown' end
    local unlocked=game.GetOnlineSystem():IsRewardUnlocked(record)
    if unlocked==true then return 'available' end
    if unlocked==false then return 'unavailable' end
    return 'unknown'
  end)
  return ok and result or 'unknown'
end
return M

-- mq006_02_finale.scene resets mq006_ride_finished on leaving the cart
-- (nodes 536 and 540). Preserve the positive receipt in this save.
local M={key='hc_finder_v1_rollercoaster_ride_finished'}
function M.complete(game)
  local ok,done=pcall(function()
    local q=game.GetQuestsSystem()
    if q:GetFactStr(M.key)>0 then return true end
    if q:GetFactStr('mq006_ride_finished')>0 then
      -- A failed save write must not hide the live native confirmation.
      pcall(function()q:SetFactStr(M.key,1)end)
      return true
    end
    -- mq006.questphase: on the no-quest branch (52), scene exit 175
    -- leads to phase 51 which unlocks repeats. Repair and proximity alone
    -- precede the ride. Normal quest exits can also enable repeats.
    return q:GetFactStr('mq006_enable_repeatable_rollercoaster')==1
       and q:GetFactStr('mq006_ride_no_quest')==1
       and q:GetFactStr('mq006_roller_coaster_fixed')>=1
  end)
  return ok and done==true
end
return M

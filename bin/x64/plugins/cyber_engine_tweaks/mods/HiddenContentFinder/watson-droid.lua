-- mws_wat_01.scene: Repair choice 10 -> section 4 -> dance choice 13.
-- The native done fact waits for leaving the area after the dance (node 65).
-- Seeing the second dialogue at this actor proves repair without requiring a dance.
local M={key='hc_finder_v1_watson_droid_repaired'}
function M.capture(game,data,localize)
  local ok,recorded=pcall(function()
    local q=game.GetQuestsSystem()
    if q:GetFactStr(M.key)~=0 or q:GetFactStr('mws_wat_01_started')<1 then return false end
    local p=game.GetPlayer():GetWorldPosition()
    local dx,dy,dz=p.x+1116.6669,p.y-1754.8235,p.z-10.709938
    if dx*dx+dy*dy+dz*dz>100 then return false end
    local key='LocKey#2820210328736907268'
    local caption=localize(key)
    if type(caption)~='string' or caption=='' or caption==key then return false end
    for _,hub in ipairs(data.choiceHubs or {})do
      for _,choice in ipairs(hub.choices or {})do
        if choice.localizedName==caption then
          q:SetFactStr(M.key,1)
          return true
        end
      end
    end
    return false
  end)
  return ok and recorded==true
end
function M.install(observe,game)
  if type(observe)~='function' then return end
  observe('dialogWidgetGameController','UpdateDialogsData',function(_,data)
    M.capture(game,data,function(key)return GetLocalizedText(key)end)
  end)
end
return M

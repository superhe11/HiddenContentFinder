-- These activities can be repeated without a lasting native quest completion.
local M={}
local cat='r_237'
local binoculars='r_8'

-- Older versions kept both the completion and a separate visit. Only accept
-- this pair for the two confirmed activities, never for items or choices.
function M.previous(id,read)
  if id~=cat and id~=binoculars then return false end
  return read('hc_finder_v1_gem_'..id)==2 and read('hc_finder_v1_near_'..id)==1
end

local function record(game,item)
  local p=game.GetPlayer():GetWorldPosition()
  local dx,dy,dz=p.x-item.x,p.y-item.y,p.z-item.z
  if not (dx*dx+dy*dy+dz*dz<=9) then return end
  local q=game.GetQuestsSystem()
  local key='hc_finder_v1_seen_'..item.id
  if q:GetFactStr(key)==0 then q:SetFactStr(key,1) end
end

function M.install(observe,game,items,localize)
  if type(observe)~='function' then return end
  pcall(observe,'hudSightseeingBinocularsController','OnInitialize',function()
    pcall(record,game,items[binoculars])
  end)
  -- wst_cat_dtn_01_scene: 144 offers the seat. The second choice (147)
  -- appears once V is seated. Do not count the initial interaction prompt.
  pcall(observe,'dialogWidgetGameController','UpdateDialogsData',function(_,data)
    pcall(function()
      local caption
      for _,hub in ipairs(data.choiceHubs or {}) do
        for _,choice in ipairs(hub.choices or {}) do
          local key='LocKey#4159311822103216132'
          caption=caption or localize(key)
          if type(caption)~='string' or caption=='' or caption==key then return end
          if choice.localizedName==caption then
            record(game,items[cat])
            return
          end
        end
      end
    end)
  end)
end
return M

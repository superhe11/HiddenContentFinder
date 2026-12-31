-- These activities can be repeated without a lasting native quest completion.
local M={}
local cat='r_237'
local binoculars='r_8'

-- Older versions kept both the completion and a separate visit. Only accept
-- this pair for the two confirmed activities, never for items or choices.
function M.previous(id,read)
  if id~=cat and id~=binoculars then return false end
  return read('hc_finder_v1_seen_'..id)==1 or
    (read('hc_finder_v1_gem_'..id)==2 and read('hc_finder_v1_near_'..id)==1)
end

local function record(game,item,notify)
  local p=game.GetPlayer():GetWorldPosition()
  local dx,dy,dz=p.x-item.x,p.y-item.y,p.z-item.z
  if not (dx*dx+dy*dy+dz*dz<=9) then return end
  local q=game.GetQuestsSystem()
  local key='hc_finder_v1_seen_'..item.id
  if q:GetFactStr(key)~=0 then return end
  q:SetFactStr(key,1)
  if notify and q:GetFactStr(key)==1 then notify(item.id) end
end

local function normalize(text)
  if type(text)~='string' then return '' end
  return text:match('^%s*%[?%s*(.-)%s*%]?%s*$')
end
function M.install(observe,game,items,localize,notify)
  if type(observe)~='function' then return end
  pcall(observe,'hudSightseeingBinocularsController','OnInitialize',function()
    pcall(record,game,items[binoculars],notify)
  end)
  -- wst_cat_dtn_01_scene: 144 offers the seat. The second choice (147)
  -- appears once V is seated. Do not count the initial interaction prompt.
  local key='LocKey#4159311822103216132'
  local function check(hub)
    local caption
    for _,choice in ipairs(hub.choices or {}) do
      local text=choice.localizedName
      if text~=key and not caption then
        local ok,value=pcall(localize,key)
        caption=ok and normalize(value) or ''
      end
      if text==key or (caption~='' and normalize(text)==caption) then
        record(game,items[cat],notify)
        return
      end
    end
  end
  pcall(observe,'dialogWidgetGameController','UpdateDialogsData',function(_,data)
    if data then for _,hub in ipairs(data.choiceHubs or {}) do pcall(check,hub) end end
  end)
  -- The HUD also passes the individual hub to its renderer.
  pcall(observe,'DialogHubLogicController','SetData',function(_,hub)
    pcall(check,hub)
  end)
end
return M

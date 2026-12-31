-- Keep the native static mappin for routing. Only change widgets for our exact IDs.
local M = {}
local describe, hasLabels, tooltip, tracker
local reported = {}
local function report(key, message)
  if reported[key] then return end
  reported[key] = true
  if spdlog and spdlog.info then
    spdlog.info('[HCF 1.1.3 map2] '..key..' '..tostring(message))
  end
end

local function setIcon(ref, surface)
  if not ref then return end
  local part = CName and CName.new('minor_quest') or 'minor_quest'
  inkImageRef.SetTexturePart(ref, part)
  report(surface, 'minor_quest requested')
end

-- A weak base controller may not expose the derived class's editable fields.
-- Resolve the two visible native placeholders in the default tooltip only.
local function field(object, name)
  if not object then return end
  local ok, value = pcall(function() return object[name] end)
  if ok then return value end
end

local function findLines(root)
  if not root then return end
  local ok,unknown = pcall(GetLocalizedText,'UI-MappinTypes-UNKNOWN')
  if not ok then unknown=nil end
  local found, count = {}, 0
  local function visit(widget, depth)
    if not widget or depth>12 or count>=150 then return end
    count=count+1
    if depth>0 and field(widget,'IsVisible') and not widget:IsVisible() then return end
    if field(widget,'GetText') then
      local value=widget:GetText()
      if value and value~='' and (value==unknown or value=='UI-MappinTypes-UNKNOWN'
          or value=='Unknown' or value=='UNKNOWN' or value=='Неизвестно' or value=='НЕИЗВЕСТНО') then
        found[#found+1]=widget
      end
    elseif field(widget,'GetNumChildren') then
      for i=0,widget:GetNumChildren()-1 do visit(widget:GetWidgetByIndex(i),depth+1) end
    end
  end
  visit(root,0)
  if #found==2 then return found[1],found[2] end
  report('tooltip tree','visited '..count..', placeholders '..#found)
end

local function widgetFor(ref)
  if ref and inkWidgetRef and inkWidgetRef.Get then
    local ok,w=pcall(inkWidgetRef.Get,ref)
    if ok then return w end
  end
end

local function setText(ref, widget, value, previous, key)
  local function read()
    if widget and field(widget,'GetText') then return widget:GetText() end
    if ref and inkTextRef.GetText then return inkTextRef.GetText(ref) end
  end
  local ok,live=pcall(read)
  if ok and (live==value or (live==nil and previous==value)) then return false end
  if widget and field(widget,'SetTextDirect') then
    widget:SetTextDirect(value)
  elseif ref and inkTextRef.SetTextDirect then
    inkTextRef.SetTextDirect(ref,value)
  elseif widget and field(widget,'SetText') then
    widget:SetText(value)
  else
    inkTextRef.SetText(ref,value)
  end
  local verified,actual=pcall(read)
  if verified and actual==value then report(key,'readback OK')
  else report(key..' unverified',verified and type(actual) or 'read failed') end
  return true
end

local function update(state, hud)
  local c = state.controller
  local pin = state.mappin
  if hud then pin = c.m_currentMappin end
  local text = pin and describe(pin)
  if not text then return false end
  if state.menu then
    local selected=state.menu.selectedMappin
    if not selected or describe(selected:GetMappin())~=text then return false end
  end
  local title, hint
  if hud then
    title, hint = c.m_TrackedMappinTitle, state.objective.m_objectiveTitle
  else
    title, hint = field(c,'m_titleText'), field(c,'m_descText')
  end
  local label = hud and 'HUD' or 'tooltip'
  if state.line1 or not title or not hint then
    if not hud and not state.line1 then
      local root = state.root or (field(c,'GetRootWidget') and c:GetRootWidget())
      state.line1,state.line2=findLines(root)
    end
    if not state.line1 or not state.line2 then
      report(label..' missing fields', 'title='..type(title)..' hint='..type(hint))
      return false
    end
    title,hint=nil,nil
    report(label..' fallback','found both visible labels')
  end
  local wroteTitle = setText(title, state.line1 or widgetFor(title), text.title, state.title, label..' title')
  local wroteHint = setText(hint, state.line2 or widgetFor(hint), text.hint, state.hint, label..' hint')
  if not hud and hint and (wroteTitle or wroteHint) then
    inkTextRef.SetVisible(hint, true)
    if c.m_threatLevelPanel then inkWidgetRef.SetVisible(c.m_threatLevelPanel, false) end
  end
  state.title, state.hint = text.title, text.hint
  return true
end

local function refresh(state, hud)
  if not state then return end
  local ok, keep = pcall(update, state, hud)
  if not ok then report(hud and 'HUD error' or 'tooltip error', keep)
  elseif keep then return state end
end

function M.reset()
  tooltip, tracker = nil, nil
end
function M.refresh()
  tooltip = refresh(tooltip, false)
  tracker = refresh(tracker, true)
end

local function showTooltip(controller, data)
  if not controller or not data or not data.mappin or not describe(data.mappin) then tooltip=nil; return end
  if tooltip and tooltip.line1 and tooltip.mappin==data.mappin then
    tooltip=refresh(tooltip,false)
  else
    tooltip = refresh({controller=controller, mappin=data.mappin}, false)
  end
  setIcon(field(controller,'m_icon'), 'tooltip icon')
end

-- SetData uses a script_ref parameter. OnSelectedMappinChanged runs after
-- SetData and Show, and gives us the real pin without unpacking script_ref.
local function selectedTooltip(menu, old, selected)
  local previous=tooltip
  tooltip=nil
  if not selected then return end
  local pin=selected:GetMappin()
  if not pin or not describe(pin) then return end
  report('selection','matched HCF pin')
  if previous and previous.line1 and previous.mappin==pin then
    previous.menu=menu
    tooltip=refresh(previous,false)
    if tooltip then return end
  end
  local container=menu.m_tooltipController
  if not container then report('selection','no tooltip container'); return end
  local root=widgetFor(container.m_defaultTooltip)
  local c=container.m_defaultTooltipController
  if root and field(root,'GetControllerByType') then
    local ok,typed=pcall(function()return root:GetControllerByType(CName.new('WorldMapTooltipController'))end)
    if ok and typed then c=typed end
  end
  if not root and field(c,'GetRootWidget') then root=c:GetRootWidget() end
  if not root and not c and field(container,'GetRootWidget') then root=container:GetRootWidget() end
  if not c and not root then report('selection','no default widget');return end
  local state={controller=c,root=root,mappin=pin}
  if root and field(c,'m_titleText') and field(c,'m_descText') then
    state.line1,state.line2=findLines(root)
  end
  if menu.selectedMappin then state.menu=menu end
  tooltip=refresh(state,false)
  setIcon(field(c,'m_icon'),'tooltip icon')
end

local function iconHook(surface)
  return function(controller)
    if hasLabels and not hasLabels() then return end
    local pin = controller:GetMappin()
    if pin and describe(pin) then setIcon(controller.iconWidget, surface) end
  end
end

function M.install(observeAfter, resolver, active)
  if type(observeAfter) ~= 'function' then return end
  describe, hasLabels = resolver, active
  -- Isolate optional UI hooks so a missing class cannot disable HUD tracking.
  local function hook(class, method, handler)
    local key = class..'.'..method
    local ok, err = pcall(observeAfter, class, method, function(...)
      local success, problem = pcall(handler, ...)
      if not success then report(key..' error', problem) end
    end)
    if not ok then report(key..' unavailable', err) end
  end
  hook('QuestTrackerGameController', 'OnTrackedMappinUpdated', function() tracker=nil end)
  hook('QuestTrackerGameController', 'OnUninitialize', function() tracker=nil end)
  hook('QuestTrackerGameController', 'OnTrackedMappinSpawned', function(controller, newItem)
    tracker = nil
    if not newItem or not describe(controller.m_currentMappin) then return end
    local objective = newItem:GetController()
    if objective then tracker = refresh({controller=controller, objective=objective}, true) end
  end)
  hook('WorldMapMenuGameController', 'OnSelectedMappinChanged', selectedTooltip)
  hook('WorldMapMenuGameController', 'UpdateSelectedMappinTooltip', function(menu)
    selectedTooltip(menu,nil,menu.selectedMappin)
  end)
  hook('WorldMapMenuGameController', 'OnUninitialize', function() tooltip=nil end)
  hook('WorldMapTooltipController', 'SetData', showTooltip)
  hook('WorldMapTooltipContainer', 'SetData', function(container, target, data)
    if not data or not data.mappin or not describe(data.mappin) then tooltip=nil; return end
    if tooltip and tooltip.mappin == data.mappin then return end
    showTooltip(container:GetTooltipController(target), data)
  end)
  for _,class in ipairs({'BaseWorldMapMappinController','MinimapPOIMappinController',
                         'MinimapQuestMappinController','QuestMappinController'}) do
    hook(class, 'UpdateIcon', iconHook(class))
  end
  report('map', 'hooks installed')
end
return M

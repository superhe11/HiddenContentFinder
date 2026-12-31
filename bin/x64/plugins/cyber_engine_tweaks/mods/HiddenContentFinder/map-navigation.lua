local M = {}
local mapOpening = require('map-opening')
local labels, controllers, tracked = {}, {}, {}
local map, ready, pending, result

local function key(id)
  if not id then return nil end
  local value = id.value
  if value ~= nil and value ~= 0 and tostring(value) ~= '0ULL' then
    return tostring(value)
  end
end

local function apply()
  if not pending or not map or not ready then return 'opening' end
  local request = pending
  local ok, state = pcall(function()
    if not request.centered then
      map:GetEntityPreview():MoveTo(request.position)
      request.centered = true
    end
    local controller = controllers[request.key]
    local mappin = controller and controller:GetMappin()
    if not mappin or key(mappin:GetNewMappinID()) ~= request.key then return 'centered' end
    if map:IsFastTravelEnabled() or map:IsDelamainTaxiEnabled() then return 'invalid' end

    -- The same branch as a right-click on an ordinary marker in the world map.
    map:SetSelectedMappin(controller)
    if mappin:IsPlayerTracked() then return 'already_tracked' end
    local selected = map.selectedMappin
    local selectedPin = selected and selected:GetMappin()
    if not selectedPin or key(selectedPin:GetNewMappinID()) ~= request.key then return 'invalid' end
    map:TryTrackQuestOrSetWaypoint()
    if mappin:IsPlayerTracked() then return 'tracked' end
    return 'invalid'
  end)
  if not ok then
    print('[HiddenContentFinder] map tracking error: ' .. tostring(state))
    state = 'invalid'
  end
  if state == 'tracked' or state == 'already_tracked' then tracked[request.key] = true end
  if state ~= 'centered' then pending = nil end
  return state
end

function M.request(id, x, y, z)
  -- A failed replacement must not leave the previous route queued.
  pending, result = nil, nil
  local idKey = key(id)
  if not idKey then return 'invalid' end
  local ok, position = pcall(function() return Vector3.new(x, y, z) end)
  if not ok or not position then return 'invalid' end
  pending = {key=idKey, position=position}
  if map then return apply() end
  if mapOpening.request() == 'requested' then return 'opening' end
  return 'pending'
end

function M.takeResult()
  local state = result
  result = nil
  return state
end

function M.trackedThisSession(id)
  return tracked[key(id)] == true
end

function M.register(id, text)
  local idKey = key(id)
  if idKey then labels[idKey] = text end
end

function M.hasLabels()
  return next(labels)~=nil
end

function M.describe(mappin)
  if mappin then return labels[key(mappin:GetNewMappinID())] end
end

function M.cancel(id)
  local idKey = key(id)
  if not idKey then return end
  labels[idKey], controllers[idKey], tracked[idKey] = nil, nil, nil
  if pending and pending.key == idKey then pending, result = nil, nil end
end

function M.reset()
  labels, controllers, tracked = {}, {}, {}
  map, ready, pending, result = nil, false, nil, nil
end

local function showCardPin(controller)
  if not M.describe(controller:GetMappin()) then return end
  if not map or map:IsFastTravelEnabled() or map:IsDelamainTaxiEnabled() then return end
  controller:StopFadeAnimation()
  local widget = controller:GetRootWidget()
  widget:SetOpacity(1)
  widget:SetVisible(true)
  widget:SetInteractive(true)
end

function M.install(observeAfter)
  if type(observeAfter) ~= 'function' then return end
  observeAfter('WorldMapMenuGameController', 'OnInitialize', function(controller)
    map, ready, controllers = controller, false, {}
  end)
  observeAfter('WorldMapMenuGameController', 'OnUninitialize', function()
    map, ready, pending, controllers = nil, false, nil, {}
  end)
  local function mapReady(controller)
    map, ready = controller, true
    if pending then result = apply() end
  end
  observeAfter('WorldMapMenuGameController', 'OnEntityAttached', mapReady)
  observeAfter('WorldMapMenuGameController', 'OnMapNavigationDelay', mapReady)
  observeAfter('WorldMapMenuGameController', 'OnEntityDetached', function()
    ready, controllers = false, {}
  end)
  observeAfter('BaseWorldMapMappinController', 'OnFiltersChanged', showCardPin)
  observeAfter('BaseWorldMapMappinController', 'OnIntro', function(controller)
    local mappin = controller:GetMappin()
    local idKey = mappin and key(mappin:GetNewMappinID())
    if not idKey or not labels[idKey] then return end
    controllers[idKey] = controller
    if pending and pending.key == idKey then result = apply() end
  end)
end

return M

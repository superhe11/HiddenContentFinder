-- Add text only to this mod's registered mappins, after the game builds its widget.
local M = {}
local describe, tooltipState, trackerState
local function tooltipText(state)
  local text = describe and describe(state.mappin)
  if not text then return false end
  if text.title~=state.title or text.hint~=state.hint then
    inkTextRef.SetText(state.controller.m_titleText, text.title)
    inkTextRef.SetText(state.controller.m_descText, text.hint)
    inkTextRef.SetVisible(state.controller.m_descText, true)
    inkWidgetRef.SetVisible(state.controller.m_threatLevelPanel, false)
    state.title, state.hint = text.title, text.hint
  end
  return true
end
local function trackerText(state)
  local text = describe and describe(state.controller.m_currentMappin)
  if not text then return false end
  if text.title~=state.title or text.hint~=state.hint then
    inkTextRef.SetText(state.controller.m_TrackedMappinTitle, text.title)
    inkTextRef.SetText(state.objective.m_objectiveTitle, text.hint)
    state.title, state.hint = text.title, text.hint
  end
  return true
end
function M.reset()
  tooltipState, trackerState = nil, nil
end
function M.refresh()
  if tooltipState then
    local ok, keep = pcall(tooltipText, tooltipState)
    if not ok or not keep then tooltipState=nil end
  end
  if trackerState then
    local ok, keep = pcall(trackerText, trackerState)
    if not ok or not keep then trackerState=nil end
  end
end
function M.install(observeAfter, resolver)
  if type(observeAfter) ~= 'function' then return end
  describe = resolver
  local function tooltip(controller, data)
    tooltipState = nil
    pcall(function()
      if not data or not describe(data.mappin) then return end
      tooltipState = {controller=controller, mappin=data.mappin}
      M.refresh()
    end)
  end
  observeAfter('WorldMapTooltipContainer', 'SetData', function(container, target, data)
    if not data or not data.mappin or not describe(data.mappin) then
      tooltipState = nil
      return
    end
    tooltip(container:GetTooltipController(target), data)
  end)
  observeAfter('WorldMapMenuGameController', 'OnUninitialize', function() tooltipState=nil end)
  observeAfter('QuestTrackerGameController', 'OnUninitialize', function() trackerState=nil end)
  observeAfter('QuestTrackerGameController', 'OnTrackedMappinSpawned', function(controller, newItem)
    trackerState = nil
    pcall(function()
      if not newItem or not describe(controller.m_currentMappin) then return end
      local objective = newItem:GetController()
      if not objective then return end
      trackerState = {controller=controller, objective=objective}
      M.refresh()
    end)
  end)
end
return M

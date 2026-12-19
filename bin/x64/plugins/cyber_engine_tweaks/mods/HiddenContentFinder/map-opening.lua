-- Explicit map requests use the native StartHubMenuEvent, exactly like the game's own
-- ShowInventory/GotoHubMenu: SetStartMenu('world_map') and queue the event. The game's
-- InGameMenuGameController.OnRequestHubMenu then picks the radial or classic hub itself.
-- (Queuing OnOpenHubMenu_InitData directly from CET could lose the init data and open the
-- hub on its default tab - the cyberware screen.) Queuing is not confirmation that the map
-- opened; map-navigation waits for the world map controller.
local M = {}
function M.request()
  local result = 'unavailable'
  local ok = pcall(function()
    local player = Game.GetPlayer()
    if not player then return end
    if HubMenuUtility.IsPlayerHardwareDisabled(player) ~= false then return end
    local quests = Game.GetQuestsSystem()
    if not quests then return end
    local cutscene = quests:GetFactStr('q301_02a_stadium_stopUIInCutscene')
    if type(cutscene) ~= 'number' then return end
    if cutscene ~= 0 then result = 'blocked'; return end
    local ui = Game.GetUISystem()
    if not ui then return end
    local event = StartHubMenuEvent.new()
    local set = pcall(function() event:SetStartMenu(CName.new('world_map')) end)
    if not set then
      local data = HubMenuInitData.new()
      data.m_menuName = CName.new('world_map')
      event.m_initData = data
    end
    if ui:QueueEvent(event) ~= false then result = 'requested' end
  end)
  return ok and result or 'unavailable'
end
return M

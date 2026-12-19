-- Read the same lifepath/build inputs used by native dialogue checks.
local M={}
M.backgrounds={
  q000_street_kid_background='StreetKid',
  q000_corpo_background='Corporate',
  q000_nomad_background='Nomad',
}
function M.lifePath(game)
  local ok, result = pcall(function()
    local player = game.GetPlayer()
    if not player then return nil end
    local system = game.GetScriptableSystemsContainer():Get('PlayerDevelopmentSystem')
    local path = system:GetLifePath(player)
    for _, name in pairs(M.backgrounds) do
      local value = Enum.new('gamedataLifePath', name)
      if value ~= nil and path == value then return name end
    end
  end)
  if ok and result then return result end
  -- Some CET builds cannot resolve GetLifePath. Only accept one explicit origin.
  local known, origin = pcall(function()
    if not game.GetPlayer() then return nil end
    local q, found = game.GetQuestsSystem(), nil
    for key, name in pairs(M.backgrounds) do
      local flag = q:GetFactStr(key)
      if flag == 1 and not found then found = name
      elseif flag ~= 0 then return nil end
    end
    return found
  end)
  if known then return origin end
end
function M.probe(game,rule)
  local ok,result=pcall(function()
    if type(rule)~='table' or rule.lifePath~='Nomad' or rule.comparison~='CO_GreaterEq' then return {state='unknown'} end
    local player=game.GetPlayer()
    if not player then return {state='unknown'} end
    local path=M.lifePath(game)
    if not path then return {state='unknown'} end
    if path~=rule.lifePath then return {state='unavailable'} end
    local build=TweakDBInterface.GetPlayerBuildRecord(TweakDBID.new(rule.build))
    local assignment=TweakDBInterface.GetContentAssignmentRecord(TweakDBID.new(rule.assignment))
    local difficulty=Enum.new('EGameplayChallengeLevel',rule.difficulty)
    if not build or not assignment or difficulty==nil then return {state='unknown'} end
    local score=RPGManager.GetBuildScore(player,build)
    local required=RPGManager.GetBluelineBuildCheckValue(player,assignment,difficulty)
    if type(score)~='number' or score%1~=0 or score<0 or type(required)~='number' or required%1~=0 or required<0 then return {state='unknown'} end
    -- A low score is preparation to do, not a reason to hide the opportunity.
    return {state='available',score=score,required=required,ready=score>=required}
  end)
  return ok and result or {state='unknown'}
end
function M.hint(game,item)
  local result=M.probe(game,item.buildSource)
  if result.state~='available' then return item.hint end
  if result.ready then return item.hint end
  local i18n=require('i18n')
  return i18n.t(item.hint)..' '..i18n.f('До разговора повысь результат проверки Техники до %d (сейчас %d).',result.required,result.score)
end
return M

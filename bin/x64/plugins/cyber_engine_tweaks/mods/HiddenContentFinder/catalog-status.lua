local catalogGates = require('catalog-gates')
local review = require('condition-review')
local i18n = require('i18n')
local playerBuildSource = require('player-build-source')
local titles = require('quest-titles')
local soloEnding = require('solo-ending')
local weaponBranches = require('weapon-branches')
-- Where each card stands in the current save, with a one-line reason naming the quest.
--   available  the overlay can show it now
--   later      not yet: its quest has not started, or the right stage is not reached
--   closed     its window was inside a quest that is already over and the game can confirm the card
--   unknown    outcome not confirmed by the game
--   done       confirmed by the game
local M = {}
local roots = {}
for path in pairs(titles) do roots[#roots + 1] = path end
table.sort(roots, function(a, b) return #a > #b end)
local function rootOf(path)
  if type(path) ~= 'string' then return nil end
  for _, root in ipairs(roots) do
    if path == root or path:sub(1, #root + 1) == root .. '/' then return root end
  end
end
-- The quest the card depends on: 'during' = the window is inside it, 'after' = it opens afterwards.
local DURING = { 'weaponQuest', 'collectionQuest', 'mapDuring', 'objective', 'untilObjective', 'branchQuest', 'story' }
local AFTER = { 'after', 'mapAfter', 'journal' }
local LIFE_PATH_FACTS = playerBuildSource.backgrounds
local LIFE_PATH_REASONS = {
  StreetKid = 'Только для предыстории «Дитя улиц».',
  Corporate = 'Только для предыстории «Корпорат».',
  Nomad = 'Только для предыстории «Кочевник».',
}
local function requiredLifePath(item)
  if item.buildSource and item.buildSource.lifePath then return item.buildSource.lifePath end
  for _, rule in ipairs(item.pre or {}) do
    if rule.type == 'fact' and rule.op == 'Equal' and rule.value == 1 and LIFE_PATH_FACTS[rule.name] then
      return LIFE_PATH_FACTS[rule.name]
    end
  end
end
function M.governing(item)
  for _, field in ipairs(DURING) do local root = rootOf(item[field]); if root then return root, 'during' end end
  for _, field in ipairs(AFTER) do local root = rootOf(item[field]); if root then return root, 'after' end end
  local prerequisite=catalogGates.quest(item)
  if prerequisite then return prerequisite,'after' end
end

-- ctx.done(item), ctx.available(item) -> bool; ctx.journal(path) -> journal state string.
function M.classify(item, ctx)
  if ctx.done(item) then return 'done' end
  if item.id=='c_secret_rooftop_wait' and soloEnding.pastChoice(ctx.fact,ctx.journal) then
    return 'closed','Выбран другой план штурма.'
  end
  local outcome=ctx.choiceOutcome and ctx.choiceOutcome(item)
  if outcome then
    if outcome=='unknown' then
      return 'unknown', i18n.f('В задании «%s».', titles[item.collectionQuest] or item.collectionQuest)
    end
    return outcome
  end
  local window = item.mapDuring or item.untilQuest
  if window then
    local state = ctx.journal(rootOf(window) or window, 'during')
    if state == 'succeeded' or state == 'failed' then
      return 'closed', item.closedHint or i18n.f('Было в задании «%s».', titles[rootOf(window) or window] or window)
    end
  end
  local required = requiredLifePath(item)
  if LIFE_PATH_REASONS[required] and ctx.lifePath and ctx.lifePath ~= required then
    return 'closed', LIFE_PATH_REASONS[required]
  end
  -- Lost: something it needed from another quest can no longer be had.
  local lost = ctx.lost and ctx.lost(item)
  if lost then return 'closed', lost end
  local sourceClosed=ctx.sourceClosed and ctx.sourceClosed(item)
  if sourceClosed then
    local market,why=review.market(item,ctx)
    if market then return market,why end
    return 'closed',sourceClosed
  end
  local special,reason=weaponBranches.routeStatus(item,ctx.fact,ctx.journal)
  if special then return special,reason end
  if ctx.available(item) then return 'available' end
  if LIFE_PATH_REASONS[required] and not ctx.lifePath then
    return 'unknown', LIFE_PATH_REASONS[required]
  end
  local blocked,why=review.blocked(item,ctx)
  if blocked then return blocked,why end
  if item.id=='c_secret_rooftop_wait' and ctx.journal('quests/meta/02_sickness','during')=='active' then
    return 'later','Дождись разговора с Джонни на крыше у Мисти.'
  end
  local market,reasonMarket=review.market(item,ctx)
  if market then return market,reasonMarket end
  if item.id=='r_55' then return 'conditions','Для каюты на «Эбунике» нужна ключ-карта Смэшера.' end
  if item.id=='c_judy_maxtac_clothes' and ctx.fact then
    local ok,friend=pcall(ctx.fact,'sq030_friendship')
    local known,lover=pcall(ctx.fact,'sq030_judy_lover')
    if ok and known and type(friend)=='number' and friend>0 and lover==0 then
      return 'closed','Вы с Джуди остались друзьями. Комплект появляется только при романе.'
    end
  end
  if item.reference and item.branchQuest and item.branchFact and ctx.branch then
    local state = ctx.branch(item)
    if state == 'missed' then return 'closed', item.closedHint end
    if state == 'complete' then return 'conditions', M.condition(item) end
    if state == 'unknown' then
      return 'conditions', i18n.f('В задании «%s».', titles[item.branchQuest] or item.branchQuest)
    end
  end
  if item.chainPrev and ctx.chainOpen and not ctx.chainOpen(item) then
    return 'later', i18n.f('Откроется после шага %d цепочки %s.', item.chainName=='FF:06:B5' and math.min(item.chainStep-1,3) or item.chainStep-1, item.chainName)
  end
  local path, mode = M.governing(item)
  if not path then return 'conditions', M.condition(item) end
  local quest = titles[path]
  local state = ctx.journal(path, mode)
  if item.untilObjective and ctx.objective then
    local guard=ctx.objective(item.untilObjective)
    if guard=='active' or guard=='succeeded' or guard=='failed' then
      if not item.objective then return 'conditions','Теперь к предмету ведёт цель задания.' end
      if ctx.verifiable and not ctx.verifiable(item) then return 'unknown',i18n.f('В задании «%s».',quest) end
      return 'closed',i18n.f('Было в задании «%s».',quest)
    end
  end
  local optionalState,optionalReason=catalogGates.optional(path,state,ctx.fact)
  if optionalState then return optionalState,optionalReason end
  -- Past the point of no return nothing in the base game moves until the finale is over; the game
  -- then returns the player to "Ноктюрн ор. 55 №1" with the open world intact.
  local baseGame = path:sub(1, 4) ~= 'ep1/'
  if ctx.pastNoReturn and baseGame and not weaponBranches.finale(item) and state ~= 'succeeded' and state ~= 'failed' then
    return 'later', 'После финала: игра вернёт тебя к «Ноктюрн ор. 55 №1», тогда это станет доступно.'
  end
  if mode == 'during' then
    -- A card that still waits for its native source (sourceAny: an event that comes after the quest,
    -- e.g. a message) is not closed by the quest ending: without proof of loss it stays 'later'.
    if state == 'succeeded' and item.sourceAny and ctx.sourcePending and ctx.sourcePending(item) then
      return 'conditions', item.laterReason or M.condition(item)
    end
    if state == 'succeeded' or state == 'failed' then
      -- Lack of proof is not a missed choice.
      if ctx.verifiable and not ctx.verifiable(item) then
        return 'unknown', i18n.f('В задании «%s».', quest)
      end
      return 'closed', item.closedHint or i18n.f('Было в задании «%s».', quest)
    end
    if state == 'active' then return 'later', item.laterReason end
    if weaponBranches.finale(item) then
      if item.id=='c_amnesty' then return 'later',i18n.f('Финал с Панам · «%s»',quest) end
      return 'later',i18n.f('Финал с Бестией · «%s»',quest)
    end
    return 'later', i18n.f('В задании «%s».', quest)
  end
  if state == 'succeeded' then
    -- The quest is over and the card never opened: either already done or its condition was missed.
    if ctx.verifiable and not ctx.verifiable(item) then return 'unknown', i18n.f('После задания «%s».', quest) end
    return 'conditions', M.condition(item)
  end
  if state=='failed' then return 'closed',i18n.f('Задание «%s» провалено.',quest) end
  return 'later', i18n.f('После задания «%s».', quest)
end

-- What a card still waits for, in words (never just "a condition").
function M.condition(item)
  if item.rewardRecord then return 'Нужна подарочная награда (My Rewards).' end
  return item.condition
end

-- Short name for a list row: the part before the first colon of the hint ("Mox: ..."),
-- otherwise the hint cut at a word boundary.
function M.name(item, hint)
  hint = hint or item.hint or ''
  local head = hint:match('^([^:]+):%s')
  if head and #head <= 60 then return head end
  if hint ~= '' then
    if #hint <= 90 then return hint end
    local cut = hint:sub(1, 90):match('^(.*)%s') or hint:sub(1, 90)
    return cut .. '...'
  end
  return i18n.f('Место #%s', tostring(item.id)) .. (item.landmark and (' — ' .. i18n.t(item.landmark)) or '')
end

return M

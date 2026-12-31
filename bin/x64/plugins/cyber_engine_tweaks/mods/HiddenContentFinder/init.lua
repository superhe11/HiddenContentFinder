local core = require('core')
local progressHistory = require('progress-history')
local historyOpen,historyPage=false,1
-- Session-only tab state: tasks skipped with "show other", and the category task list.
local skipped,listOpen,listPage={},false,1
-- Cards proven done by native evidence; refreshed by autoComplete every scan.
local doneByGame={}
local gems = require('content-sources').gems
local catalog = require('catalog')
local recipeKnown = require('recipe-known')
local baXingTargets = require('ba-xing-recipe-targets')
local craftingRoutes = require('crafting-routes')
for _, item in ipairs(craftingRoutes) do catalog[#catalog+1]=item end
for _,item in ipairs(require('iconic-pickups'))do catalog[#catalog+1]=item end
local weaponWindows = require('weapon-windows')
local weaponWindow = require('weapon-window')
for _, item in ipairs(weaponWindows) do catalog[#catalog + 1] = item end
local balatroRoutes = require('balatro-routes')
for _, item in ipairs(balatroRoutes) do catalog[#catalog+1]=item end
local ironcladRoutes = require('ironclad-routes')
for _, item in ipairs(ironcladRoutes) do catalog[#catalog+1]=item end
local skippyRoutes = require('skippy-routes')
for _, item in ipairs(skippyRoutes) do catalog[#catalog+1]=item end
local dogtownRoutes = require('dogtown-routes')
for _, item in ipairs(dogtownRoutes) do catalog[#catalog+1]=item end
local worldWeaponRoutes = require('world-weapon-routes')
for _, item in ipairs(worldWeaponRoutes) do catalog[#catalog+1]=item end
for _,item in ipairs(require('mini-story-hints'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('backlog-iconic-hints'))do catalog[#catalog+1]=item end
local ariadneRoutes = require('ariadne-routes')
for _, item in ipairs(ariadneRoutes) do catalog[#catalog+1]=item end
local clothingRoutes = require('clothing-routes')
for _, item in ipairs(clothingRoutes) do catalog[#catalog+1]=item end
local netrunnerRoutes = require('netrunner-routes')
for _, item in ipairs(netrunnerRoutes) do catalog[#catalog+1]=item end
local airdropRoutes = require('airdrop-routes')
for _, item in ipairs(airdropRoutes) do catalog[#catalog+1]=item end
local myRewardsRoutes = {}
for _,module in ipairs({'my-rewards-routes','my-rewards-clothing-routes'})do
  for _,item in ipairs(require(module))do myRewardsRoutes[#myRewardsRoutes+1]=item end
end
for _, item in ipairs(myRewardsRoutes) do catalog[#catalog+1]=item end
local clampdownRoutes = require('clampdown-routes')
for _, item in ipairs(clampdownRoutes) do catalog[#catalog+1]=item end
local vehicleRoutes = require('vehicle-routes')
for _, item in ipairs(vehicleRoutes) do catalog[#catalog+1]=item end
local traumaRoutes = require('trauma-routes')
for _, item in ipairs(traumaRoutes) do catalog[#catalog+1]=item end
local maxTacRoutes = require('maxtac-routes')
for _, item in ipairs(maxTacRoutes) do catalog[#catalog+1]=item end
local cityClothingRoutes = require('city-clothing-routes')
for _, item in ipairs(cityClothingRoutes) do catalog[#catalog+1]=item end
local nibblesRoutes = require('nibbles-routes')
for _, item in ipairs(nibblesRoutes) do catalog[#catalog+1]=item end
for _,item in ipairs(require('decryption-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('voodoo-entry-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('ambition-entry-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('zen-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('prophet-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('secret-ending-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('takemura-hidden-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('jackie-choice-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('brick-hidden-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('lizzy-reward-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('lizzy-preparation-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('lizzy-choice-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('tuned-arch-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('claire-choice-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('cynosure-routes'))do catalog[#catalog+1]=item end
for _,item in ipairs(require('chimera-routes'))do catalog[#catalog+1]=item end
local decryptionSource = require('decryption-source')
local decryptionReading = require('decryption-reading')
local heistClothingRoutes = require('heist-clothing-routes')
for _, item in ipairs(heistClothingRoutes) do catalog[#catalog+1]=item end
local tarotRewardRoutes = require('tarot-reward-routes')
for _, item in ipairs(tarotRewardRoutes) do catalog[#catalog+1]=item end
local fastTravelAnchors = require('fast-travel-anchors')
local journalReading = require('journal-reading')
local questNavigation = require('quest-navigation')
local readingLabels = require('reading-labels')
local wardrobeOwnership = require('wardrobe-ownership')
local clothingItems = require('clothing-items')
local collectionTargets = require('collection-targets')
local sourceRules = require('source-rules')
local playerBuildSource = require('player-build-source')
local rewardEntitlement = require('reward-entitlement')
local ownershipEvents = require('ownership-events')
local eligibility = require('eligibility')
local petEligibility = require('pet-eligibility')
local weaponAssess = require('weapon-assess')
local vendorCheck = require('vendor-static-check')
local proximity = require('proximity')
local shardLinks = require('content-sources').links
-- Generated reading links for gems on an unmarked micro-story trigger (gem-story-scope.json).
for id, link in pairs(require('content-sources').scope.links) do
  if shardLinks[id] == nil then shardLinks[id] = link end
end
local gemHints = require('content-sources').scope.hints
local referenceGems = require('content-sources').sources
require('ff06-route').apply(catalog,referenceGems)
for _, item in ipairs(referenceGems) do
  if item.id==55 and item.item=='Items.Legendary_Zhuo_Eight_Star' then
    item.recipeTargets, item.itemAliases = baXingTargets, baXingTargets
  end
end
local referenceHints = require('content-sources').hints
local referenceVehicleFlow = require('content-sources').vehicles
for _, item in ipairs(referenceGems) do
  local label = referenceHints[item.id]
  if label and (not label.itemId or label.itemId==item.item) then
    if label.hint then item.hint, item.kind, item.priority = label.hint, label.kind, 5000+item.id end
    item.batchGroup = label.batchGroup
    item.hiddenDuring = label.hiddenDuring
    item.doneFact = label.doneFact
    item.hintFact, item.repeatHint = label.hintFact, label.repeatHint
    item.branchQuest, item.branchFact = label.branchQuest, label.branchFact
    item.choiceHint, item.closedHint = label.choiceHint, label.closedHint
  end
  local flow=referenceVehicleFlow[item.id]
  if flow and item.vehicle==flow.vehicle then
    item.navigationQuest=flow.navigationQuest
    item.completeLabel='Забрано'
    item.hint=flow.label..': '..item.hint
    if flow.nativePre then item.pre=flow.nativePre end
  end
end
local rewardCautions = require('content-sources').cautions
for _, item in ipairs(referenceGems) do
  if rewardCautions[item.id] then item.rewardUncertain,item.sourceUncertain = true,true end
end
local referenceEligibility = require('reference-eligibility')
local matchLocations = require('match-locations')
local waitDays = require('wait-days')
local travelRu = require('travel-ru')
local mapNavigation = require('map-navigation')
local mapLabels = require('map-labels')
local iconicOwnership = require('iconic-ownership')
local iconicCursor, iconicTimer = 1, .12
local allItems = {}
for index, item in ipairs(catalog) do
  item.priority = index
  item.id = 'c_' .. item.id
  allItems[#allItems + 1] = item
end
local linkedGems = {}
local catalogReferenceLinks = require('content-sources').aliases
local curatedReferences, claimedReferences = {}, {}
for _, item in ipairs(catalog) do
  local sourceId = catalogReferenceLinks[item.id:sub(3)]
  if sourceId then
    for _, source in ipairs(referenceGems) do
      if source.id == sourceId and source.item == item.itemId then
        item.reference = true
        item.rewardUncertain = source.rewardUncertain
        item.sourceUncertain = source.sourceUncertain
        item.x, item.y, item.z = source.x, source.y, source.z
        item.pre, item.postFact, item.postUnknown = source.pre, source.postFact, source.postUnknown
        item.item, item.journal, item.vehicle, item.containerHash = source.item, source.journal, source.vehicle, source.containerHash
        item.landmark = source.landmark
        curatedReferences[#curatedReferences + 1] = item
        claimedReferences[source] = true
        break
      end
    end
  end
end
local locationClaims = require('curated-location-claims').apply(catalog, referenceGems)
for source in pairs(locationClaims) do claimedReferences[source] = true end
local matches = matchLocations.unique(gems, referenceGems, 2)
local linkedReferences = {}
for source in pairs(claimedReferences) do linkedReferences[source] = true end
for _, item in ipairs(gems) do
  if item.landmark then
    local name, suffix = item.landmark:match('^(.-)( — .*)$')
    if name and travelRu[name] then item.landmark = travelRu[name] .. suffix end
    if travelRu[item.landmark] then item.landmark = travelRu[item.landmark] end
  end
  local link = shardLinks[item.id]
  if link then
    item.itemId, item.journalShard, item.z = link.itemId, link.journalShard, link.z
  end
  -- Generated stash hints: the loot container of an unmarked micro-story (gem-story-scope.json).
  local stash = gemHints[item.id]
  if stash then
    item.hint = (item.landmark and (item.landmark .. ': ') or '') .. stash.hint
    item.kind, item.z, item.containerHash = stash.kind, stash.z, stash.containerHash
  end
  local matched = matches[item]
  if matched and not claimedReferences[matched] then
    linkedReferences[matched] = true
    item.reference = true
    item.rewardUncertain = matched.rewardUncertain
    item.sourceUncertain = matched.sourceUncertain
    item.pre, item.postFact, item.postUnknown = matched.pre, matched.postFact, matched.postUnknown
    item.doneFact = item.doneFact or matched.doneFact
    item.item, item.journal, item.z = matched.item, matched.journal, matched.z
    item.vehicle = matched.vehicle
    item.navigationQuest = matched.navigationQuest
    if matched.hint then item.hint,item.kind=matched.hint,matched.kind end
    if matched.navigationQuest then item.completeLabel=matched.completeLabel;item.hint=matched.hint end
    item.containerHash = matched.containerHash
    linkedGems[#linkedGems + 1] = item
  end
  allItems[#allItems + 1] = item
end
local extraGems = {}
for _, item in ipairs(curatedReferences) do extraGems[#extraGems + 1] = item end
for _, item in ipairs(linkedGems) do extraGems[#extraGems + 1] = item end
for _, item in ipairs(referenceGems) do
  if not linkedReferences[item] then
    item.id = 'r_' .. tostring(item.id)
    item.reference = true
    item.area = 'Найт-Сити'
    extraGems[#extraGems + 1] = item
    allItems[#allItems + 1] = item
  end
end
require('iconic-source-aliases').apply(allItems)
iconicOwnership.attachTiers(allItems)
local cardNeeds = require('card-needs').apply(allItems)
require('weapon-disclosure-rules').apply(allItems)
require('weapon-branches').apply(allItems)
pcall(function() math.randomseed(os.time()) end)
local categories = require('categories')
local exactPoints = require('exact-points')
local missableAlert = require('missable-alert')
-- Session only: quests already announced on screen, and the list shown in the overlay banner.
local warnedQuests, activeWarnings = {}, {}
-- Confirmed discoveries by category.
local progressByCategory = {}
local ui = require('ui-style')
local i18n = require('i18n')
local T = i18n.t
local catalogStatus = require('catalog-status')
local choiceOutcomes = require('choice-outcomes')
-- Session cache: where every card stands in this save (status + reason), refreshed by the scan.
local catalogCache, catalogPages = {}, {}
-- Exact points (generate-exact-points.py): a card that pointed at a fast-travel terminal or an
-- approximate community position gets the named world node; the "approximate" note goes away.
local entranceRequirements = {
  r_32 = 'Требуется 20 техники.',
  ['33'] = 'Требуется 15 техники.',
  r_116 = 'Требуется 15 силы.',
  r_136 = 'Требуется 20 силы.',
  r_128 = 'Требуется 15 техники.',
  ['110'] = 'Требуется 15 силы.',
  r_167 = 'Требуется 20 силы.',
  r_180 = 'Требуется 10 техники.',
  r_229 = 'Требуется 20 силы.',
}
for _, item in ipairs(allItems) do
  if item.id=='r_33' and item.item=='Items.Preset_Omaha_Suzie' then item.ownedFact='omaha_suzie_owned' end
  local exact = exactPoints[tostring(item.id)]
  if exact then
    item.x, item.y, item.z = exact.x, exact.y, exact.z
    item.anchorRecord = nil
    item.condition = exact.condition or nil
    -- A hidden-gem point on an unmarked scene's own loot: search that exact container.
    if exact.gemHint then
      item.hint = (item.landmark and (item.landmark .. ': ') or '') .. exact.gemHint
      item.kind, item.containerHash = exact.kind, exact.containerHash
    end
  end
  item.condition = entranceRequirements[tostring(item.id)] or item.condition
  if item.id == 96 then item.hint = referenceHints[26].hint end
  if item.id == 93 then
    item.hint, item.doneFact = referenceHints[23].hint, referenceHints[23].doneFact
  end
  if item.id == 'c_city_clothes_techie_cap' then item.doneFact = 'ma_bls_ina_se1_30_finished' end
  if item.id == 120 then item.doneFact = 'ma_wbr_hil_103_finished' end
  if item.id == 'c_mox_need' then item.untilQuest = item.collectionQuest end
  if item.id=='c_airdrop_barghest_series' then
    item.hint='В Пёсьем городе ищи красный дым на месте сброса. Открой груз и забери оставшиеся предметы БАРГЕСТ. Место каждого сброса меняется.'
  end
  if item.id == 'c_carmen' then
    item.requiredFacts, item.after = nil, nil
    item.requiredFact = 'ep1_side_content'
    local shop=require('source-guide').shop()
    item.x,item.y,item.z=shop.x,shop.y,shop.z
    item.hint = 'Купи Carmen у Герольда на чёрном рынке стадиона.'
  end
  if item.id == 'c_city_clothes_techie_pants' then
    item.hint = 'У смотровой площадки дамбы обыщи тело возле двух полицейских машин: там двухслойные штаны техника. Во время «Кровь и кость» сначала заверши бой в Ранчо-Коронадо, уйди из зоны и вернись.'
    item.hiddenDuring = {started='mq061_start', finished='mq061_07_rancho_done'}
  end
end
allItems=require('hidden-scope').filter(allItems)
local categoryPools = categories.build(allItems)
local itemsById = {}
for _, item in ipairs(allItems) do itemsById[item.id] = item end
local ownershipIndex=ownershipEvents.build(allItems)
local recipeProbe=recipeKnown
recipeKnown=require('recipe-cache').new(allItems,function(id,book)return recipeProbe.any({id},book)end)
-- Offset quarter-second polls so they do not all hit the same frame.
local recipeTimer=.04
local directReadings,readingCache,readingCursor,readingTimer={},{},1,.08
for _,item in ipairs(allItems)do if item.journalShard and not item.reference then directReadings[#directReadings+1]=item end end
local repeatLocationItems = {}
local anchorItems,anchorTimer={},2
for _, item in ipairs(allItems) do
  if item.anchorRecord then anchorItems[#anchorItems+1]=item end
  if item.repeatLocation and item.hintFact then
    repeatLocationItems[#repeatLocationItems+1]={item=item,initial={x=item.x,y=item.y,z=item.z}}
  end
end
local requiredMessages = {}
for _, item in ipairs(allItems) do
  if item.requiredMessage then requiredMessages[item.requiredMessage]=true end
  for _, path in ipairs(item.requiredAnyMessages or {}) do requiredMessages[path]=true end
  if item.untilMessage then requiredMessages[item.untilMessage]=true end
  for _, path in ipairs(item.completionMessages or {}) do requiredMessages[path]=true end
end
local messageStates, messageTimer = {}, .20
local rewardStates,rewardTimer={},2
local activeOpportunities={}
local function activeOpportunity(item)return activeOpportunities[item.id]==true end
local overlayOpen = false
local pins = {}
local attemptedPins = {}
local hadPlayer = false
local statusText = ''
-- A confirmation line disappears on its own after a few seconds; errors stay until resolved.
local shownStatus, statusAge = '', 0
local errorText = ''
local prefix = 'hc_finder_v1_gem_'
local seenPrefix = 'hc_finder_v1_seen_'
local readPrefix = 'hc_finder_v1_read_'
local nearbyPrefix = 'hc_finder_v1_near_'
local scanTimer = 5
local updateRuntime = {states={}, backgroundScan = require('background-scan').new(nil, .001, 64)}
local nearbyTimers = {}
local referenceStates, referenceIndex, referenceTimer = {}, 1, .16
local selectedReferences = {}
local pinIndex, pinTimer = 1, 0
local containerIds = {}
-- Every playable card with an exact container entity (imported sources and generated stash gems).
for _, item in ipairs(allItems) do
  if type(item.containerHash) == 'string' and item.containerHash:match('^%d+$') then
    local compile = loadstring or load
    local fn = compile('return ' .. item.containerHash .. 'ULL')
    if fn then
      local ok, hash = pcall(fn)
      if ok then containerIds[#containerIds + 1] = {hash = hash, item = item} end
    end
  end
end
local function fact(id) return prefix .. tostring(id) end
-- Resolve CET modules once, outside per-card and per-frame work.
local modules = {
  activityProgress = require('activity-progress'),
  cardNeeds = require('card-needs'),
  conditionReview = require('condition-review'),
  ff06Route = require('ff06-route'),
  ironcladFlow = require('ironclad-flow'),
  ironcladProgress = require('ironclad-progress'),
  questTitles = require('quest-titles'),
  rollercoasterProgress = require('rollercoaster-progress'),
  soloEnding = require('solo-ending'),
  sourceGuide = require('source-guide'),
  sourceWindows = require('source-windows'),
  weaponBranches = require('weapon-branches'),
}
function updateRuntime.quests()
  local frame=updateRuntime.frame
  if not frame then return Game.GetQuestsSystem() end
  if not frame.quests then frame.quests=Game.GetQuestsSystem() end
  return frame.quests
end
function updateRuntime.journal()
  local frame=updateRuntime.frame
  if not frame then return Game.GetJournalManager() end
  if not frame.journal then frame.journal=Game.GetJournalManager() end
  return frame.journal
end
function updateRuntime.transactions()
  local frame=updateRuntime.frame
  if not frame then return Game.GetTransactionSystem() end
  if not frame.transactions then frame.transactions=Game.GetTransactionSystem() end
  return frame.transactions
end
local function getState(id)
  local ok, value = pcall(function() return updateRuntime.quests():GetFactStr(fact(id)) end)
  if not ok or value == nil then return nil end
  -- Old click-only answers (2/5) are not evidence. Keep the saved facts untouched.
  local state=tonumber(value)
  if state==2 or state==5 then return 0 end
  return state
end
-- Our selection facts are written through setState and refreshed by each full scan.
-- Live checks still validate selected cards and newly loaded saves.
function updateRuntime.selection(id)
  if updateRuntime.states[id]==0 then return 0 end
  return getState(id)
end
local function setState(id, value)
  local ok, saved = pcall(function()
    local quests=updateRuntime.quests()
    quests:SetFactStr(fact(id),value)
    return quests:GetFactStr(fact(id))==value
  end)
  ok=ok and saved
  if not ok then errorText = 'Не удалось сохранить отметку.' end
  if ok then
    if value==0 and updateRuntime.states[id]~=1 then scanTimer=5 end
    updateRuntime.states[id]=value
    if updateRuntime.pendingStates then updateRuntime.pendingStates[id]=value end
    local item=itemsById[id]
    if value==1 and item and item.reference then selectedReferences[id]=item
    else selectedReferences[id]=nil end
  end
  return ok
end
-- CET uses LuaJIT. The stash literal must remain uint64, not an imprecise Lua number.
-- Compile it once: this lookup runs for many cards on every drawn frame.
local stashHash
do
  local compile = loadstring or load
  local makeHash = compile and compile('return 16570246047455160070ULL')
  if makeHash then
    local ok, hash = pcall(makeHash)
    if ok then stashHash = hash end
  end
end
-- Positive match in inventory or accessible stash suppresses only unrevealed items.
-- An absent or unavailable item remains unknown; this does not prove it was missed.
local function hasSingleItem(item)
  if not item.itemId then return false end
  local ok, found = pcall(function()
    local frame=updateRuntime.frame
    local player=frame and frame.player or Game.GetPlayer()
    local isV=frame and frame.isV
    if isV==nil then
      isV=iconicOwnership.isV(player)
      if frame then frame.isV=isV end
    end
    if not isV then return nil end
    local record = TweakDBID.new(item.itemId)
    local itemId = ItemID.CreateQuery(record)
    local ts = updateRuntime.transactions()
    if frame and iconicOwnership.key(item.itemId) and iconicOwnership.inHand(frame,ts,player,record) then return true end
    local function quantity(owner)
      local n=ts:GetItemQuantity(owner,itemId)
      if type(n)=='number' and n>=0 and n%1==0 then return n end
    end
    local carried=quantity(player)
    if carried and carried>0 then return true end
    if not stashHash then return nil end
    -- A missing stash can become available when the next frame streams in.
    local stash=frame and frame.stash
    if stash==nil then
      stash=Game.FindEntityByID(EntityID.new({hash = stashHash}))
      if frame then frame.stash=stash or false end
    end
    if not stash then return nil end
    local stored=quantity(stash)
    if stored and stored>0 then return true end
    if carried==0 and stored==0 then return false end
  end)
  return ok and found == true, ok and found == false
end
local function isCarried(item)
  if hasSingleItem(item) then return true end
  for _, id in ipairs(item.itemAliases or {}) do
    if hasSingleItem({itemId = id}) then return true end
  end
  return false
end
local function vehicleUnlocked(record)
  if not record then return false end
  local ok,unlocked=pcall(function()return Game.GetVehicleSystem():IsVehiclePlayerUnlocked(TweakDBID.new(record))end)
  return ok and unlocked==true
end
local function isCollected(item)
  if item.recipePickupTargets and recipeKnown.any(item.recipePickupTargets)==true then return true end
  if isCarried(item) then return true end
  local eligible=item.wardrobe
  if eligible==nil then eligible=clothingItems[item.itemId] end
  if eligible~=true then return false end
  return wardrobeOwnership.has({itemId=item.itemId,itemAliases=item.itemAliases,wardrobe=true},Game)
end
local function readingPath(item)return item.journalShard or (item.reference and item.journal)end
local function observationKey(item)
  if readingPath(item) then return readPrefix..tostring(item.id) end
  return iconicOwnership.cardKey(item)
end
-- Reading has its own keys: old acquisition observations cannot prove a text was opened.
-- Remember positive ownership, reading or native task confirmation per save.
-- This is not proof that the source location was visited.
local function wasObserved(item)
  if collectionTargets.priorObserved(item,function(key)return updateRuntime.quests():GetFactStr(key)end) then return true end
  if item.collectionTargets then
    return collectionTargets.complete(item,function(key)return updateRuntime.quests():GetFactStr(key)end)
  end
  if not readingPath(item) and iconicOwnership.observed(item, function(key) return updateRuntime.quests():GetFactStr(key) end) then return true end
  if not item.itemId and not readingPath(item) and not item.completionMessages and not item.vehicle and not item.containerHash then return false end
  local ok, state = pcall(function() return updateRuntime.quests():GetFactStr(observationKey(item)) end)
  return ok and state == 1
end
-- Query only catalogued journal paths. Any failed read remains unknown.
updateRuntime.journalNames={'Inactive','Active','Succeeded','Failed'}
updateRuntime.journalEnums={}
local function readJournal(path, className)
  if not path then return 'unknown' end
  local cache = updateRuntime.journalCache
  local key = (className or 'gameJournalQuest') .. ':' .. path
  if cache and cache[key] then return cache[key] end
  local ok, state = pcall(function()
    local manager = updateRuntime.journal()
    if not manager then return 'unknown' end
    local entry = manager:GetEntryByString(path, className or 'gameJournalQuest')
    if not entry then return 'unknown' end
    local current = manager:GetEntryState(entry)
    for _, name in ipairs(updateRuntime.journalNames) do
      local values=updateRuntime.journalEnums
      if not values[name] then values[name]=Enum.new('gameJournalEntryState',name) end
      if current == values[name] then return string.lower(name) end
    end
    return 'unknown'
  end)
  local result = ok and state or 'unknown'
  if cache then cache[key] = result end
  return result
end
local function readGameFact(name)
  local cache = updateRuntime.factCache
  if cache and cache[name] ~= nil then return cache[name] end
  local value = updateRuntime.quests():GetFactStr(name)
  if cache and name and type(value)=='number' then cache[name]=value end
  return value
end
-- Story progress for gates ("after quest X"): some umbrella quest roots (q101 "Вечный сон") stay
-- Active in the journal after they end, so the game's own "<quest>_done" fact also counts as over.
-- Never used for windows inside a quest (a done fact may precede the journal's own success).
local function readStory(path)
  local state = readJournal(path)
  if state ~= 'failed' and type(path) == 'string' then
    local id = path:match('/(%a+%d+)_[^/]*$')
    if id then
      local okFact, done = pcall(function() return readGameFact(id .. '_done') end)
      if okFact and type(done)=='number' and done > 0 then return 'succeeded' end
    end
  end
  return state
end
local function refreshReading(item)
  local path=readingPath(item)
  if path then
    local info=journalReading.probe(Game,path)
    if info.available==nil and readingCache[path] then info.available=readingCache[path].available end
    readingCache[path]=info
  end
end
local function readingAvailable(item)
  local info=readingCache[readingPath(item)]
  return info and info.available==true or false
end
local function readingBatchGroup(item)
  if item.batchGroup then return 'source:'..item.batchGroup end
  if readingAvailable(item) then return readingPath(item) end
end
-- A read shard is positive evidence only; missing or inaccessible state is unknown.
local function wasShardRead(item)
  local path=readingPath(item)
  if decryptionReading.protects(path) then return decryptionReading.observed(Game,path) end
  local info=readingCache[path]
  return info and info.visited==true or false
end
local function refreshDirectReadings()
  local checked,count={},0
  local function update(item)
    checked[item.id]=true
    if not wasObserved(item) then
      refreshReading(item)
      if wasShardRead(item) then pcall(function()updateRuntime.quests():SetFactStr(observationKey(item),1)end) end
    end
  end
  for _,item in ipairs(directReadings)do
    if updateRuntime.selection(item.id)==1 and not wasObserved(item) then update(item);count=count+1;if count>=4 then break end end
  end
  for _=1,math.min(4,#directReadings)do
    local item=directReadings[readingCursor]
    readingCursor=readingCursor%#directReadings+1
    if not checked[item.id] then update(item) end
  end
end
local function completionMessageReached(item)
  for _, path in ipairs(item.completionMessages or {}) do
    local state=messageStates[path]
    if state=='active' or state=='succeeded' then return true end
  end
  return false
end
local function observeItems(add, each)
  each(containerIds, function(entry)
    pcall(function()
      local container = Game.FindEntityByID(EntityID.new({hash=entry.hash}))
      if container and container:IsEmpty() == true then
        updateRuntime.quests():SetFactStr(seenPrefix .. tostring(entry.item.id), 1)
      end
    end)
  end)
  each(allItems, function(item)
    if item.collectionTargets then
      collectionTargets.observe(item,
        function(key)return updateRuntime.quests():GetFactStr(key)end,
        function(key,value)updateRuntime.quests():SetFactStr(key,value)end,
        function(target)
          return iconicOwnership.observed(target,function(key)return updateRuntime.quests():GetFactStr(key)end) or isCollected(target)
        end)
    end
    if (item.itemId or item.journalShard or item.completionMessages or item.vehicle) and not wasObserved(item)
      and (wasShardRead(item) or (not readingPath(item) and (isCollected(item) or vehicleUnlocked(item.vehicle) or completionMessageReached(item)))) then
      pcall(function() updateRuntime.quests():SetFactStr(observationKey(item), 1) end)
    end
  end)
end
local function assessReference(item)
  local seenKey = observationKey(item)
  local ok, seen = pcall(function() return updateRuntime.quests():GetFactStr(seenKey) end)
  if ok and seen == 1 then
    referenceStates[item.id] = 'complete'
  else
    refreshReading(item)
    local state = referenceEligibility.assess(item, readGameFact,
      function(id)
        return iconicOwnership.observed({itemId=id}, readGameFact) or isCollected({itemId = id})
      end,
      function(path) return wasShardRead({journalShard = path}) end,
      function(stat) return Game.GetStatsSystem():GetStatValue((updateRuntime.frame and updateRuntime.frame.player or Game.GetPlayer()):GetEntityID(), Enum.new('gamedataStatType',stat)) end,
      function(id, days)
        return waitDays.ready(id, days,
          function() return GameTime.Days(Game.GetTimeSystem():GetGameTime()) end,
          function(key) return updateRuntime.quests():GetFactStr(key) end,
          function(key, value) updateRuntime.quests():SetFactStr(key, value) end)
      end,
      vehicleUnlocked,
      function(targets) return recipeKnown.any(targets) end,
      function(path)return readingCache[path] and readingCache[path].available==true or false end)
    referenceStates[item.id] = state
    if state == 'complete' then
      pcall(function() updateRuntime.quests():SetFactStr(seenKey, 1) end)
    end
  end
end
local function scanReference()
  if #extraGems == 0 then return end
  local checked, count = {}, 0
  -- User-selected points should not wait for a complete catalog sweep.
  for id, item in pairs(selectedReferences) do
    if getState(id)==1 then
      assessReference(item)
      checked[id] = true
      count = count+1
      if count>=4 then break end
    else selectedReferences[id]=nil end
  end
  for _ = 1, math.min(10, #extraGems) do
    local item = extraGems[referenceIndex]
    referenceIndex = referenceIndex % #extraGems + 1
    if updateRuntime.selection(item.id)==1 then selectedReferences[item.id]=item end
    if not checked[item.id] then assessReference(item) end
  end
end
local function nearbyState(id)
  local ok, value = pcall(function() return updateRuntime.quests():GetFactStr(nearbyPrefix .. tostring(id)) end)
  if not ok or value == nil then return nil end
  return tonumber(value)
end
local function markNearby(id, value)
  return pcall(function() updateRuntime.quests():SetFactStr(nearbyPrefix .. tostring(id), value) end)
end
local function rideFinished(item)
  if item.id ~= 'c_rollercoaster_ride' and item.id ~= 'c_rollercoaster_quest' then return false end
  -- mq006_02_finale.scene node 165 succeeds after the trip, before exit.
  return modules.rollercoasterProgress.complete(Game)
    or readJournal('quests/minor_quest/mq006_rollercoaster/mq006_rollercoaster/06_enjoy_the_ride',
                   'gameJournalQuestObjective')=='succeeded'
end
local function branchStatus(item)
  local ok, value = pcall(readGameFact, item.branchFact)
  if not ok or type(value) ~= 'number' then return 'unknown' end
  if value > 0 then return 'complete' end
  local quest = readJournal(item.branchQuest)
  if quest == 'active' then return 'available' end
  if quest == 'succeeded' or (item.reference and quest == 'failed') then return 'missed' end
  return 'unknown'
end
local function petState(item)
  if item.pet == 'iguana' then
    return petEligibility.iguana(readGameFact, function() return isCarried({itemId='Items.q005_iguana_egg'}) end)
  end
  return 'unknown'
end
local function currentHint(item)
  if item.id=='c_mox' then
    local ok,lover=pcall(readGameFact,'sq030_judy_lover')
    if not ok or type(lover)~='number' or lover%1~=0 or lover<1 then return item.hint end
    local known,gift=pcall(readGameFact,'sq030_v_gift')
    if known and type(gift)=='number' and gift%1==0 and gift>=1 then
      return 'Мох: вы с Джуди пара. Забери дробовик в её квартире.'
    end
    return 'Мох: вы с Джуди пара. Проверь её квартиру; если дробовика ещё нет, дождись сообщения Джуди о подарке.'
  end
  if item.buildSource then return playerBuildSource.hint(Game,item) end
  local path=readingPath(item)
  if readingAvailable(item) then
    local label=readingLabels[path]
    return label and i18n.f('В разделе «Журнал» → «Чипы» прочитай «%s».', label) or 'Прочитай найденную запись в разделе «Журнал» → «Чипы».'
  end
  if item.choiceHint then
    local state = branchStatus(item)
    if state == 'available' then return item.choiceHint end
    if state == 'missed' then return item.closedHint end
  end
  if item.id == 'r_280' then
    return 'Гараж Формана у стадиона. Код двери — 3709. Внутри прочитай датапад.'
  end
  if item.collectionQuest and item.closedHint then
    local state=readJournal(item.collectionQuest)
    if state=='succeeded' or state=='failed' then return item.closedHint end
  end
  if item.hintFact and item.repeatHint then
    local ok,value=pcall(readGameFact,item.hintFact)
    if ok and type(value)=='number' and value>=1 then return item.repeatHint end
  end
  if item.pet and item.waitingHint and petState(item)=='waiting' then return item.waitingHint end
  if not item.hint and path and readingLabels[path] then return i18n.f('В отмеченном месте найди и прочитай «%s».', readingLabels[path]) end
  return item.hint or i18n.f('Осмотри место: %s', item.landmark or item.area or tostring(item.id))
end
-- Some quests carry two objective trees (an older and a 2.x one, e.g. mq029): a card may name the
-- older tree's objective as objectiveAlt. The variant that is active is the one that counts.
local function objectiveVariant(item)
  if not item.objectiveAlt then return item end
  local primary=questNavigation.objectiveState(Game,item)
  if primary=='active' then return item end
  local alt=setmetatable({objective=item.objectiveAlt},{__index=item})
  if questNavigation.objectiveState(Game,alt)=='active' then return alt end
  return item
end
local function objectiveState(item)
  item=objectiveVariant(item)
  local state=questNavigation.objectiveState(Game,item)
  if state~='active' then return state end
  if item.objectiveFact then
    local ok, value = pcall(readGameFact, item.objectiveFact)
    if not ok or type(value)~='number' or value%1~=0 then return 'unknown' end
    if value<1 then return 'inactive' end
  end
  return 'active'
end
local function objectiveAvailable(item)return objectiveState(item)=='active' end
-- A step of a running quest that the game has not reached yet (its objective, and the other tree's
-- objective if any, still Inactive). The missable warning covers it from the quest's start, so the
-- player knows before the moment comes.
local function stepAhead(item)
  if not item.objective then return false end
  local quest = questNavigation.pathFor(item)
  if not quest or readJournal(quest) ~= 'active' then return false end
  if readJournal(item.objective, 'gameJournalQuestObjective') ~= 'inactive' then return false end
  return not item.objectiveAlt or readJournal(item.objectiveAlt, 'gameJournalQuestObjective') == 'inactive'
end
local function refreshMessages()
  for path in pairs(requiredMessages) do
    -- A succeeded phone entry is final for this save. Active entries can still fail.
    if messageStates[path]~='succeeded' then messageStates[path]=readJournal(path,'gameJournalPhoneMessage') end
  end
end
local function messageReached(path)
  local state=messageStates[path]
  return state=='active' or state=='succeeded'
end
local function factRequirementState(name, minimum, exact)
  local ok,value=pcall(readGameFact,name)
  if not ok or type(value)~='number' or value%1~=0 then return 'unknown' end
  if exact~=nil then return value==exact and 'available' or 'unavailable' end
  return value>=(minimum or 1) and 'available' or 'unavailable'
end
local function prerequisiteState(item)
  if modules.weaponBranches.routeStatus(item,readGameFact,readJournal) then return 'unavailable' end
  if item.routeReward and doneByGame[item.routeReward] then return 'unavailable' end
  if modules.weaponBranches.closed(item,readGameFact,readJournal,function(target)
    if target.id then return doneByGame[target.id] or wasObserved(target) end
    return isCarried(target)
  end) then return 'unavailable' end
  if modules.ironcladProgress.closed(item,readGameFact,function(path)return readJournal(path,'gameJournalPhoneMessage')end) then return 'unavailable' end
  if item.hiddenDuring then
    local started = factRequirementState(item.hiddenDuring.started)
    local finished = factRequirementState(item.hiddenDuring.finished)
    if started == 'available' and finished ~= 'available' then return 'unavailable' end
  end
  if item.chainPrev then
    local prev = itemsById[item.chainPrev]
    if prev and not doneByGame[prev.id] then return 'unavailable' end
  end
  if item.miniStoryEntryHint then
    local standalone=factRequirementState('ep1_standalone')
    if standalone=='unknown' then return 'unknown' end
    if standalone=='available' then
      local intro=factRequirementState('q301_00_done')
      if intro~='available' then return intro end
    end
  end
  if item.untilObjective and not item.objective then
    local state=questNavigation.disclosureState(Game,item)
    if state~='hidden' then return state=='disclosed' and 'unavailable' or 'unknown' end
  end
  if item.buildSource then
    local stage=objectiveState(item)
    if stage~='active' then return stage=='inactive' and 'unavailable' or 'unknown' end
    local state=playerBuildSource.probe(Game,item.buildSource).state
    if state~='available' then return state end
  end
  if item.untilQuest then
    local state=readJournal(item.untilQuest)
    if state=='succeeded' or state=='failed' then return 'unavailable' end
    if state~='inactive' and state~='active' then return 'unknown' end
  end
  if item.craftTargets then
    local known=recipeKnown.any(item.craftTargets)
    if known~=true then return known==false and 'unavailable' or 'unknown' end
  end
  if item.requiredItemId and not isCarried({itemId=item.requiredItemId}) then return 'unknown' end
  if item.decryptionItemId then return decryptionSource.probe(Game,item) end
  if item.rewardRecord then
    local state=rewardStates[item.rewardRecord]
    if state~='available' then return state or 'unknown' end
  end
  if item.sourceAny then
    local state=sourceRules.any(item.sourceAny,readGameFact,function(stat)
      local player=(updateRuntime.frame and updateRuntime.frame.player or Game.GetPlayer())
      return Game.GetStatsSystem():GetStatValue(player:GetEntityID(),Enum.new('gamedataStatType',stat))
    end)
    if state~='available' then return state end
  end
  if item.collectionQuest then
    local state=readJournal(item.collectionQuest)
    if state=='unknown' then return 'unknown' end
    if state=='inactive' then return 'unavailable' end
  end
  if item.untilMessage then
    local state=messageStates[item.untilMessage]
    if messageReached(item.untilMessage) then return 'unavailable' end
    if state~='inactive' then return 'unknown' end
  end
  local previousConfirmed=item.followPrev and (doneByGame[item.followPrev]
    or readGameFact(seenPrefix..item.followPrev)==1)
  if item.requiredMessage and not previousConfirmed then
    local state=messageStates[item.requiredMessage]
    if not state or state=='unknown' then return 'unknown' end
    if state~='active' and state~='succeeded' then return 'unavailable' end
  end
  if item.id=='c_ironclad_reward_1' then
    return modules.ironcladProgress.factory(readGameFact,readJournal,readJournal)
  end
  if item.requiredAnyMessages then
    local reached,unknown=false,false
    for _,path in ipairs(item.requiredAnyMessages) do
      if messageReached(path) then reached=true end
      if not messageStates[path] or messageStates[path]=='unknown' then unknown=true end
    end
    if not reached then return unknown and 'unknown' or 'unavailable' end
  end
  for _,rule in ipairs(item.requiredFacts or {}) do
    local state=factRequirementState(rule.name,rule.minimum,rule.value)
    if state~='available' then return state end
  end
  if not item.requiredFact then return 'available' end
  return factRequirementState(item.requiredFact,item.requiredFactMinimum,item.requiredFactValue)
end
-- The item a card needs from another quest can no longer be had: that quest is over and the item is
-- neither carried nor in the stash. Such a card is lost (listed as closed), never offered.
local function needLost(item)
  local need = cardNeeds[tostring(item.id)]
  if not need or isCarried({ itemId = need.itemId }) then return false end
  local state = readJournal(need.quest)
  return state == 'succeeded' or state == 'failed'
end
local function alreadyFound(item)
  activeOpportunities[item.id]=nil
  if item.id=='c_secret_rooftop_wait' and (doneByGame[item.id] or modules.soloEnding.pastChoice(readGameFact,readJournal)) then return true end
  if needLost(item) then return true end
  if readingAvailable(item) then return wasObserved(item) or wasShardRead(item) end
  if prerequisiteState(item)~='available' then return true end
  if item.pet then local state=petState(item); return state~='place' and state~='waiting' end
  if item.reference then
    if item.choiceHint and branchStatus(item) == 'available' then
      activeOpportunities[item.id] = true
      return false
    end
    return referenceStates[item.id] ~= 'available_completion_unknown' and referenceStates[item.id]~='available_reading'
  end
  if item.objective then
    if item.itemId and (wasObserved(item) or isCollected(item)) then return true end
    local state=objectiveState(item)
    activeOpportunities[item.id]=state=='active'
    -- The current target is not dropped on a failed read ("unknown"); only a definite answer does.
    if state=='unknown' and getState(item.id)==1 then return false end
    return state~='active'
  end
  if item.branchQuest then
    local state = branchStatus(item)
    activeOpportunities[item.id]=state=='available' and readJournal(item.branchQuest)=='active'
    return state ~= 'available' and state ~= 'missed'
  end
  if rideFinished(item) then return true end
  if wasShardRead(item) then return true end
  if completionMessageReached(item) then return true end
  if item.fallbackFor then
    local target = readJournal(item.fallbackFor)
    local after = readJournal(item.fallbackAfter)
    return after ~= 'succeeded' or (target ~= 'inactive' and target ~= 'failed')
  end
  if wasObserved(item) then return true end
  if item.collectionQuest then
    if isCarried(item) then return true end
    local state=readJournal(item.collectionQuest)
    activeOpportunities[item.id]=state=='active'
    return state~='active'
  end
  if item.craftTargets then
    return isCarried(item) or recipeKnown.any(item.craftTargets)~=true
  end
  if item.pickupSource then
    -- A non-playable source has already been filtered by prerequisiteState.
    activeOpportunities[item.id]=item.weaponQuest~=nil
    return wasObserved(item) or isCarried(item)
  end
  if item.weaponQuest then
    if isCarried(item) then return true end
    local questState=readJournal(item.weaponQuest)
    activeOpportunities[item.id]=questState=='active'
    local state = weaponWindow.assess(item, questState)
    return state ~= 'available' and state ~= 'review'
  end
  if item.kind == 'weapon' then
    local storyState=readJournal(item.story)
    activeOpportunities[item.id]=storyState=='active'
    local state = weaponAssess.classify(item, isCarried(item), storyState, readGameFact, vendorCheck.check)
    return state ~= 'route_review' and state ~= 'route_upcoming'
  end
  if not readingPath(item) and isCarried(item) then return true end
  if not item.journal and not item.after and not item.before then return false end
  local status = eligibility.assess({quest=item.journal, after=item.after, before=item.before}, readStory)
  if item.after or item.before then return status ~= 'possible' end
  return status == 'completed' or status == 'missed' or status == 'active'
end
-- Active quests are now tracked by the game; succeeded ones are complete.
-- Do not treat missing journal state or prerequisites as proof.
local function resolvedActive(item)
  if item.id=='c_secret_rooftop_wait' and (doneByGame[item.id] or modules.soloEnding.pastChoice(readGameFact,readJournal)) then return true end
  if item.id=='c_ironclad_reward_1' then return prerequisiteState(item)~='available' end
  if item.id=='c_voodoo_download' or item.id=='c_voodoo_eavesdrop' then
    if modules.sourceWindows.closed(item,readGameFact,readJournal) then return true end
  end
  if needLost(item) then return true end
  if modules.cardNeeds.outcome(item,readGameFact,readJournal)=='done' then return true end
  if item.collectionQuest then
    local state=readJournal(item.collectionQuest)
    if state=='succeeded' or state=='failed' then return true end
  end
  if modules.weaponBranches.routeStatus(item,readGameFact,readJournal) then return true end
  if item.miniStoryEntryHint and prerequisiteState(item)~='available' then return true end
  if item.untilObjective and not item.objective and not readingAvailable(item) and questNavigation.disclosureState(Game,item)=='disclosed' then return true end
  if item.untilQuest then
    local state=readJournal(item.untilQuest)
    if state=='succeeded' or state=='failed' then return true end
  end
  if item.untilFact and factRequirementState(item.untilFact)=='available' then return true end
  if item.untilMessage and messageReached(item.untilMessage) then return true end
  if item.pet then return petState(item)=='complete' end
  if item.reference then return referenceStates[item.id] == 'complete' end
  if item.objective then
    if item.itemId and (wasObserved(item) or isCollected(item)) then return true end
    -- A step still ahead in the running quest stays the target (picked from the warning row).
    if stepAhead(item) then return false end
    return objectiveState(item)=='inactive'
  end
  if item.branchQuest then return branchStatus(item) == 'complete' end
  if rideFinished(item) then return true end
  if wasShardRead(item) then return true end
  if completionMessageReached(item) then return true end
  if (item.itemId or item.journalShard or item.completionMessages or item.collectionTargets or item.vehicle or item.containerHash) and (wasObserved(item) or (not readingPath(item) and isCarried(item))) then return true end
  if item.kind=='weapon' and not item.weaponQuest and not item.craftTargets then
    local state=weaponAssess.classify(item,false,readJournal(item.story),readGameFact,vendorCheck.check)
    if state=='shop_candidate' or state=='previously_acquired' then return true end
  end
  if not item.journal then return false end
  local state = readJournal(item.journal)
  if state=='active' or state=='succeeded' or state=='failed' then return true end
  if item.before then
    return eligibility.assess({quest=item.journal, after=item.after, before=item.before},readStory)=='missed'
  end
  return false
end
local function clearPin(id, reason)
  if pins[id] then
    local ok = pcall(function() Game.GetMappinSystem():UnregisterMappin(pins[id]) end)
    if not ok then
      errorText = 'Не удалось убрать прежнюю метку.'
      return false
    end
    mapNavigation.cancel(pins[id], reason)
    pins[id] = nil
  end
  attemptedPins[id] = nil
  return true
end
local function updateHintLocations()
  for _, entry in ipairs(repeatLocationItems) do
    local item=entry.item
    local ok,value=pcall(readGameFact,item.hintFact)
    local location=(ok and type(value)=='number') and (value>=1 and item.repeatLocation or entry.initial) or {}
    if item.x~=location.x or item.y~=location.y or item.z~=location.z then
      if clearPin(item.id) then item.x,item.y,item.z=location.x,location.y,location.z end
    end
  end
end
local function clearPins()
  for id, _ in pairs(pins) do clearPin(id) end
  attemptedPins = {}
end
local function refreshAnchors()
  local locations=fastTravelAnchors.resolve(anchorItems,Game)
  for _,item in ipairs(anchorItems) do
    local p=locations[item.id] or {}
    if item.x~=p.x or item.y~=p.y or item.z~=p.z then
      if clearPin(item.id) then item.x,item.y,item.z=p.x,p.y,p.z end
    end
  end
end
local function resetSessionState()
  updateRuntime.journalEnums={}
  recipeKnown.reset();recipeTimer=.04
  historyOpen,historyPage=false,1
  skipped,listOpen,listPage={},false,1
  doneByGame={}
  iconicCursor, iconicTimer = 1, .12
  mapNavigation.reset()
  mapLabels.reset()
  pins, attemptedPins = {}, {}
  updateRuntime.source=nil
  referenceStates, referenceIndex, referenceTimer = {}, 1, .16
  selectedReferences = {}
  messageStates, messageTimer = {}, .20
  rewardStates,rewardTimer={},2
  readingCache,readingCursor,readingTimer={},1,.08
  activeOpportunities={}
  anchorTimer=2
  for _,item in ipairs(anchorItems) do item.x,item.y,item.z=nil,nil,nil end
  for _, entry in ipairs(repeatLocationItems) do
    entry.item.x,entry.item.y,entry.item.z=entry.initial.x,entry.initial.y,entry.initial.z
  end
  pinIndex, pinTimer = 1, 0
  nearbyTimers, scanTimer = {}, 5
  updateRuntime.states,updateRuntime.pendingStates={},nil
  updateRuntime.twinStage=nil
  updateRuntime.backgroundScan.cancel()
  updateRuntime.journalCache, updateRuntime.factCache=nil,nil
  warnedQuests, activeWarnings = {}, {}
  statusText, shownStatus, statusAge, errorText = '', '', 0, ''
  progressByCategory = {}
  catalogCache, catalogPages = {}, {}
  ui.reset()
end
local function updatePinText(g)
  if not pins[g.id] then return end
  -- Catalog titles can replace actions in list rows. Use the actual card on the HUD.
  local hint
  if g.sourceId then
    local entry=catalogCache[g.sourceId]
    hint=entry and (entry.reason or entry.hint) or g.hint
  else
    local ok,value=pcall(currentHint,g)
    if ok then hint=value end
  end
  mapNavigation.register(pins[g.id], {
    title='Hidden Content Finder',
    hint=T(hint or g.hint or g.label or 'Секретное место'),
  })
end
local function mapAvailable(item)
  if questNavigation.withoutMap(item) then return false end
  if readingAvailable(item) then return false end
  if item.objective and not objectiveAvailable(item) then return false end
  if item.mapAfter and readStory(item.mapAfter)~='succeeded' then return false end
  if item.mapDuring and readJournal(item.mapDuring)~='active' then return false end
  return (not item.reference or referenceStates[item.id]=='available_completion_unknown')
    and prerequisiteState(item)=='available'
end
-- The save keeps the ID of the manually tracked pin, and pin IDs repeat between sessions: a pin the
-- mod tracked before saving comes back after loading already marked as tracked, with no GPS route
-- (it did not exist when the save was loaded), and any further track of it is a no-op. Such a stale
-- track is cleared when the pin is created, so the next track is a real one.
-- An existing pin stays until a definite answer removes it: a journal read that fails for a frame
-- (menus, loading) gives "unknown", which never removes the pin or its route.
local function keepPin(item)
  if item.objective and objectiveState(item) == 'unknown' then return true end
  return mapAvailable(item)
end
local function clearStaleTrack(id)
  pcall(function()
    local system = Game.GetMappinSystem()
    local manual = system:GetManuallyTrackedMappinID()
    local manualValue = manual and manual.value
    local stale = manualValue ~= nil and manualValue ~= 0 and tostring(manualValue) == tostring(id.value)
      and not mapNavigation.trackedThisSession(id)
    if stale then system:UntrackMappin() end
  end)
end
local function mapPin(g, p)
  if not g.sourceId and not mapAvailable(g) then return end
  if not clearPin(g.id) then return end
  attemptedPins[g.id] = true
  local ok, result = pcall(function()
    local d = NewObject('gamemappinsMappinData')
    -- DefaultStaticMappin only supports DefaultVariant. The minimap falls back to
    -- its tracked-POI profile for this combination; DefaultQuestVariant is reserved
    -- for native QuestMappins and is ignored for a static custom pin.
    d.mappinType = TweakDBID.new('Mappins.DefaultStaticMappin')
    d.variant = Enum.new('gamedataMappinVariant', 'DefaultVariant')
    d.active = true
    d.visibleThroughWalls = true
    local pos = Vector4.new(g.x, g.y, g.z or p.z, 1)
    return Game.GetMappinSystem():RegisterMappin(d, pos)
  end)
  local idOk, idValue = pcall(function() return result.value end)
  if ok and idOk and idValue and idValue ~= 0 and tostring(idValue) ~= '0ULL' then
    pins[g.id] = result
    clearStaleTrack(result)
    updatePinText(g)
    errorText = ''
  else
    statusText = ''
    errorText = 'Не удалось поставить метку на карту.'
    print('[HiddenContentFinder] map pin error: ' .. tostring(result))
  end
end
local function reportNavigation(result)
  if not result then return end
  -- The route on screen is the confirmation: only what the player must do or a failure is shown.
  if result == 'tracked' or result == 'already_tracked' or result == 'opening' then statusText = ''; errorText = ''
  elseif result == 'centered' then statusText = 'Выбери точку на карте, чтобы построить маршрут.'; errorText = ''
  elseif result == 'pending' then statusText = 'Открой карту, чтобы построить маршрут.'; errorText = ''
  else errorText = 'Не удалось выбрать цель.' end
end
function updateRuntime.stopSource()
  local s=updateRuntime.source
  if s and not clearPin(s.id,'source removed') then return false end
  updateRuntime.source=nil
  return true
end
function updateRuntime.guideSource(row,entry,p)
  if not updateRuntime.stopSource() then return end
  for id in pairs(pins) do if not clearPin(id,'source selected') then return end end
  local target=modules.sourceGuide.target(row,entry)
  mapPin(target,p)
  if pins[target.id] then
    updateRuntime.source=target
    reportNavigation(mapNavigation.request(pins[target.id],target.x,target.y,target.z))
  end
end
local function reconcilePins()
  if updateRuntime.source then updatePinText(updateRuntime.source);return end
  local checked = 0
  for id in pairs(pins) do
    local item = itemsById[id]
    local state = getState(id)
    if item and ((state==1 and (resolvedActive(item) or not keepPin(item))) or (state~=nil and state~=1)) then clearPin(id, 'reconcile')
    elseif item and state==1 then updatePinText(item) end
    checked = checked+1
    if checked>=4 then break end
  end
  local position
  local function ensurePosition()
    if not position then
      local ok,p=pcall(function()return updateRuntime.frame.player:GetWorldPosition()end)
      if ok then position=p end
    end
    return position
  end
  local checked=0
  for id,item in pairs(selectedReferences) do
    if getState(id)==1 and mapAvailable(item) and item.x and item.y and not pins[id] and not attemptedPins[id] and ensurePosition() then
      mapPin(item,position)
    end
    checked=checked+1
    if checked>=4 then break end
  end
  for _ = 1, math.min(20, #allItems) do
    local item = allItems[pinIndex]
    pinIndex = pinIndex % #allItems + 1
    local state = updateRuntime.selection(item.id)
    if state == 1 then
      if item.reference then selectedReferences[item.id]=item end
      if resolvedActive(item) or not keepPin(item) then
        clearPin(item.id, 'scan')
      elseif item.x and item.y and not pins[item.id] and not attemptedPins[item.id] and ensurePosition() then
        mapPin(item, position)
      end
    elseif state ~= nil and pins[item.id] then
      clearPin(item.id)
    end
  end
end
-- Auto-completion (runtime only, never written to the save): a card with positive native evidence
-- (owned item, unlocked vehicle, read shard, completion message/branch fact, emptied container,
-- finished pet/ride). A finished quest alone is not enough: it does not prove a hidden choice.
local function outcomeReached(item)
  return choiceOutcomes[tostring(item.id)] == true and item.untilFact ~= nil and factRequirementState(item.untilFact) == 'available'
end
-- A card whose goal is to start a hidden quest (journal = quest root) is done once the quest exists.
local function isQuestPath(path) return type(path) == 'string' and (path:sub(1, 7) == 'quests/' or path:sub(1, 11) == 'ep1/quests/') end
local function questStarted(item)
  if item.reference or not isQuestPath(item.journal) then return false end
  local state = readJournal(item.journal)
  return state == 'active' or state == 'succeeded' or state == 'failed'
end
-- A plain step card (not a choice) tied to a native objective is done when that objective succeeds.
local function objectiveDone(item)
  if item.id=='c_voodoo_eavesdrop' or item.id=='c_voodoo_download' then return false end
  if not item.objective or item.hintOnly or item.kind ~= 'quest' then return false end
  if item.itemId or item.vehicle or item.journalShard or item.collectionTargets or item.containerHash or item.completionMessages then return false end
  if readJournal(item.objective, 'gameJournalQuestObjective') == 'succeeded' then return true end
  return item.objectiveAlt ~= nil and readJournal(item.objectiveAlt, 'gameJournalQuestObjective') == 'succeeded'
end
local function positiveDone(item)
  if item.id=='c_secret_rooftop_wait' then return modules.soloEnding.completed(readGameFact,readJournal) end
  if modules.activityProgress.previous(item.id,readGameFact) then return true end
  -- These receipts complete the encounter or decryption only. Never write a
  -- reading receipt. An active unread journal entry still needs to be opened.
  if item.id=='r_77' and readGameFact('ma_wbr_hil_105_finished')==1 then
    local info=journalReading.probe(Game,item.journal)
    if info.inactive then return true end
  end
  if item.decryptionItemId and (modules.sourceGuide.cracked(item.decryptionItemId,{fact=readGameFact})
      or (item.decryptionItemId=='Items.q003_chip' and readJournal(
        'quests/main_quest/prologue/q003_maelstrom/militech/04_remove_malware','gameJournalQuestObjective')=='succeeded'))
      and decryptionSource.probe(Game,item)=='unavailable' then return true end
  -- Both combat objectives point to the same room. Later events can also set
  -- Brick's death flag, so only a discovery or rescue confirms this hint.
  if item.batchGroup=='brick-prison-source' then
    return factRequirementState('q003_brick_found')=='available' or factRequirementState('q003_brick_saved')=='available'
  end
  if item.ownedFact and factRequirementState(item.ownedFact)=='available' then return true end
  if modules.ff06Route.done(item,readGameFact) then return true end
  if modules.ironcladProgress.done(item,readGameFact) then return true end
  if modules.cardNeeds.outcome(item,readGameFact,readJournal)=='done' then return true end
  if outcomeReached(item) or questStarted(item) or objectiveDone(item) then return true end
  if item.doneFact and factRequirementState(item.doneFact) == 'available' then return true end
  if item.pet then return petState(item)=='complete' end
  if item.reference and referenceStates[item.id]=='complete' then return true end
  if rideFinished(item) or wasShardRead(item) or completionMessageReached(item) then return true end
  if not item.reference and item.branchQuest and branchStatus(item)=='complete' then return true end
  if (item.itemId or item.journalShard or item.completionMessages or item.collectionTargets or item.vehicle or item.containerHash) and wasObserved(item) then return true end
  if not readingPath(item) and item.itemId and isCollected(item) then return true end
  if item.vehicle and vehicleUnlocked(item.vehicle) then return true end
  return false
end
-- Cards the game itself can confirm (an owned item or vehicle, a readable shard, an exact container,
-- a native message/branch fact, a pet or ride) close automatically and need no manual button.
local function autoCapable(item)
  return item.id=='c_mox_need' or choiceOutcomes[tostring(item.id)]==true or item.doneFact~=nil
    or (not item.reference and isQuestPath(item.journal))
    or (item.objective~=nil and not item.hintOnly and item.kind=='quest')
    or item.itemId~=nil or item.vehicle~=nil or item.journalShard~=nil or item.containerHash~=nil
    or item.completionMessages~=nil or item.collectionTargets~=nil or item.branchQuest~=nil or item.pet~=nil
    or item.id=='c_rollercoaster_ride' or item.id=='c_rollercoaster_quest'
    or (item.reference==true and (item.item~=nil or item.journal~=nil or item.postFact~=nil))
end
local function autoComplete(add, each)
  local done,guides={},{}
  local function finish(id)
    done[id]=true
    if pins[id] then clearPin(id) end
  end
  each(allItems, function(item)
    if item.routeReward then guides[item.id]=item.routeReward end
    local ok,value=pcall(positiveDone,item)
    if ok and value then finish(item.id) end
  end)
  add(function()
  -- The vehicle can be scanned after its guides. Use only this scan's results.
  for id,reward in pairs(guides) do if done[reward] then finish(id) end end
  modules.ff06Route.progress(done,readGameFact)
  doneByGame=done
  HiddenContentFinderDone=done -- read-only: cards the game has confirmed (used by tests)
  end)
end
registerForEvent('onOverlayOpen', function() overlayOpen = true end)
registerForEvent('onOverlayClose', function() overlayOpen = false end)
registerForEvent('onShutdown', function() clearPins() end)
registerForEvent('onInit', function()
  pcall(function()require('watson-droid').install(ObserveAfter,Game)end)
  modules.activityProgress.install(ObserveAfter,Game,itemsById,function(key)return GetLocalizedText(key)end,
    function(id)
      referenceStates[id]='complete'
      scanTimer=5
    end)
  pcall(function()decryptionReading.install(ObserveAfter,Game)end)
  pcall(function() mapNavigation.install(ObserveAfter) end)
  pcall(function() mapLabels.install(ObserveAfter, mapNavigation.describe, mapNavigation.hasLabels) end)
  if type(ObserveAfter)=='function' then
    pcall(function()
      ObserveAfter('PlayerPuppet','OnItemAddedToInventory',function(player,event)
        ownershipEvents.capture(Game,ownershipIndex,player,event)
      end)
    end)
  end
  if type(Observe) ~= 'function' then return end
  -- Loading another save can replace the game systems without an update with
  -- a nil player. Do not carry cache or mappin handles into that new session.
  pcall(function() Observe('PlayerPuppet', 'OnDetach', function() clearPins(); resetSessionState() end) end)
  pcall(function() Observe('PlayerPuppet', 'OnGameAttached', function() resetSessionState() end) end)
  if type(ObserveAfter) == 'function' then
    pcall(function()
      ObserveAfter('gameLootContainerBase', 'OnInventoryEmptyEvent', function(container)
        local ok, hash, empty = pcall(function() return container:GetEntityID().hash, container:IsEmpty() end)
        if not ok or empty ~= true then return end
        for _, entry in ipairs(containerIds) do
          if hash == entry.hash then
            local item = entry.item
            local saved = pcall(function() updateRuntime.quests():SetFactStr(seenPrefix .. tostring(item.id), 1) end)
            if saved then referenceStates[item.id] = 'complete' end
          end
        end
      end)
    end)
  end
end)
function updateRuntime.rewardStates(delta)
  rewardTimer = rewardTimer + delta
  if rewardTimer < 2 then return end
  rewardTimer = 0
  for _, item in ipairs(allItems) do
    if item.rewardRecord then rewardStates[item.rewardRecord] = rewardEntitlement.probe(Game, item.rewardRecord) end
  end
end
function updateRuntime.status(delta)
  if statusText ~= shownStatus then shownStatus, statusAge = statusText, 0
  elseif statusText ~= '' then
    statusAge = statusAge + delta
    if statusAge > 6 then statusText, shownStatus = '', '' end
  end
end
function updateRuntime.ironcladFollow()
  local previous,nextItem=modules.ironcladFlow.next(allItems,getState,
    function(item)return doneByGame[item.id]==true end,alreadyFound,resolvedActive)
  if previous and setState(nextItem.id,1) then
    setState(previous.id,0)
    clearPin(previous.id,'next robot stage')
  end
end
function updateRuntime.ff06Follow(states)
  local old,nextId=modules.ff06Route.follow(states,doneByGame)
  if not old then return end
  local nextItem=itemsById[nextId]
  if not nextItem or alreadyFound(nextItem) or resolvedActive(nextItem) then return end
  if getState(old)==1 and getState(nextId)==0 and setState(nextId,1) then
    if setState(old,0) then clearPin(old,'next FF06 stage')
    else setState(nextId,0) end
  end
end
function updateRuntime.tick(delta,player)
  updateRuntime.status(delta)
  local hasPlayer = player ~= nil
  if hadPlayer and not hasPlayer then
    clearPins(); resetSessionState()
  end
  hadPlayer = hasPlayer
  if not hasPlayer then return end
  updateRuntime.frame={player=player}
  recipeTimer=recipeTimer+delta
  if recipeTimer>=.25 then
    recipeTimer=0
    local book
    recipeKnown.step(function()
      if not book then
        local system=Game.GetScriptableSystemsContainer():Get('CraftingSystem')
        book=system and system:GetPlayerCraftBook()
      end
      return book
    end)
  end
  updateRuntime.rewardStates(delta)
  readingTimer=readingTimer+delta
  if readingTimer>=.25 then readingTimer=0;refreshDirectReadings() end
  anchorTimer=anchorTimer+delta
  if anchorTimer>=2 then anchorTimer=0;refreshAnchors() end
  iconicTimer = iconicTimer + delta
  -- Keep the fallback rate of 32 items/s, without bursts after a stall.
  if iconicTimer >= .125 then
    local count=iconicTimer>=.25 and 8 or 4
    iconicTimer=iconicTimer % .125
    iconicCursor = iconicOwnership.step(iconicCursor, count,
      function(key) return updateRuntime.quests():GetFactStr(key) end,
      function(key, value) updateRuntime.quests():SetFactStr(key, value) end,
      function(id) return isCarried({itemId=id}) end)
  end
  referenceTimer = referenceTimer + delta
  if referenceTimer >= 0.25 then
    referenceTimer = 0
    modules.rollercoasterProgress.complete(Game)
    modules.ff06Route.observe(Game)
    scanReference()
  end
  messageTimer=messageTimer+delta
  if messageTimer>=0.25 then messageTimer=0;refreshMessages() end
  pinTimer = pinTimer + delta
  if pinTimer >= 0.25 then pinTimer = 0; updateHintLocations(); reconcilePins(); mapLabels.refresh() end
  scanTimer = scanTimer + delta
  if scanTimer >= 5 and not updateRuntime.backgroundScan.busy() then
    scanTimer = 0
    updateRuntime.backgroundScan.start(function(add, each)
      local present, cache, counts, states = {}, {}, {}, {}
      updateRuntime.pendingStates=states
      observeItems(add, each)
      autoComplete(add, each)
      add(updateRuntime.ironcladFollow)
      each(allItems, function(item)
        present[tostring(item.id)] = item
        states[item.id]=getState(item.id)
      end)
      add(function()updateRuntime.ff06Follow(states)end)
    local function isOpen(id, includeFuture)
      local item = present[id]
      if not item or doneByGame[item.id] then return false end
      if includeFuture and item.objective then
        local okAhead, ahead = pcall(stepAhead, item)
        if okAhead and ahead then return true end
      end
      local okFound, found = pcall(alreadyFound, item)
      if not okFound or found then return false end
      local okResolved, resolved = pcall(resolvedActive, item)
      return okResolved and not resolved
    end
    local function canMiss(id)
      local item = present[id]
      if item and item.choiceHint and branchStatus(item) ~= 'available' then return false end
      return isOpen(id,true)
    end
    local ctx = {
      fact=readGameFact,
      messageReached=function(path)
        local state=readJournal(path,'gameJournalPhoneMessage')
        return state=='active' or state=='succeeded'
      end,
      missing=function(id)
        local _,absent=hasSingleItem({itemId=id})
        return absent
      end,
      recipeKnown=recipeKnown.any,
      encrypted=function(item)return decryptionSource.probe(Game,item)end,
      inWorld=function(id)return decryptionSource.inWorld(Game,id)end,
      stored=function(id)return hasSingleItem({itemId=id})end,
      objective=function(path)return readJournal(path,'gameJournalQuestObjective')end,
      sourceClosed=function(item)return modules.weaponBranches.closed(item,readGameFact,readJournal,function(target)
        if target.id then return doneByGame[target.id] or wasObserved(target) end
        return isCarried(target)
      end) or modules.sourceWindows.closed(item,readGameFact,readJournal)
        or modules.ironcladProgress.closed(item,readGameFact,function(path)return readJournal(path,'gameJournalPhoneMessage')end)end,
      choiceOutcome=function(item)return modules.cardNeeds.outcome(item,readGameFact,readJournal)end,

      done = function(item) return doneByGame[item.id] == true end,
      sourcePending = function(item)
        local ok, state = pcall(prerequisiteState, item)
        return ok and state ~= 'available'
      end,
      branch = branchStatus,
      lost = function(item)
        if not needLost(item) then return nil end
        local need = cardNeeds[tostring(item.id)]
        return i18n.f('Потеряно: %s можно было получить только в задании «%s», а оно уже завершено.', need.what, modules.questTitles[need.quest] or need.quest)
      end,
      available = function(item) return isOpen(tostring(item.id)) end,
      journal = function(path, mode) if mode == 'after' then return readStory(path) end return readJournal(path) end,
      verifiable = function(item) return autoCapable(item) end,

      chainOpen = function(item)
        local prev = itemsById[item.chainPrev]
        return not prev or doneByGame[prev.id] == true
      end,
    }
      add(function()
    local okWarn, list = pcall(missableAlert.step, readJournal, canMiss, warnedQuests, readGameFact)
    if okWarn then activeWarnings = list end
        ctx.lifePath = playerBuildSource.lifePath(Game)
        ctx.pastNoReturn = factRequirementState('q115_point_of_no_return')=='available'
      end)
      each(allItems, function(item)
        local ok, status, reason = pcall(catalogStatus.classify,item,ctx)
        if ok then
          local hasHint,hint=pcall(currentHint,item)
          local review=modules.conditionReview
          if status=='closed' then reason=review.closedReason(item,ctx) or reason end
          local title=review.title(item,status,readingLabels)
          if title then hasHint,hint=true,title end
          local known,point=pcall(modules.sourceGuide.point,item,status,ctx)
          if status=='pickup' and not (known and point) then status='unknown' end
          cache[item.id]={status=status,reason=reason,hint=hasHint and hint or item.hint,source=known and point or nil}
        else
          cache[item.id]={status='conditions',hint=item.hint}
        end
      end)
      for key,pool in pairs(categoryPools) do
        local category = key
        counts[category] = 0
        each(pool,function(item)
          local e=cache[item.id]
          -- Closed windows advance the meter without marking the item as found.
          if e and (e.status=='done' or e.status=='closed') then counts[category]=counts[category]+1 end
        end)
      end
      add(function()
        catalogCache,progressByCategory=cache,counts
        if updateRuntime.source and not modules.sourceGuide.valid(updateRuntime.source,cache) then updateRuntime.stopSource() end
        updateRuntime.twinStage=missableAlert.twinStage(activeWarnings)
        updateRuntime.states,updateRuntime.pendingStates=states,nil
      end)
      local position
      add(function()
        local ok,p=pcall(function()return (updateRuntime.frame and updateRuntime.frame.player or Game.GetPlayer()):GetWorldPosition()end)
        if ok then position=p end
      end)
      each(allItems,function(item)
        if position then proximity.scan({item},position,5,nearbyTimers,nearbyState,markNearby) end
      end)
    end)
  end
  if not updateRuntime.backgroundScan.busy() then return end
  updateRuntime.journalCache, updateRuntime.factCache = {}, {}
  local ok, err = updateRuntime.backgroundScan.step()
  updateRuntime.journalCache, updateRuntime.factCache = nil, nil
  if not ok then updateRuntime.pendingStates=nil;print('[HiddenContentFinder] background scan: ' .. tostring(err)) end
end
registerForEvent('onUpdate', function(delta)
  -- A scan spans many frames. Native handles must never outlive this callback.
  local ok,err=pcall(updateRuntime.tick,tonumber(delta) or 0,Game.GetPlayer())
  updateRuntime.frame=nil
  if not ok then error(err) end
end)
-- Picking and lists: a card the game has confirmed counts as finished, selected or not (no save
-- write), so it is never offered again.
-- Only the selected card needs live validation. Unselected rows use the last
-- completed scan, including when a new one is in progress.
function updateRuntime.cachedState(id) return updateRuntime.states[id] end
function updateRuntime.skipCandidate(item)
  local entry=catalogCache[item.id]
  return not entry or entry.status~='available'
end
local function liveState(id)
  local state = updateRuntime.states[id]
  if updateRuntime.twinStage and (id=='c_voodoo_eavesdrop' or id=='c_voodoo_download') and
     (updateRuntime.states.c_voodoo_eavesdrop==1 or updateRuntime.states.c_voodoo_download==1) then
    state=id==updateRuntime.twinStage and 1 or 0
  end
  if (state == 0 or state == 1) and doneByGame[id] then return 2 end
  return state
end
-- Catalog of the open tab in this save: available now (selectable), later in the story with the
-- reason, windows already closed, and found. The scanner publishes card status and display text together.
local SECTIONS = {
  { key = 'available', id = 'category_list', label = 'Доступно сейчас', color = 'text' },
  { key = 'check', id = 'catalog_check', label = 'Проверить на месте', color = 'text' },
  { key = 'later', id = 'catalog_later', label = 'Позже по сюжету', color = 'muted' },
  { key = 'conditions', id = 'catalog_conditions', label = 'Другие условия', color = 'text' },
  { key = 'closed', id = 'catalog_closed', label = 'Окно закрыто', color = 'warn' },
  { key = 'unknown', id = 'catalog_unknown', label = 'Без подтверждения', color = 'text' },
  { key = 'done', id = 'catalog_done', label = 'Найдено', color = 'ok' },
}
local function drawCatalog(pool, active, category, p, select, showRoute)
  local groups = { available = {}, check = {}, later = {}, conditions = {}, closed = {}, unknown = {}, done = {} }
  local shown = {}
  for _, g in ipairs(active) do shown[g.id] = true end
  local _, ready = core.choose(pool, liveState, p.x, p.y, 100000, updateRuntime.skipCandidate, nil, nil, activeOpportunity, readingBatchGroup)
  local seen = {}
  local function add(list, item)
    -- Matching wording does not make different containers or messages identical.
    local key = item.batchGroup or readingPath(item) or item.id
    if seen[key] then return end
    seen[key] = true; list[#list + 1] = item
  end
  local availableNow = {}
  HiddenContentFinderAvailable = availableNow -- read-only: cards offered in "Доступно сейчас" (used by tests)
  for _, item in ipairs(ready) do
    add(groups.available, item); shown[item.id] = true
    availableNow[tostring(item.id)] = activeOpportunity(item) and 'urgent' or true
  end
  for _, item in ipairs(pool) do
    local entry = catalogCache[item.id]
    if entry and not shown[item.id] then
      if entry.status=='pickup' and entry.source then
        -- A confirmed container offers guidance directly, before the shard can be decrypted.
        add(groups.available,item)
        availableNow[tostring(item.id)]=true
      elseif entry.status=='unknown' and entry.source then
        add(groups.check,item)
      elseif groups[entry.status] and entry.status~='available' then
        add(groups[entry.status],item)
      end
    end
  end
  -- Available now: the running quest's open steps first (their window is now), then the closest
  -- spot first; cards without a point keep their order after those with one.
  local order = {}
  for i, item in ipairs(groups.available) do order[item] = i end
  local function distance(item)
    local point=(catalogCache[item.id] and catalogCache[item.id].source) or item
    if not point.x or not point.y then return math.huge end
    local dx, dy = point.x - p.x, point.y - p.y
    return dx * dx + dy * dy
  end
  table.sort(groups.available, function(a, b)
    local ua, ub = availableNow[tostring(a.id)] == 'urgent', availableNow[tostring(b.id)] == 'urgent'
    if ua ~= ub then return ua end
    local da, db = distance(a), distance(b)
    if da ~= db then return da < db end
    return order[a] < order[b]
  end)
  for _, section in ipairs(SECTIONS) do
    local rows = groups[section.key]
    local first,groupText
    if section.key=='available' or section.key=='conditions' or section.key=='check' then
      rows,first,groupText=modules.sourceGuide.group(rows,catalogCache)
    end
    if #rows > 0 and ui.section(T(section.label) .. ' · ' .. #rows, section.id) then
      local pageKey = category .. ':' .. section.key
      local pages = math.max(1, math.ceil(#rows / 8))
      local page = math.max(1, math.min(catalogPages[pageKey] or 1, pages))
      catalogPages[pageKey] = page
      for i = (page - 1) * 8 + 1, math.min(page * 8, #rows) do
        local row = rows[i]
        local text = (catalogCache[row.id] and catalogCache[row.id].hint) or row.hint or catalogStatus.name(row)
        if row==first then text=groupText end
        -- A card of the running quest stands out: its window is open right now.
        local urgent = section.key == 'available' and activeOpportunity(row)
        ui.text(urgent and 'accent' or (section.color == 'muted' and 'text' or section.color), text)
        local route
        if section.key~='done' then route=showRoute(row) end
        if section.key == 'available' and not (catalogCache[row.id] and catalogCache[row.id].source) then
          if ImGui.Button(T('Выбрать') .. '##list_' .. row.id) then select(row) end
        else
          local entry = catalogCache[row.id]
          if entry and entry.reason and entry.reason~=text and entry.reason~=route then ui.text('muted', entry.reason) end
          if entry and entry.source then
            local selected=updateRuntime.source and updateRuntime.source.sourceId==row.id
            if ImGui.Button(T(selected and 'Снять метку' or 'Вести к точке')..'##source_'..row.id) then
              if selected then updateRuntime.stopSource() else updateRuntime.guideSource(row,entry,p) end
            end
          end
        end
        ui.spacing()
      end
      if pages > 1 then
        if page > 1 and ImGui.Button(T('Назад') .. '##page_' .. section.key) then catalogPages[pageKey] = page - 1 end
        ImGui.SameLine(); ui.text('muted', page .. ' / ' .. pages)
        if page < pages then ImGui.SameLine(); if ImGui.Button(T('Дальше') .. '##page_' .. section.key) then catalogPages[pageKey] = page + 1 end end
      end
    end
  end
end
-- The window is drawn under pcall: whatever fails inside, ImGui's window and style stacks are
-- closed in the same frame (an unbalanced stack is a hard crash, not a Lua error).
local windowOpen, lastDrawError = false, nil
-- Legacy "later" state (3) still exists in older saves; tests drive it through this hook.
function HiddenContentFinderPostpone(id) if setState(id, 3) then clearPin(id) end end
local function endWindow() windowOpen = false; ImGui.End() end
local function drawWindow()
  -- First open: large enough for every row (two tab rows, the target card with its buttons, the
  -- catalog sections and the bottom buttons); after that ImGui keeps the player's own size. The
  -- minimum width keeps the longest tab row on one line in both languages.
  if ImGui.SetNextWindowSize and ImGuiCond and ImGuiCond.FirstUseEver then
    ImGui.SetNextWindowSize(660, 720, ImGuiCond.FirstUseEver)
  end
  ImGui.SetNextWindowSizeConstraints(620, 310, 2000, 2000)
  -- The id changed with this default size, so a size saved by an earlier build does not apply.
  local visible = ImGui.Begin(T('Скрытые места') .. '###HiddenContentFinderMain'); windowOpen = true
  if not visible then endWindow(); return end
  local player = Game.GetPlayer()
  if not player then ImGui.Text(T('Загрузи сохранение.')); endWindow(); return end
  local ok, p = pcall(function() return player:GetWorldPosition() end)
  if not ok or not p then ImGui.Text(T('Позиция пока недоступна.')); endWindow(); return end
  if getState(0) == nil then ImGui.Text(T('Данные сохранения пока недоступны.')); endWindow(); return end
  -- Banner: a running quest holds missable hidden content. "Показать" makes its first open card the
  -- current target of the 'Все' tab (other current targets go back to the pool, as in the list).
  if not next(catalogCache) then
    HiddenContentFinderShown,HiddenContentFinderGuide,HiddenContentFinderAvailable={},{},{}
    ui.text('muted','Проверяю прогресс…')
    endWindow(); return
  end
  local progress = progressByCategory.all or 0
  ui.progress(#allItems > 0 and progress / #allItems or 0, i18n.f('Прогресс %d из %d', progress, #allItems))
  if #activeWarnings > 0 then ui.text('accent', 'Можно упустить:') end
  for index, warning in ipairs(activeWarnings) do
    if warning.message then ImGui.TextWrapped(missableAlert.message(warning)) end
    local label = i18n.f('«%s»', warning.title) .. (#warning.cards > 1 and (' · ' .. #warning.cards) or '')
    if not warning.informationOnly and ImGui.Button(ui.clean(label) .. '##missable_' .. index) then
      local target
      for _, item in ipairs(allItems) do
        if tostring(item.id) == warning.cards[1] then target = item end
      end
      if target and updateRuntime.stopSource() then
        for _, item in ipairs(allItems) do
          if item ~= target and updateRuntime.states[item.id] == 1 and setState(item.id, 0) then clearPin(item.id) end
        end
        if setState(target.id, 1) then
          pcall(function() Game.GetQuestsSystem():SetFactStr(categories.fact, categories.stored(1)) end)
          statusText, errorText = '', ''
        end
      end
    end
  end
  if #activeWarnings > 0 then ImGui.Separator() end
  -- Category row: 'Все' is the overview with the one-target picker; every other tab keeps
  -- its own automatically chosen task. The chosen tab is saved per save.
  local category, categoryIndex = categories.current(function(key) return Game.GetQuestsSystem():GetFactStr(key) end)
  if #categoryPools[category] == 0 then category, categoryIndex = 'all', 1 end
  for index, c in ipairs(categories.list) do
    if #categoryPools[c.key] > 0 then
    if index > 1 and index ~= 4 then ImGui.SameLine() end -- two rows of three
    local count = progressByCategory[c.key]
    local label = T(c.label) .. ' ' .. (count or 0) .. '/' .. #categoryPools[c.key]
    if index == categoryIndex then ui.selected(label .. '###category_' .. c.key)
    elseif ImGui.Button(label .. '###category_' .. c.key) then
      local ok, saved = pcall(function()
        local quests = Game.GetQuestsSystem()
        quests:SetFactStr(categories.fact, categories.stored(index))
        return quests:GetFactStr(categories.fact) == categories.stored(index)
      end)
      if ok and saved then category, categoryIndex = c.key, index; errorText = ''
      else errorText = 'Не удалось сохранить категорию.' end
    end
    end
  end
  local pool = categoryPools[category]
  -- One target for the whole mod. Older saves and builds may hold several: one is kept (the pinned
  -- one if any), the rest go back to the pool.
  local selectedNow, poolNext, postponed, resolved = core.choose(allItems, liveState, p.x, p.y, 1, updateRuntime.skipCandidate, resolvedActive, nil, activeOpportunity, readingBatchGroup)
  for _, item in ipairs(resolved) do clearPin(item.id, 'resolved') end
  -- A target the game has confirmed is finished: it is released without a save write.
  local active = {}
  for _, g in ipairs(selectedNow) do
    if doneByGame[g.id] then clearPin(g.id, 'done by game') else active[#active + 1] = g end
  end
  local target = active[1]
  if #active > 1 then
    for _, g in ipairs(active) do if pins[g.id] then target = g; break end end
    for _, g in ipairs(active) do if g ~= target and setState(g.id, 0) then clearPin(g.id) end end
  end
  local function select(row)
    if not updateRuntime.stopSource() then return false end
    if updateRuntime.states[row.id]~=1 and (alreadyFound(row) or resolvedActive(row)) then
      scanTimer=5
      return false
    end
    for _, g in ipairs(allItems) do if g ~= row and updateRuntime.states[g.id] == 1 and setState(g.id, 0) then clearPin(g.id) end end
    if setState(row.id, 1) then skipped[row.id] = nil; target = row;return true end
    return false
  end
  -- The open tab shows the target when it belongs here, otherwise the tab's best suggestion
  -- ("Вести к точке" on a suggestion makes it the target). 'Все' without a target offers the pickers.
  local inPool = {}
  for _, item in ipairs(pool) do inPool[item.id] = true end
  local card, suggested = nil, false
  if target and inPool[target.id] then card = target
  elseif category ~= 'all' then
    local _, ranked = core.choose(pool, liveState, p.x, p.y, 1, updateRuntime.skipCandidate, resolvedActive, nil, activeOpportunity, readingBatchGroup)
    card = ranked[1]; suggested = card ~= nil
  end
  if category == 'all' and not target then
    local picked
    if #poolNext > 0 and ImGui.Button(T('Отметить точку')) then
      -- Read proximity only on request, rather than on every UI frame.
      local _, ranked = core.choose(pool, liveState, p.x, p.y, 1, updateRuntime.skipCandidate, resolvedActive, nearbyState, activeOpportunity, readingBatchGroup)
      picked = ranked[1]
    end
    if #poolNext > 0 then ImGui.SameLine() end
    if ImGui.Button(T('Случайная точка')) then
      local _, everything = core.choose(allItems, liveState, p.x, p.y, 100000, updateRuntime.skipCandidate, resolvedActive, nil, activeOpportunity, readingBatchGroup)
      if #everything > 0 then picked = everything[math.random(#everything)]
      else errorText = 'Сейчас нет доступных точек.' end
    end
    if picked and select(picked) then card, suggested = picked, false; errorText = '' end
    if not picked and #poolNext == 0 then ui.text('muted', 'Сейчас нет доступных подсказок.') end
  end
  if not card and not (category == 'all' and not target) then
    ui.text('muted', 'В этой категории сейчас нет доступных подсказок.')
  end
  -- A search pin takes priority without changing selection or save facts.
  if updateRuntime.source then
    ui.text('accent',i18n.f('Метка поиска — %s',updateRuntime.source.label))
    if ImGui.Button(T('Снять метку')..'##clear_source') then updateRuntime.stopSource() end
  end
  if not updateRuntime.source then
    for id in pairs(pins) do if not (target and id == target.id) then clearPin(id, target and 'other target' or 'no target') end end
    selectedReferences = {}
    if target then
      if target.reference then selectedReferences[target.id] = target end
      if not keepPin(target) then clearPin(target.id, 'target unavailable')
      elseif target.x and target.y and not pins[target.id] and not attemptedPins[target.id] then mapPin(target, p) end
    end
  end
  -- Deduplicate only visible routes for this draw, including the selected card.
  local routes={}
  local function showRoute(item)
    local route=modules.weaponBranches.route(item)
    if route and not routes[route] then
      routes[route]=true
      ui.text('accent',route)
    end
    return route
  end
  local shownNow, guideNow = {}, {}
  HiddenContentFinderShown = shownNow -- read-only list of cards drawn this frame (used by tests)
  HiddenContentFinderGuide = guideNow -- what "Вести к точке" does per shown card: 'quest' or 'point'
  if card then
    local g = card
    local journalMode=readingAvailable(g)
    shownNow[tostring(g.id)] = true
    ImGui.Separator()
    local hint = currentHint(g)
    if g.branchQuest and g.closedHint and branchStatus(g) == 'missed' then hint = g.closedHint end
    if g.kind == 'weapon' and g.earlyHint then
      local story = readJournal(g.story)
      if story == 'inactive' or story == 'active' then hint = g.earlyHint end
      if story == 'succeeded' and g.followupQuest and g.afterHint then
        local followup = readJournal(g.followupQuest)
        if followup == 'succeeded' or followup == 'failed' then hint = g.afterHint end
      end
    end
    ui.text('text', hint or i18n.f('Осмотри место #%s: %s', tostring(g.id), g.landmark or g.area))
    showRoute(g)
    if g.condition and g.condition~=hint and not journalMode then ui.text('muted', g.condition) end
    -- Something this card needs from another quest: have it, or how to get it.
    local need = cardNeeds[tostring(g.id)]
    if need and not journalMode and not isCarried({itemId=need.itemId}) then
      local questTitle = modules.questTitles[need.quest] or need.quest
      local state=readJournal(need.quest)
      if state=='succeeded' or state=='failed' then
        ui.text('warn', i18n.f('Нужен %s. Загрузи сохранение до задания «%s».',need.what,questTitle))
      else
        ui.text('text', i18n.f('Нужен %s из задания «%s».', need.what, questTitle))
        if state=='active' and ImGui.Button(T('Вести к заданию') .. '##need_' .. tostring(g.id)) then
          local result = questNavigation.request(Game, { collectionQuest = need.quest })
          if result == 'tracked' or result == 'already_tracked' then statusText = ''; errorText = ''
          else errorText = 'Нет доступной цели. Проверь журнал задания.' end
        end
      end
    end
    if g.collectionTargets then
      local missing=collectionTargets.missing(g,function(key)return Game.GetQuestsSystem():GetFactStr(key)end)
      if #missing>0 then
        local names={}
        for i,name in ipairs(missing)do names[i]=T(name) end
        ui.text('text', i18n.f(g.collectionMode=='any' and 'На выбор: %s' or 'Осталось: %s', table.concat(names,', ')))
      end
    end
    local pointOk = g.x and g.y and mapAvailable(g)
    local linkedQuest = not pointOk and not journalMode and questNavigation.pathFor(objectiveVariant(g))
    local questOk = linkedQuest and readJournal(linkedQuest)=='active' and (not g.objective or objectiveAvailable(g))
    guideNow[tostring(g.id)] = pointOk and 'point' or (questOk and 'quest' or nil)
    local firstAction = true
    local function action(label)
      if not firstAction then ImGui.SameLine() end
      firstAction = false
      return ImGui.Button(label)
    end
    if journalMode then
      if action(T('Читать') .. '##'..g.id) then
        if suggested then select(g) end
        if journalReading.open(Game,readingPath(g)) then statusText='';errorText=''
        else errorText='Не удалось открыть запись. Найди её в разделе «Журнал» → «Чипы».' end
      end
    end
    -- Coordinate cards use native map tracking. Other cards use a journal objective.
    if (pointOk or questOk) and action(T('Вести к точке') .. '##' .. g.id) and updateRuntime.stopSource() then
      if suggested then select(g) end
      if pointOk then
        if not pins[g.id] then mapPin(g, p) end
        reportNavigation(mapNavigation.request(pins[g.id], g.x, g.y, g.z or p.z))
      else
        local result=questNavigation.request(Game,objectiveVariant(g))
        if result=='tracked' or result=='already_tracked' then statusText='';errorText=''
        elseif result=='not_confirmed' then errorText='Выбери цель в журнале.'
        else errorText='Нет доступной цели. Проверь журнал задания.' end
      end
    end
    if g.terminalGuide and not doneByGame[g.terminalGuide] and action(T('К терминалам')..'##ff06_next') then
      select(itemsById[g.terminalGuide])
    end
  end
  ui.separator()
  drawCatalog(pool, card and { card } or {}, category, p, select, showRoute)
  if #postponed > 0 and ImGui.Button(T('Вернуть отложенные')) then
    for _, item in ipairs(postponed) do setState(item.id, 0) end
  end
  if ImGui.Button(T(historyOpen and 'Скрыть историю' or 'История подсказок'))then historyOpen=not historyOpen;historyPage=1 end
  ImGui.SameLine()
  local nextLang, langLabel = 'ru', 'Русский'
  if i18n.lang() == 'ru' then
    nextLang, langLabel = 'en', 'English'
  elseif i18n.lang() == 'en' then
    nextLang, langLabel = 'zh', '简体中文'
  end
  if ImGui.Button(langLabel) and i18n.set(nextLang) then
    scanTimer = 5; statusText, errorText = '', ''
    if updateRuntime.source then updatePinText(updateRuntime.source)
    elseif target and pins[target.id] then updatePinText(target) end
    mapLabels.refresh()
  end
  if historyOpen then
    local rows,counts,page,pages,total=progressHistory.page(pool,updateRuntime.cachedState,resolved,historyPage,doneByGame) -- history follows the open tab ('Все' = everything)
    historyPage=page
    ImGui.Separator()
    ImGui.Text(i18n.f('По данным игры: %d | Отложено: %d | Закрыто: %d', counts.auto, counts.postponed, counts.closed))
    if total==0 then ImGui.Text(T('История пока пуста.')) end
    local labels={auto='Выполнено (по данным игры)',postponed='Отложено',closed='Подсказка закрыта'}
    local actions={postponed='Вернуть',closed='Снять выбор'}
    for _,row in ipairs(rows)do
      local item=row.item
      ImGui.Text(T(labels[row.kind]))
      ui.text('text', catalogCache[item.id] and catalogCache[item.id].hint or currentHint(item))
      if actions[row.kind] and ImGui.Button(T(actions[row.kind])..'##history_'..item.id)then
        if setState(item.id,0) and getState(item.id)==0 then
          if clearPin(item.id) then errorText='';statusText='Отметка снята.' end
        else errorText='Не удалось вернуть подсказку.' end
      end
    end
    if pages>1 then
      if page>1 and ImGui.Button(T('Назад') .. '##history_page')then historyPage=page-1 end
      ImGui.SameLine();ImGui.Text(page..' / '..pages)
      if page<pages then ImGui.SameLine();if ImGui.Button(T('Дальше') .. '##history_page')then historyPage=page+1 end end
    end
  end
  if statusText ~= '' then ui.text('ok', statusText) end
  if errorText ~= '' then ui.text('warn', errorText) end
  endWindow()
end
registerForEvent('onDraw', function()
  if not overlayOpen then return end
  reportNavigation(mapNavigation.takeResult())
  local theme = ui.begin()
  local ok, err = pcall(drawWindow)
  if not ok then
    if windowOpen then pcall(endWindow) end
    if err ~= lastDrawError then lastDrawError = err; print('[HiddenContentFinder] draw error: ' .. tostring(err)) end
  end
  ui.finish(theme)
end)

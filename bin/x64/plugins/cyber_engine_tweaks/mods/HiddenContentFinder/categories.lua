-- Window categories. A card belongs to exactly one category by its kind; 'all' shows everything.
-- The chosen category is stored per save as an own mod fact; it never touches game state.
local M = {}
M.list = {
  {key='all', label='Все'},
  {key='weapon', label='Культовое оружие'},
  {key='vehicle', label='Транспорт'},
  {key='quest', label='Скрытые задания'},
  {key='item', label='Предметы и тайники'},
  {key='other', label='Прочее'},
}
M.fact = 'hc_finder_v1_category'
-- Tabs follow the reward, not the card type: a choice that ends with a car is a car, a stash
-- with an iconic weapon is a weapon. Choice cards whose reward is a vehicle (verified in
-- vehicle-routes / catalog; same list as build-inventory.py VEHICLE_CARDS):
local vehicleRewards = {
  c_bandit_free_choice = true, c_malina_mobile_choice = true,
  c_highwayman = true, c_highwayman_james = true, c_highwayman_josie = true, c_highwayman_garage = true,
  c_jackie_tuned_arch_meet = true, c_jackie_tuned_arch_talk = true,
}
local iconic = {}
for _, v in ipairs(require('iconic-items')) do iconic[v.itemId] = true end
local function givesIconic(item)
  if item.itemId and iconic[item.itemId] then return true end
  if item.item and iconic[item.item] then return true end
  for _, alias in ipairs(item.itemAliases or {}) do if iconic[alias] then return true end end
  for _, id in ipairs(item.recipePickupTargets or item.craftTargets or {}) do if iconic[id] then return true end end
  return false
end
function M.of(item)
  local kind = item.kind
  if kind == 'vehicle' or item.vehicle or vehicleRewards[tostring(item.id)] then return 'vehicle' end
  if kind == 'weapon' or givesIconic(item) then return 'weapon' end
  if kind == 'quest' then return kind end
  if kind == 'item' or kind == 'pet' then return 'item' end
  return 'other'
end
-- Pools are built once; selection inside a pool uses the normal batch logic.
function M.build(items)
  local pools = {all = items}
  for _, c in ipairs(M.list) do if c.key ~= 'all' then pools[c.key] = {} end end
  for _, item in ipairs(items) do local list = pools[M.of(item)]; list[#list + 1] = item end
  return pools
end
-- Saved value is OFFSET + the 1-based index into M.list, so an unset fact (0) or any small
-- stray value always means 'all'; anything else falls back to 'all' too.
M.offset = 10
function M.stored(index) return M.offset + index end
function M.current(read)
  local ok, value = pcall(read, M.fact)
  local index = ok and type(value) == 'number' and value - M.offset or nil
  if index and M.list[index] then return M.list[index].key, index end
  return 'all', 1
end
return M

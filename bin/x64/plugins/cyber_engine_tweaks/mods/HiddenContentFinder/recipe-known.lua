-- KnowsRecipe expects the crafted target item, not the blueprint item ID.
-- This module never grants, learns, crafts or changes any recipe.
local M = {}
function M.any(targets, getBook)
  if type(targets)~='table' or #targets==0 then return nil end
  local ok, book = pcall(getBook or function()
    local system=Game.GetScriptableSystemsContainer():Get('CraftingSystem')
    return system and system:GetPlayerCraftBook()
  end)
  if not ok or not book then return nil end
  local unknown=false
  for _, id in ipairs(targets) do
    local success, known=pcall(function() return book:KnowsRecipe(TweakDBID.new(id)) end)
    if success and known==true then return true end
    if not success or known~=false then unknown=true end
  end
  if unknown then return nil end
  return false
end
return M

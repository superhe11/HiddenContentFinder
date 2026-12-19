-- Positive, exact-record appearance evidence; no wardrobe enumeration or writes.
local M={}
function M.has(item,game)
  if item.wardrobe~=true or not item.itemId then return false end
  local ok,wardrobe=pcall(function()return game.GetWardrobeSystem()end)
  if not ok or not wardrobe then return false end
  local function stored(id)
    local good,found=pcall(function()
      local record=TweakDBID.new(id)
      local itemId=wardrobe:GetStoredItemID(record)
      return itemId~=nil and ItemID.IsValid(itemId)==true and ItemID.GetTDBID(itemId)==record
    end)
    return good and found==true
  end
  if stored(item.itemId) then return true end
  for _,id in ipairs(item.itemAliases or {}) do if stored(id) then return true end end
  return false
end
return M

-- Explicit ownership equivalence from native migration; never merge items by title.
local M={aliases={['Items.Preset_Tanto_Saburo']={'Items.Preset_Tanto_Saburo_Retrofix'}}}
function M.apply(items)
  for _,item in ipairs(items)do
    local aliases=M.aliases[item.itemId or item.item]
    if aliases then
      item.itemAliases=item.itemAliases or {}
      for _,alias in ipairs(aliases)do
        local found=false
        for _,existing in ipairs(item.itemAliases)do if existing==alias then found=true;break end end
        if not found then item.itemAliases[#item.itemAliases+1]=alias end
      end
    end
  end
  return items
end
return M
